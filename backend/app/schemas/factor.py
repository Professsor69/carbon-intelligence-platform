from datetime import date, datetime
from typing import Optional, Dict
from pydantic import BaseModel, ConfigDict, Field


class EmissionFactorCreate(BaseModel):
    name: str = Field(..., max_length=150)
    category: str = Field(..., max_length=50)
    activity_type: str = Field(..., max_length=100)
    applicable_activity: Optional[str] = None
    geography: str = Field("GLOBAL", max_length=50)
    factor: float = Field(..., gt=0)
    unit: str = Field(..., max_length=30)
    factor_unit: Optional[str] = None
    gas_coverage: Optional[Dict[str, float]] = None
    source_organization: Optional[str] = None
    source: str = Field("Custom Verified Factor", max_length=200)
    source_reference: Optional[str] = None
    publication_year: Optional[int] = None
    version: Optional[str] = "1.0"
    effective_from: Optional[date] = None
    effective_to: Optional[date] = None
    approval_status: Optional[str] = "APPROVED"


class EmissionFactorUpdate(BaseModel):
    name: Optional[str] = None
    factor: Optional[float] = Field(None, gt=0)
    unit: Optional[str] = None
    gas_coverage: Optional[Dict[str, float]] = None
    source_reference: Optional[str] = None
    effective_to: Optional[date] = None
    approval_status: Optional[str] = None


class EmissionFactorVersionCreate(BaseModel):
    version: str = Field(..., description="New version identifier, e.g. '2.0' or '2025.1'")
    factor: float = Field(..., gt=0, description="Updated emission factor value")
    effective_from: Optional[date] = None
    effective_to: Optional[date] = None


class EmissionFactorResponse(BaseModel):
    id: str
    name: Optional[str] = None
    category: str
    activity_type: str
    applicable_activity: Optional[str] = None
    geography: str
    factor: float
    unit: str
    factor_unit: str
    gas_coverage: Optional[Dict[str, float]] = None
    source_organization: Optional[str] = None
    source: str
    source_reference: Optional[str] = None
    publication_year: Optional[int] = None
    version: str
    is_current_version: bool
    effective_from: Optional[date] = None
    effective_to: Optional[date] = None
    approval_status: str
    organization_id: Optional[str] = None
    created_at: datetime
    updated_at: datetime

    model_config = ConfigDict(from_attributes=True)
