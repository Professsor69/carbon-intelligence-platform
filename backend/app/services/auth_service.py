import secrets
from datetime import datetime, timedelta, timezone
from sqlalchemy.orm import Session
from fastapi import HTTPException, status
import re

from app.models.user import User, AccountType
from app.models.personal_profile import PersonalProfile
from app.models.organization import Organization, OrganizationMember, EnterpriseRole
from app.models.workspace import Workspace, Invitation, InvitationStatus
from app.schemas.auth import (
    PersonalRegisterRequest,
    EnterpriseRegisterRequest,
    TokenResponse,
)
from app.core.security import (
    hash_password,
    verify_password,
    create_access_token,
    create_refresh_token,
    decode_token,
)
from app.core.config import settings


def _generate_slug(name: str) -> str:
    cleaned = re.sub(r"[^\w\s-]", "", name).strip().lower()
    slug = re.sub(r"[-\s]+", "-", cleaned)
    random_suffix = secrets.token_hex(3)
    return f"{slug}-{random_suffix}"


def register_personal_user(db: Session, req: PersonalRegisterRequest) -> User:
    # Check if email is already taken
    existing = db.query(User).filter(User.email == req.email.lower()).first()
    if existing:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="A user with this email address already exists.",
        )

    # Create User
    full_name = f"{req.first_name.strip()} {req.last_name.strip()}"
    new_user = User(
        email=req.email.lower(),
        hashed_password=hash_password(req.password),
        full_name=full_name,
        is_active=True,
        is_verified=True,  # In initial phase, auto-activate; email verification pipeline ready
        account_type=AccountType.PERSONAL,
    )
    db.add(new_user)
    db.flush()

    # Create Personal Profile
    profile = PersonalProfile(
        user_id=new_user.id,
        first_name=req.first_name.strip(),
        last_name=req.last_name.strip(),
        country=req.country,
        city=req.city,
        occupation=req.occupation,
        sustainability_goals=req.sustainability_goals,
    )
    db.add(profile)

    # Claim any pending invitations for this email
    pending_invites = db.query(Invitation).filter(
        Invitation.email == new_user.email,
        Invitation.status == InvitationStatus.PENDING
    ).all()
    for inv in pending_invites:
        member = OrganizationMember(
            organization_id=inv.organization_id,
            user_id=new_user.id,
            role=inv.role,
            is_active=True,
        )
        db.add(member)
        inv.status = InvitationStatus.ACCEPTED

    db.commit()
    db.refresh(new_user)
    return new_user


def register_enterprise_user(db: Session, req: EnterpriseRegisterRequest) -> User:
    existing = db.query(User).filter(User.email == req.work_email.lower()).first()
    if existing:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="A user with this work email address already exists.",
        )

    # 1. Create User
    new_user = User(
        email=req.work_email.lower(),
        hashed_password=hash_password(req.password),
        full_name=req.full_name.strip(),
        is_active=True,
        is_verified=True,
        account_type=AccountType.ENTERPRISE,
    )
    db.add(new_user)
    db.flush()

    # 2. Create Organization
    slug = _generate_slug(req.organization_name)
    org = Organization(
        name=req.organization_name.strip(),
        slug=slug,
        website=req.website,
        industry=req.industry,
        country=req.country,
        organization_size=req.organization_size,
        phone=req.phone,
        sustainability_objectives=req.sustainability_objectives,
        carbon_accounting_needs=req.carbon_accounting_needs,
        reporting_frameworks=req.reporting_frameworks,
    )
    db.add(org)
    db.flush()

    # 3. Associate user as Organization ORG_ADMIN
    member = OrganizationMember(
        organization_id=org.id,
        user_id=new_user.id,
        role=EnterpriseRole.ORG_ADMIN,
        job_title="Organization Admin",
        is_active=True,
    )
    db.add(member)

    # 4. Create primary Workspace
    ws_name = req.workspace_name.strip() if req.workspace_name else "Primary Headquarters"
    workspace = Workspace(
        organization_id=org.id,
        name=ws_name,
        slug=_generate_slug(ws_name),
        description="Default operational workspace for carbon accounting",
        is_default=True,
    )
    db.add(workspace)

    # 5. Process optional team invitations
    if req.invite_emails:
        now = datetime.now(timezone.utc)
        for invitee_email in req.invite_emails:
            token = secrets.token_urlsafe(32)
            inv = Invitation(
                organization_id=org.id,
                email=str(invitee_email).lower(),
                role=EnterpriseRole.SUSTAINABILITY_MANAGER,
                token=token,
                status=InvitationStatus.PENDING,
                expires_at=now + timedelta(days=7),
            )
            db.add(inv)

    db.commit()
    db.refresh(new_user)
    return new_user


def authenticate_user(db: Session, email: str, password: str) -> User:
    user = db.query(User).filter(User.email == email.lower()).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password",
        )
    if not user.hashed_password or not verify_password(password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password",
        )
    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="User account is deactivated. Contact support.",
        )
    return user


def create_user_tokens(user: User, db: Session) -> TokenResponse:
    access_token = create_access_token(subject=user.id, email=user.email)
    refresh_token = create_refresh_token(subject=user.id)

    # Gather user context
    org_memberships = []
    for m in user.organization_memberships:
        org_memberships.append({
            "organization_id": m.organization_id,
            "organization_name": m.organization.name if m.organization else "",
            "role": m.role.value,
            "job_title": m.job_title,
        })

    profile_dict = None
    if user.personal_profile:
        profile_dict = {
            "first_name": user.personal_profile.first_name,
            "last_name": user.personal_profile.last_name,
            "country": user.personal_profile.country,
            "city": user.personal_profile.city,
            "occupation": user.personal_profile.occupation,
            "sustainability_goals": user.personal_profile.sustainability_goals,
        }

    user_info = {
        "id": user.id,
        "email": user.email,
        "full_name": user.full_name,
        "account_type": user.account_type.value,
        "is_verified": user.is_verified,
        "personal_profile": profile_dict,
        "memberships": org_memberships,
    }

    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
        token_type="bearer",
        expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60,
        user=user_info,
    )


def refresh_access_token(db: Session, refresh_token: str) -> TokenResponse:
    payload = decode_token(refresh_token)
    if not payload or payload.get("type") != "refresh":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired refresh token",
        )
    user_id = payload.get("sub")
    user = db.query(User).filter(User.id == user_id).first()
    if not user or not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="User no longer exists or is inactive",
        )
    return create_user_tokens(user, db)
