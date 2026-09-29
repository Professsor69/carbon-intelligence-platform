from datetime import datetime
from typing import Optional, List
from pydantic import BaseModel, EmailStr, ConfigDict
from app.models.organization import EnterpriseRole
from app.models.workspace import InvitationStatus


class WorkspaceResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    organization_id: str
    name: str
    slug: str
    description: Optional[str] = None
    is_default: bool
    created_at: datetime


class WorkspaceCreate(BaseModel):
    name: str
    description: Optional[str] = None


class OrganizationMemberResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    organization_id: str
    user_id: str
    role: EnterpriseRole
    job_title: Optional[str] = None
    is_active: bool
    email: Optional[str] = None
    full_name: Optional[str] = None
    created_at: datetime


class OrganizationResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    name: str
    slug: str
    website: Optional[str] = None
    industry: Optional[str] = None
    country: Optional[str] = None
    organization_size: Optional[str] = None
    sustainability_objectives: Optional[str] = None
    carbon_accounting_needs: Optional[str] = None
    reporting_frameworks: Optional[str] = None
    created_at: datetime
    workspaces: List[WorkspaceResponse] = []


class InviteMemberRequest(BaseModel):
    email: EmailStr
    role: EnterpriseRole = EnterpriseRole.VIEWER


class InvitationResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    organization_id: str
    email: EmailStr
    role: EnterpriseRole
    status: InvitationStatus
    expires_at: datetime
    created_at: datetime

