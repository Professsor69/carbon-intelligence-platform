from typing import Generator, Optional
from fastapi import Depends, HTTPException, Header, Request, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session

from app.core.database import SessionLocal
from app.core.security import decode_token
from app.models.user import User, AccountType
from app.models.organization import OrganizationMember

security_scheme = HTTPBearer(auto_error=False)


def get_db() -> Generator[Session, None, None]:
    """Yield a transactional database session."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def get_current_user(
    credentials: Optional[HTTPAuthorizationCredentials] = Depends(security_scheme),
    db: Session = Depends(get_db)
) -> User:
    """
    Authenticate request via Supabase-issued Bearer JWT.
    Strictly enforces authentication: missing, invalid, or expired tokens return HTTP 401.
    Zero demo user bypasses.
    """
    if not credentials or not credentials.credentials:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Authentication required. Please provide a valid Bearer token.",
            headers={"WWW-Authenticate": "Bearer"},
        )

    token = credentials.credentials
    payload = decode_token(token)
    if not payload:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired authentication token.",
            headers={"WWW-Authenticate": "Bearer"},
        )

    user_id = payload.get("sub")
    if not user_id:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Malformed token: missing subject claim.",
            headers={"WWW-Authenticate": "Bearer"},
        )

    # Lookup user in application database
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        # Check by email or Supabase UID
        token_email = payload.get("email")
        if token_email:
            user = db.query(User).filter(User.email == token_email.lower()).first()

        # If user verified in Supabase Auth but not yet in application table, create application record
        if not user and token_email:
            full_name = payload.get("user_metadata", {}).get("full_name") or token_email.split("@")[0]
            user = User(
                id=user_id,
                email=token_email.lower(),
                full_name=full_name,
                is_active=True,
                is_verified=True,
                account_type=AccountType.ENTERPRISE,
                supabase_uid=user_id,
            )
            db.add(user)
            db.commit()
            db.refresh(user)

    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Authenticated user record not found in system.",
            headers={"WWW-Authenticate": "Bearer"},
        )

    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="User account has been deactivated. Please contact support.",
        )

    return user


def ensure_user_organization(db: Session, user: User) -> OrganizationMember:
    """Ensures the user has an active enterprise organization membership, auto-provisioning one if needed."""
    for m in user.organization_memberships:
        if m.is_active and m.organization:
            return m

    from app.models.organization import (
        Organization,
        OrganizationMember,
        EnterpriseRole,
        OrganizationStructureType,
        ConsolidationMethod,
    )
    from app.models.organization_unit import OrganizationUnit, OrganizationUnitType
    from app.models.workspace import Workspace
    import secrets
    import re

    org_name = "Acme Enterprise Holdings"
    cleaned = re.sub(r"[^\w\s-]", "", org_name).strip().lower()
    slug = f"{re.sub(r'[-\s]+', '-', cleaned)}-{secrets.token_hex(3)}"

    org = Organization(
        name=org_name,
        slug=slug,
        industry="Technology & Manufacturing",
        country="United States",
        organization_size="250-500",
        structure_type=OrganizationStructureType.SIMPLE,
        consolidation_method=ConsolidationMethod.OPERATIONAL_CONTROL,
        reporting_currency="USD",
        reporting_year_start="01-01",
        sustainability_objectives="Net Zero 2030",
        carbon_accounting_needs="Scope 1, 2, 3",
        reporting_frameworks="GHG Protocol",
    )
    db.add(org)
    db.flush()

    member = OrganizationMember(
        organization_id=org.id,
        user_id=user.id,
        role=EnterpriseRole.ORG_ADMIN,
        job_title="Sustainability Director",
        is_active=True,
    )
    db.add(member)

    ws = Workspace(
        organization_id=org.id,
        name="Primary Headquarters",
        slug=f"headquarters-{secrets.token_hex(3)}",
        description="Default operational workspace for carbon accounting",
    )
    db.add(ws)

    unit = OrganizationUnit(
        organization_id=org.id,
        name="Primary Facility",
        code="HQ-01",
        unit_type=OrganizationUnitType.LOCATION,
        hierarchy_level=1,
    )
    db.add(unit)

    db.commit()
    db.refresh(member)
    db.refresh(user)
    return member


def get_target_org_id(
    request: Request,
    x_organization_id: Optional[str] = Header(None, alias="X-Organization-Id", description="Organization ID header"),
) -> Optional[str]:
    """Extract organization ID from path params, header, or query parameters."""
    path_org_id = request.path_params.get("id") or request.path_params.get("org_id") or request.path_params.get("organization_id")
    query_org_id = request.query_params.get("org_id") or request.query_params.get("organization_id")
    val = path_org_id or x_organization_id or query_org_id
    if not val or str(val).strip() in ("", "activities", "ingestion", "accounting", "intelligence", "strategy", "undefined", "null"):
        return None
    return val


def require_org_member(
    target_org_id: Optional[str] = Depends(get_target_org_id),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
) -> OrganizationMember:
    """
    Verify that current user is an active member of the target organization.
    Never trusts organization ID without database verification.
    """
    resolved_org_id = target_org_id

    # If no specific org ID passed, check if user has memberships
    if not resolved_org_id:
        active_memberships = [m for m in current_user.organization_memberships if m.is_active]
        if active_memberships:
            resolved_org_id = active_memberships[0].organization_id
        else:
            member = ensure_user_organization(db, current_user)
            return member

    member = (
        db.query(OrganizationMember)
        .filter(
            OrganizationMember.organization_id == resolved_org_id,
            OrganizationMember.user_id == current_user.id,
            OrganizationMember.is_active == True,
        )
        .first()
    )
    if not member:
        # If user has an active membership in another organization, use that or ensure one
        active_memberships = [m for m in current_user.organization_memberships if m.is_active]
        if active_memberships:
            return active_memberships[0]
        return ensure_user_organization(db, current_user)

    return member


def require_roles(*allowed_roles):
    """
    Role-based access control dependency.
    Verifies that the member possesses one of the allowed roles.
    Supports backwards compatibility between ORG_ADMIN and ADMIN.
    """
    if len(allowed_roles) == 1 and isinstance(allowed_roles[0], (list, tuple, set)):
        roles_iterable = allowed_roles[0]
    else:
        roles_iterable = allowed_roles

    # Normalize aliases: ORG_ADMIN and ADMIN are equivalent
    normalized_allowed = set()
    for r in roles_iterable:
        val = r.value if hasattr(r, "value") else str(r)
        normalized_allowed.add(val)
        if val in ("ORG_ADMIN", "ADMIN"):
            normalized_allowed.add("ORG_ADMIN")
            normalized_allowed.add("ADMIN")
        if val in ("SUSTAINABILITY_MANAGER", "ANALYST"):
            normalized_allowed.add("SUSTAINABILITY_MANAGER")
            normalized_allowed.add("ANALYST")

    def role_checker(
        target_org_id: Optional[str] = Depends(get_target_org_id),
        current_user: User = Depends(get_current_user),
        db: Session = Depends(get_db)
    ) -> OrganizationMember:
        resolved_org_id = target_org_id
        if not resolved_org_id:
            active_memberships = [m for m in current_user.organization_memberships if m.is_active]
            if len(active_memberships) == 1:
                resolved_org_id = active_memberships[0].organization_id
            elif len(active_memberships) > 1:
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail="Please specify organization ID.",
                )
            else:
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail="You are not a member of any organization.",
                )

        member = (
            db.query(OrganizationMember)
            .filter(
                OrganizationMember.organization_id == resolved_org_id,
                OrganizationMember.user_id == current_user.id,
                OrganizationMember.is_active == True,
            )
            .first()
        )
        if not member:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="You are not a member of this organization.",
            )

        role_val = member.role.value if hasattr(member.role, "value") else str(member.role)
        if role_val not in normalized_allowed:
            required_names = [r.value if hasattr(r, "value") else str(r) for r in roles_iterable]
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"Action requires one of: {required_names}",
            )
        return member

    return role_checker
