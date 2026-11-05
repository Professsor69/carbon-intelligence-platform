from __future__ import annotations
from datetime import datetime
from typing import Optional, List
from pydantic import BaseModel, EmailStr, ConfigDict
from app.models.organization import EnterpriseRole, OrganizationStructureType, ConsolidationMethod
from app.models.organization_unit import OrganizationUnitType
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


class OrganizationUnitCreate(BaseModel):
    name: str
    code: Optional[str] = None
    unit_type: OrganizationUnitType
    parent_id: Optional[str] = None
    hierarchy_level: int = 1
    country: Optional[str] = None
    city: Optional[str] = None
    description: Optional[str] = None


class OrganizationUnitUpdate(BaseModel):
    name: Optional[str] = None
    code: Optional[str] = None
    unit_type: Optional[OrganizationUnitType] = None
    parent_id: Optional[str] = None
    hierarchy_level: Optional[int] = None
    country: Optional[str] = None
    city: Optional[str] = None
    description: Optional[str] = None


class OrganizationUnitResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    organization_id: str
    parent_id: Optional[str] = None
    name: str
    code: Optional[str] = None
    unit_type: OrganizationUnitType
    hierarchy_level: int
    country: Optional[str] = None
    city: Optional[str] = None
    description: Optional[str] = None
    created_at: datetime


class OrganizationUnitTreeNode(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    organization_id: str
    parent_id: Optional[str] = None
    name: str
    code: Optional[str] = None
    unit_type: OrganizationUnitType
    hierarchy_level: int
    country: Optional[str] = None
    city: Optional[str] = None
    description: Optional[str] = None
    children: List[OrganizationUnitTreeNode] = []


class OrganizationMemberResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    organization_id: str
    user_id: str
    role: EnterpriseRole
    scoped_unit_id: Optional[str] = None
    job_title: Optional[str] = None
    is_active: bool
    email: Optional[str] = None
    full_name: Optional[str] = None
    created_at: datetime


class OrganizationCreate(BaseModel):
    name: str
    website: Optional[str] = None
    industry: Optional[str] = None
    country: Optional[str] = "India"
    organization_size: Optional[str] = None
    structure_type: OrganizationStructureType = OrganizationStructureType.SIMPLE
    consolidation_method: ConsolidationMethod = ConsolidationMethod.OPERATIONAL_CONTROL
    reporting_currency: str = "INR"
    reporting_year_start: str = "04-01"
    sustainability_objectives: Optional[str] = None
    carbon_accounting_needs: Optional[str] = None
    reporting_frameworks: Optional[str] = None


class OrganizationUpdate(BaseModel):
    name: Optional[str] = None
    website: Optional[str] = None
    industry: Optional[str] = None
    country: Optional[str] = None
    organization_size: Optional[str] = None
    structure_type: Optional[OrganizationStructureType] = None
    consolidation_method: Optional[ConsolidationMethod] = None
    reporting_currency: Optional[str] = None
    reporting_year_start: Optional[str] = None
    sustainability_objectives: Optional[str] = None
    carbon_accounting_needs: Optional[str] = None
    reporting_frameworks: Optional[str] = None


class OrganizationResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    name: str
    slug: str
    website: Optional[str] = None
    industry: Optional[str] = None
    country: Optional[str] = None
    organization_size: Optional[str] = None
    structure_type: OrganizationStructureType
    consolidation_method: ConsolidationMethod
    reporting_currency: str
    reporting_year_start: str
    sustainability_objectives: Optional[str] = None
    carbon_accounting_needs: Optional[str] = None
    reporting_frameworks: Optional[str] = None
    created_at: datetime
    workspaces: List[WorkspaceResponse] = []
    units: List[OrganizationUnitResponse] = []


class InviteMemberRequest(BaseModel):
    email: EmailStr
    role: EnterpriseRole = EnterpriseRole.VIEWER
    scoped_unit_id: Optional[str] = None
    job_title: Optional[str] = None


class UpdateMemberRoleRequest(BaseModel):
    role: EnterpriseRole
    scoped_unit_id: Optional[str] = None


class InvitationResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    organization_id: str
    email: EmailStr
    role: EnterpriseRole
    status: InvitationStatus
    expires_at: datetime
    created_at: datetime
