import secrets
from datetime import datetime, timedelta, timezone
from typing import List, Optional
from sqlalchemy.orm import Session
from fastapi import HTTPException, status
import re

from app.models.organization import Organization, OrganizationMember, EnterpriseRole
from app.models.workspace import Workspace, Invitation, InvitationStatus
from app.models.user import User


def _generate_slug(name: str) -> str:
    cleaned = re.sub(r"[^\w\s-]", "", name).strip().lower()
    slug = re.sub(r"[-\s]+", "-", cleaned)
    random_suffix = secrets.token_hex(3)
    return f"{slug}-{random_suffix}"


def get_organization_by_id(db: Session, org_id: str) -> Organization:
    org = db.query(Organization).filter(Organization.id == org_id).first()
    if not org:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Organization not found",
        )
    return org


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
) -> Invitation:
    get_organization_by_id(db, org_id)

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
        if existing_membership:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="User is already a member of this organization",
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
    db.commit()
    db.refresh(invitation)
    return invitation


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
