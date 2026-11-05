from typing import List, Optional
from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_current_user, require_roles, require_org_member
from app.models.user import User
from app.models.organization import EnterpriseRole
from app.models.organization_unit import OrganizationUnitType
from app.schemas.organization import (
    OrganizationCreate,
    OrganizationUpdate,
    OrganizationResponse,
    OrganizationUnitCreate,
    OrganizationUnitUpdate,
    OrganizationUnitResponse,
    OrganizationUnitTreeNode,
    OrganizationMemberResponse,
    WorkspaceResponse,
    WorkspaceCreate,
    InviteMemberRequest,
    UpdateMemberRoleRequest,
    InvitationResponse,
)
from app.services.org_service import (
    create_organization,
    get_organization_by_id,
    update_organization,
    create_organization_unit,
    get_organization_units,
    get_organization_tree,
    update_organization_unit,
    delete_organization_unit,
    list_org_members,
    invite_member_to_org,
    update_member_role,
    remove_member,
    create_workspace_for_org,
)

router = APIRouter()


@router.post("", response_model=OrganizationResponse, status_code=status.HTTP_201_CREATED)
@router.post("/", response_model=OrganizationResponse, status_code=status.HTTP_201_CREATED)
def create_new_organization(
    req: OrganizationCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    Creates an organization.
    The authenticated creator is explicitly authorized and assigned as ORG_ADMIN.
    """
    org = create_organization(db, current_user.id, req)
    return org


@router.get("", response_model=List[OrganizationResponse])
@router.get("/", response_model=List[OrganizationResponse])
@router.get("/my", response_model=List[OrganizationResponse])
def get_my_organizations(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """List all organizations that the current user is an active member of."""
    orgs = [m.organization for m in current_user.organization_memberships if m.is_active and m.organization]
    return orgs


@router.get("/{id}", response_model=OrganizationResponse)
def get_organization(
    id: str,
    db: Session = Depends(get_db),
    _member=Depends(require_org_member),
):
    """Retrieve organization profile. Requires active membership."""
    return get_organization_by_id(db, id)


@router.put("/{id}", response_model=OrganizationResponse)
@router.patch("/{id}", response_model=OrganizationResponse)
def update_organization_profile(
    id: str,
    req: OrganizationUpdate,
    db: Session = Depends(get_db),
    _member=Depends(require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.ADMIN])),
):
    """Update organization settings. Requires ORG_ADMIN role."""
    return update_organization(db, id, req)


# ─────────────────────────────────────────────────────────────────────────────
# Hierarchy Units Endpoints (Simple & Advanced)
# ─────────────────────────────────────────────────────────────────────────────

@router.post("/{id}/units", response_model=OrganizationUnitResponse, status_code=status.HTTP_201_CREATED)
def create_unit(
    id: str,
    req: OrganizationUnitCreate,
    db: Session = Depends(get_db),
    _member=Depends(require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.ADMIN])),
):
    """Create a new unit in the organization hierarchy. Requires ORG_ADMIN role."""
    return create_organization_unit(db, id, req)


@router.get("/{id}/units", response_model=List[OrganizationUnitResponse])
def list_units(
    id: str,
    parent_id: Optional[str] = Query(None, description="Filter by direct parent unit ID"),
    unit_type: Optional[OrganizationUnitType] = Query(None, description="Filter by unit type"),
    db: Session = Depends(get_db),
    _member=Depends(require_org_member),
):
    """List organization units with optional filtering. Requires active membership."""
    return get_organization_units(db, id, parent_id=parent_id, unit_type=unit_type)


@router.get("/{id}/tree", response_model=List[OrganizationUnitTreeNode])
@router.get("/{id}/units/tree", response_model=List[OrganizationUnitTreeNode])
def get_hierarchy_tree(
    id: str,
    db: Session = Depends(get_db),
    _member=Depends(require_org_member),
):
    """Returns the complete nested hierarchy tree. Requires active membership."""
    return get_organization_tree(db, id)


@router.put("/{id}/units/{unit_id}", response_model=OrganizationUnitResponse)
def update_unit(
    id: str,
    unit_id: str,
    req: OrganizationUnitUpdate,
    db: Session = Depends(get_db),
    _member=Depends(require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.ADMIN])),
):
    """Update an organization unit. Requires ORG_ADMIN role."""
    return update_organization_unit(db, id, unit_id, req)


@router.delete("/{id}/units/{unit_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_unit(
    id: str,
    unit_id: str,
    db: Session = Depends(get_db),
    _member=Depends(require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.ADMIN])),
):
    """Delete an organization unit. Requires ORG_ADMIN role."""
    delete_organization_unit(db, id, unit_id)
    return None


# ─────────────────────────────────────────────────────────────────────────────
# Members & Invitations Endpoints
# ─────────────────────────────────────────────────────────────────────────────

@router.get("/{id}/members", response_model=List[OrganizationMemberResponse])
def get_organization_members(
    id: str,
    db: Session = Depends(get_db),
    _member=Depends(require_org_member),
):
    """List members of an organization. Requires active membership."""
    return list_org_members(db, id)


@router.post("/{id}/invite", response_model=InvitationResponse, status_code=status.HTTP_201_CREATED)
@router.post("/{id}/invitations", response_model=InvitationResponse, status_code=status.HTTP_201_CREATED)
def invite_organization_member(
    id: str,
    req: InviteMemberRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    _member=Depends(require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.ADMIN])),
):
    """Invite a new member to the organization. Requires ORG_ADMIN role."""
    return invite_member_to_org(
        db,
        id,
        req.email,
        req.role,
        scoped_unit_id=req.scoped_unit_id,
        job_title=req.job_title,
        invited_by_id=current_user.id,
    )


@router.put("/{id}/members/{member_id}", response_model=OrganizationMemberResponse)
@router.patch("/{id}/members/{member_id}", response_model=OrganizationMemberResponse)
def update_member(
    id: str,
    member_id: str,
    req: UpdateMemberRoleRequest,
    db: Session = Depends(get_db),
    _member=Depends(require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.ADMIN])),
):
    """Update role or unit scoping for an organization member. Requires ORG_ADMIN role."""
    updated = update_member_role(db, id, member_id, req.role, scoped_unit_id=req.scoped_unit_id)
    return {
        "id": updated.id,
        "organization_id": updated.organization_id,
        "user_id": updated.user_id,
        "role": updated.role,
        "scoped_unit_id": updated.scoped_unit_id,
        "job_title": updated.job_title,
        "is_active": updated.is_active,
        "email": updated.user.email if updated.user else None,
        "full_name": updated.user.full_name if updated.user else None,
        "created_at": updated.created_at,
    }


@router.delete("/{id}/members/{member_id}", status_code=status.HTTP_204_NO_CONTENT)
def remove_organization_member(
    id: str,
    member_id: str,
    db: Session = Depends(get_db),
    _member=Depends(require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.ADMIN])),
):
    """Remove a member from the organization. Requires ORG_ADMIN role."""
    remove_member(db, id, member_id)
    return None


@router.post("/{id}/workspaces", response_model=WorkspaceResponse, status_code=status.HTTP_201_CREATED)
def create_organization_workspace(
    id: str,
    req: WorkspaceCreate,
    db: Session = Depends(get_db),
    _member=Depends(require_roles([
        EnterpriseRole.ORG_ADMIN,
        EnterpriseRole.ADMIN,
        EnterpriseRole.SUSTAINABILITY_MANAGER,
        EnterpriseRole.ANALYST
    ])),
):
    """Create a workspace for the organization. Requires ORG_ADMIN or SUSTAINABILITY_MANAGER role."""
    return create_workspace_for_org(db, id, req.name, req.description)
