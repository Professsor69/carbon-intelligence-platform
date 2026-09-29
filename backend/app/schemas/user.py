from datetime import datetime
from typing import Optional, List
from pydantic import BaseModel, EmailStr, ConfigDict
from app.models.user import AccountType
from app.models.organization import EnterpriseRole


class PersonalProfileResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    first_name: str
    last_name: str
    country: Optional[str] = None
    city: Optional[str] = None
    occupation: Optional[str] = None
    sustainability_goals: Optional[str] = None


class OrgMembershipBrief(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    organization_id: str
    organization_name: str
    role: EnterpriseRole
    job_title: Optional[str] = None


class UserResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    email: EmailStr
    full_name: str
    is_active: bool
    is_verified: bool
    account_type: AccountType
    created_at: datetime
    personal_profile: Optional[PersonalProfileResponse] = None
    memberships: List[OrgMembershipBrief] = []


class UserProfileUpdate(BaseModel):
    full_name: Optional[str] = None
    country: Optional[str] = None
    city: Optional[str] = None
    occupation: Optional[str] = None
    sustainability_goals: Optional[str] = None

