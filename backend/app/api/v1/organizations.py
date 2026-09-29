from typing import List
from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_current_user, require_roles
from app.models.user import User
from app.models.organization import EnterpriseRole
from app.schemas.organization import (
    OrganizationResponse,
    OrganizationMemberResponse,
    WorkspaceResponse,
    WorkspaceCreate,
    InviteMemberRequest,
    InvitationResponse,
)
from app.services.org_service import (
    get_organization_by_id,
    list_org_members,
    invite_member_to_org,
    create_workspace_for_org,
)

router = APIRouter()


@router.get("/{id}", response_model=OrganizationResponse)
def get_organization(
    id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    _member=Depends(require_roles([
        EnterpriseRole.ADMIN,
        EnterpriseRole.SUSTAINABILITY_MANAGER,
        EnterpriseRole.ANALYST,
        EnterpriseRole.VIEWER
    ]))
):
    org = get_organization_by_id(db, id)
    return org


@router.get("/{id}/members", response_model=List[OrganizationMemberResponse])
def get_organization_members(
    id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    _member=Depends(require_roles([
        EnterpriseRole.ADMIN,
        EnterpriseRole.SUSTAINABILITY_MANAGER,
        EnterpriseRole.ANALYST,
        EnterpriseRole.VIEWER
    ]))
):
    members = list_org_members(db, id)
    return members


@router.post("/{id}/invite", response_model=InvitationResponse, status_code=status.HTTP_201_CREATED)
def invite_organization_member(
    id: str,
    req: InviteMemberRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    _member=Depends(require_roles([EnterpriseRole.ADMIN]))
):
    invitation = invite_member_to_org(db, id, req.email, req.role)
    return invitation


@router.post("/{id}/workspaces", response_model=WorkspaceResponse, status_code=status.HTTP_201_CREATED)
def create_organization_workspace(
    id: str,
    req: WorkspaceCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    _member=Depends(require_roles([EnterpriseRole.ADMIN, EnterpriseRole.SUSTAINABILITY_MANAGER]))
):
    workspace = create_workspace_for_org(db, id, req.name, req.description)
    return workspace
