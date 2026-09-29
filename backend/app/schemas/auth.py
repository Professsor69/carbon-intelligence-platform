from typing import List, Optional
from pydantic import BaseModel, EmailStr, Field, model_validator


class LoginRequest(BaseModel):
    email: EmailStr
    password: str = Field(..., min_length=6)
    account_type: Optional[str] = "enterprise"  # "enterprise" or "personal"
    remember_me: bool = False


class PersonalRegisterRequest(BaseModel):
    # Step 1: Credentials & Identity
    first_name: str = Field(..., min_length=1, max_length=100)
    last_name: str = Field(..., min_length=1, max_length=100)
    email: EmailStr
    password: str = Field(..., min_length=8)
    confirm_password: str = Field(..., min_length=8)

    # Step 2: Lifestyle & Goals
    country: Optional[str] = None
    city: Optional[str] = None
    occupation: Optional[str] = None
    sustainability_goals: Optional[str] = None

    @model_validator(mode="after")
    def verify_passwords_match(self):
        if self.password != self.confirm_password:
            raise ValueError("Passwords do not match")
        return self


class EnterpriseRegisterRequest(BaseModel):
    # Step 1: Personal credentials
    full_name: str = Field(..., min_length=2, max_length=255)
    work_email: EmailStr
    phone: Optional[str] = None
    password: str = Field(..., min_length=8)
    confirm_password: str = Field(..., min_length=8)

    # Step 2: Organization details
    organization_name: str = Field(..., min_length=2, max_length=255)
    website: Optional[str] = None
    industry: Optional[str] = None
    country: Optional[str] = None
    organization_size: Optional[str] = None

    # Step 3: Carbon objectives
    sustainability_objectives: Optional[str] = None
    carbon_accounting_needs: Optional[str] = None
    reporting_frameworks: Optional[str] = None

    # Step 4: Workspace & initial team
    workspace_name: Optional[str] = "Primary Headquarters"
    invite_emails: Optional[List[EmailStr]] = []

    @model_validator(mode="after")
    def verify_passwords_match(self):
        if self.password != self.confirm_password:
            raise ValueError("Passwords do not match")
        return self


class GoogleAuthRequest(BaseModel):
    id_token: str
    account_type: Optional[str] = "personal"


class ForgotPasswordRequest(BaseModel):
    email: EmailStr


class ResetPasswordRequest(BaseModel):
    token: str
    new_password: str = Field(..., min_length=8)
    confirm_password: str = Field(..., min_length=8)

    @model_validator(mode="after")
    def verify_passwords_match(self):
        if self.new_password != self.confirm_password:
            raise ValueError("Passwords do not match")
        return self


class RefreshTokenRequest(BaseModel):
    refresh_token: str


class TokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    expires_in: int
    user: dict
