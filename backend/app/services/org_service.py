import secrets
from datetime import datetime, timedelta, timezone
from typing import List, Optional, Dict
from sqlalchemy.orm import Session
from fastapi import HTTPException, status
import re

from app.models.organization import (
    Organization,
    OrganizationMember,
    EnterpriseRole,
    OrganizationStructureType,
)
from app.models.organization_unit import OrganizationUnit, OrganizationUnitType
from app.models.workspace import Workspace, Invitation, InvitationStatus
from app.models.user import User
from app.schemas.organization import (
    OrganizationCreate,
    OrganizationUpdate,
    OrganizationUnitCreate,
    OrganizationUnitUpdate,
    OrganizationUnitTreeNode,
)


def _generate_slug(name: str) -> str:
    cleaned = re.sub(r"[^\w\s-]", "", name).strip().lower()
    slug = re.sub(r"[-\s]+", "-", cleaned)
    random_suffix = secrets.token_hex(3)
    return f"{slug}-{random_suffix}"


def create_organization(db: Session, user_id: str, data: OrganizationCreate) -> Organization:
    """
    Creates an organization and explicitly assigns the creator as ORG_ADMIN.
    Initializes default workspace and initial structure based on structure_type.
    """
    slug = _generate_slug(data.name)
    org = Organization(
        name=data.name.strip(),
        slug=slug,
        website=data.website,
        industry=data.industry,
        country=data.country or "India",
        organization_size=data.organization_size,
        structure_type=data.structure_type,
        consolidation_method=data.consolidation_method,
        reporting_currency=data.reporting_currency,
        reporting_year_start=data.reporting_year_start,
        sustainability_objectives=data.sustainability_objectives,
        carbon_accounting_needs=data.carbon_accounting_needs,
        reporting_frameworks=data.reporting_frameworks,
    )
    db.add(org)
    db.flush()

    # Explicitly assign creator as ORG_ADMIN
    admin_member = OrganizationMember(
        organization_id=org.id,
        user_id=user_id,
        role=EnterpriseRole.ORG_ADMIN,
        job_title="Organization Administrator",
        is_active=True,
    )
    db.add(admin_member)

    # Initialize default workspace
    ws_name = f"{data.name.strip()} Headquarters"
    workspace = Workspace(
        organization_id=org.id,
        name=ws_name,
        slug=_generate_slug(ws_name),
        description="Primary operational workspace for carbon accounting",
        is_default=True,
    )
    db.add(workspace)

    # Initialize initial structure units
    if data.structure_type == OrganizationStructureType.SIMPLE:
        dept_ops = OrganizationUnit(
            organization_id=org.id,
            name="Operations & Facilities",
            code="DEPT-OPS",
            unit_type=OrganizationUnitType.DEPARTMENT,
            hierarchy_level=1,
            description="Facility and primary site operational activities",
        )
        dept_sust = OrganizationUnit(
            organization_id=org.id,
            name="Sustainability & ESG",
            code="DEPT-ESG",
            unit_type=OrganizationUnitType.DEPARTMENT,
            hierarchy_level=1,
            description="Carbon accounting, BRSR compliance, and reduction initiatives",
        )
        db.add_all([dept_ops, dept_sust])
    else:
        # Advanced: Subsidiary -> Location -> Department -> Team
        sub = OrganizationUnit(
            organization_id=org.id,
            name=f"{data.name.strip()} Primary Holdings",
            code="SUB-01",
            unit_type=OrganizationUnitType.SUBSIDIARY,
            hierarchy_level=1,
            country=data.country or "India",
        )
        db.add(sub)
        db.flush()

        loc = OrganizationUnit(
            organization_id=org.id,
            parent_id=sub.id,
            name="Primary Facility & Manufacturing Plant",
            code="LOC-01",
            unit_type=OrganizationUnitType.LOCATION,
            hierarchy_level=2,
            country=data.country or "India",
        )
        db.add(loc)
        db.flush()

        dept = OrganizationUnit(
            organization_id=org.id,
            parent_id=loc.id,
            name="Plant Operations & Production",
            code="DEPT-PROD",
            unit_type=OrganizationUnitType.DEPARTMENT,
            hierarchy_level=3,
        )
        db.add(dept)

    db.commit()
    db.refresh(org)
    return org


def get_organization_by_id(db: Session, org_id: str) -> Organization:
    org = db.query(Organization).filter(Organization.id == org_id).first()
    if not org:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Organization not found",
        )
    return org


def update_organization(db: Session, org_id: str, data: OrganizationUpdate) -> Organization:
    org = get_organization_by_id(db, org_id)
    update_dict = data.model_dump(exclude_unset=True)
    for k, v in update_dict.items():
        if hasattr(org, k) and v is not None:
            setattr(org, k, v)
    db.commit()
    db.refresh(org)
    return org


# ─────────────────────────────────────────────────────────────────────────────
# Organization Unit (Hierarchy) Services
# ─────────────────────────────────────────────────────────────────────────────

def create_organization_unit(
    db: Session,
    org_id: str,
    data: OrganizationUnitCreate
) -> OrganizationUnit:
    """
    Creates an organization unit within the organization's hierarchy tree.
    Enforces valid parent-child relationships according to Simple/Advanced structure.
    """
    org = get_organization_by_id(db, org_id)

    hierarchy_level = data.hierarchy_level
    if data.parent_id:
        parent = (
            db.query(OrganizationUnit)
            .filter(
                OrganizationUnit.id == data.parent_id,
                OrganizationUnit.organization_id == org_id,
            )
            .first()
        )
        if not parent:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Parent unit does not exist or does not belong to this organization.",
            )
        hierarchy_level = parent.hierarchy_level + 1

    # In Simple mode, only DEPARTMENT is permitted
    if org.structure_type == OrganizationStructureType.SIMPLE and data.unit_type != OrganizationUnitType.DEPARTMENT:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Simple organization structure only supports DEPARTMENT units.",
        )

    unit = OrganizationUnit(
        organization_id=org_id,
        parent_id=data.parent_id,
        name=data.name.strip(),
        code=data.code.strip() if data.code else None,
        unit_type=data.unit_type,
        hierarchy_level=hierarchy_level,
        country=data.country,
        city=data.city,
        description=data.description,
    )
    db.add(unit)
    db.commit()
    db.refresh(unit)
    return unit


def get_organization_units(
    db: Session,
    org_id: str,
    parent_id: Optional[str] = None,
    unit_type: Optional[OrganizationUnitType] = None,
) -> List[OrganizationUnit]:
    get_organization_by_id(db, org_id)
    query = db.query(OrganizationUnit).filter(OrganizationUnit.organization_id == org_id)
    if parent_id is not None:
        query = query.filter(OrganizationUnit.parent_id == parent_id)
    if unit_type is not None:
        query = query.filter(OrganizationUnit.unit_type == unit_type)
    return query.order_by(OrganizationUnit.hierarchy_level.asc(), OrganizationUnit.name.asc()).all()


def get_organization_tree(db: Session, org_id: str) -> List[OrganizationUnitTreeNode]:
    """Builds a complete recursive hierarchical tree for the organization."""
    get_organization_by_id(db, org_id)
    units = (
        db.query(OrganizationUnit)
        .filter(OrganizationUnit.organization_id == org_id)
        .order_by(OrganizationUnit.hierarchy_level.asc(), OrganizationUnit.name.asc())
        .all()
    )

    # Index by ID and group by parent_id
    nodes_map: Dict[str, OrganizationUnitTreeNode] = {}
    children_map: Dict[Optional[str], List[str]] = {}

    for u in units:
        nodes_map[u.id] = OrganizationUnitTreeNode(
            id=u.id,
            organization_id=u.organization_id,
            parent_id=u.parent_id,
            name=u.name,
            code=u.code,
            unit_type=u.unit_type,
            hierarchy_level=u.hierarchy_level,
            country=u.country,
            city=u.city,
            description=u.description,
            children=[],
        )
        children_map.setdefault(u.parent_id, []).append(u.id)

    # Recursively attach children
    def build_subtree(unit_id: str) -> OrganizationUnitTreeNode:
        node = nodes_map[unit_id]
        child_ids = children_map.get(unit_id, [])
        node.children = [build_subtree(cid) for cid in child_ids]
        return node

    root_ids = children_map.get(None, [])
    return [build_subtree(rid) for rid in root_ids]


def update_organization_unit(
    db: Session,
    org_id: str,
    unit_id: str,
    data: OrganizationUnitUpdate,
) -> OrganizationUnit:
    unit = (
        db.query(OrganizationUnit)
        .filter(
            OrganizationUnit.id == unit_id,
            OrganizationUnit.organization_id == org_id,
        )
        .first()
    )
    if not unit:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Organization unit not found.")

    update_dict = data.model_dump(exclude_unset=True)
    for k, v in update_dict.items():
        if hasattr(unit, k) and v is not None:
            setattr(unit, k, v)
    db.commit()
    db.refresh(unit)
    return unit


def delete_organization_unit(db: Session, org_id: str, unit_id: str) -> None:
    unit = (
        db.query(OrganizationUnit)
        .filter(
            OrganizationUnit.id == unit_id,
            OrganizationUnit.organization_id == org_id,
        )
        .first()
    )
    if not unit:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Organization unit not found.")
    db.delete(unit)
    db.commit()


# ─────────────────────────────────────────────────────────────────────────────
# Membership & Invitation Services
# ─────────────────────────────────────────────────────────────────────────────

def list_org_members(db: Session, org_id: str) -> List[dict]:
    get_organization_by_id(db, org_id)
    members = (
        db.query(OrganizationMember)
        .filter(OrganizationMember.organization_id == org_id)
        .all()
    )
    result = []
    for m in members:
        result.append({
            "id": m.id,
            "organization_id": m.organization_id,
            "user_id": m.user_id,
            "role": m.role,
            "scoped_unit_id": m.scoped_unit_id,
            "job_title": m.job_title,
            "is_active": m.is_active,
            "email": m.user.email if m.user else None,
            "full_name": m.user.full_name if m.user else None,
            "created_at": m.created_at,
        })
    return result


def invite_member_to_org(
    db: Session,
    org_id: str,
    email: str,
    role: EnterpriseRole,
    scoped_unit_id: Optional[str] = None,
    job_title: Optional[str] = None,
    invited_by_id: Optional[str] = None,
) -> Invitation:
    get_organization_by_id(db, org_id)

    # Check if scoped unit belongs to this organization
    if scoped_unit_id:
        unit = (
            db.query(OrganizationUnit)
            .filter(
                OrganizationUnit.id == scoped_unit_id,
                OrganizationUnit.organization_id == org_id,
            )
            .first()
        )
        if not unit:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Scoped unit does not belong to this organization.",
            )

    # Check if user is already an active member
    existing_user = db.query(User).filter(User.email == email.lower()).first()
    if existing_user:
        existing_membership = (
            db.query(OrganizationMember)
            .filter(
                OrganizationMember.organization_id == org_id,
                OrganizationMember.user_id == existing_user.id
            )
            .first()
        )
        if existing_membership and existing_membership.is_active:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="User is already an active member of this organization",
            )

    token = secrets.token_urlsafe(32)
    invitation = Invitation(
        organization_id=org_id,
        email=email.lower(),
        role=role,
        token=token,
        status=InvitationStatus.PENDING,
        expires_at=datetime.now(timezone.utc) + timedelta(days=7),
    )
    db.add(invitation)

    # If user already exists in platform, attach membership directly as invited
    if existing_user:
        if not existing_membership:
            member = OrganizationMember(
                organization_id=org_id,
                user_id=existing_user.id,
                role=role,
                scoped_unit_id=scoped_unit_id,
                job_title=job_title,
                is_active=True,
                invited_by=invited_by_id,
            )
            db.add(member)

    db.commit()
    db.refresh(invitation)
    return invitation


def update_member_role(
    db: Session,
    org_id: str,
    member_id: str,
    new_role: EnterpriseRole,
    scoped_unit_id: Optional[str] = None,
) -> OrganizationMember:
    get_organization_by_id(db, org_id)
    member = (
        db.query(OrganizationMember)
        .filter(
            OrganizationMember.id == member_id,
            OrganizationMember.organization_id == org_id,
        )
        .first()
    )
    if not member:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Member not found.")

    # Guard: prevent removing the last ORG_ADMIN
    if member.role in (EnterpriseRole.ORG_ADMIN, EnterpriseRole.ADMIN) and new_role not in (EnterpriseRole.ORG_ADMIN, EnterpriseRole.ADMIN):
        admin_count = (
            db.query(OrganizationMember)
            .filter(
                OrganizationMember.organization_id == org_id,
                OrganizationMember.role.in_([EnterpriseRole.ORG_ADMIN, EnterpriseRole.ADMIN]),
                OrganizationMember.is_active == True,
            )
            .count()
        )
        if admin_count <= 1:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Cannot demote the sole organization administrator.",
            )

    member.role = new_role
    if scoped_unit_id is not None:
        member.scoped_unit_id = scoped_unit_id
    db.commit()
    db.refresh(member)
    return member


def remove_member(db: Session, org_id: str, member_id: str) -> None:
    get_organization_by_id(db, org_id)
    member = (
        db.query(OrganizationMember)
        .filter(
            OrganizationMember.id == member_id,
            OrganizationMember.organization_id == org_id,
        )
        .first()
    )
    if not member:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Member not found.")

    if member.role in (EnterpriseRole.ORG_ADMIN, EnterpriseRole.ADMIN):
        admin_count = (
            db.query(OrganizationMember)
            .filter(
                OrganizationMember.organization_id == org_id,
                OrganizationMember.role.in_([EnterpriseRole.ORG_ADMIN, EnterpriseRole.ADMIN]),
                OrganizationMember.is_active == True,
            )
            .count()
        )
        if admin_count <= 1:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Cannot remove the sole organization administrator.",
            )

    db.delete(member)
    db.commit()


def create_workspace_for_org(
    db: Session,
    org_id: str,
    name: str,
    description: Optional[str] = None
) -> Workspace:
    get_organization_by_id(db, org_id)
    ws = Workspace(
        organization_id=org_id,
        name=name.strip(),
        slug=_generate_slug(name),
        description=description,
        is_default=False,
    )
    db.add(ws)
    db.commit()
    db.refresh(ws)
    return ws
