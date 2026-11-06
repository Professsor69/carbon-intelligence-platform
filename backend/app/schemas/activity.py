from datetime import date, datetime
from typing import Optional, List, Dict, Any
from pydantic import BaseModel, ConfigDict, Field


class ActivityCreate(BaseModel):
    category: str = Field(..., description="Category: ELECTRICITY, STATIONARY_FUEL, COMPANY_VEHICLES, etc.")
    activity_date: date = Field(..., description="Date of operational activity")
    quantity: float = Field(..., gt=0, description="Measured quantity")
    unit: str = Field(..., description="Original measurement unit (kWh, liters, km, kg, etc.)")
    activity_type: Optional[str] = None
    reporting_period: Optional[str] = None
    unit_id: Optional[str] = None
    source_supplier: Optional[str] = None
    notes: Optional[str] = None
    supporting_evidence_url: Optional[str] = None
    supporting_evidence_filename: Optional[str] = None
    review_status: Optional[str] = "PENDING_REVIEW"


class ActivityUpdate(BaseModel):
    category: Optional[str] = None
    activity_date: Optional[date] = None
    quantity: Optional[float] = Field(None, gt=0)
    unit: Optional[str] = None
    activity_type: Optional[str] = None
    unit_id: Optional[str] = None
    source_supplier: Optional[str] = None
    notes: Optional[str] = None
    review_status: Optional[str] = None


class ActivityResponse(BaseModel):
    id: str
    organization_id: str
    unit_id: Optional[str] = None
    category: str
    activity_type: Optional[str] = None
    activity_date: date
    reporting_period: Optional[str] = None
    quantity: float
    unit: str
    normalized_quantity: float
    normalized_unit: str
    source_supplier: Optional[str] = None
    import_batch_id: Optional[str] = None
    data_source: str
    supporting_evidence_url: Optional[str] = None
    supporting_evidence_filename: Optional[str] = None
    review_status: str
    notes: Optional[str] = None
    created_at: datetime
    updated_at: datetime

    model_config = ConfigDict(from_attributes=True)


class ImportUploadResponse(BaseModel):
    batch_id: str
    filename: str
    file_type: str
    file_size_bytes: int
    total_rows: int
    headers: List[str]
    suggested_mapping: Dict[str, str]
    preview_rows: List[Dict[str, Any]]


class ColumnMappingRequest(BaseModel):
    mapping: Dict[str, str] = Field(..., description="Mapping of target fields to uploaded header names")
    unit_id: Optional[str] = None


class ValidationReportResponse(BaseModel):
    batch_id: str
    summary: Dict[str, Any]
    errors: List[Dict[str, Any]]
    valid_preview: List[Dict[str, Any]]
    duplicate_count: int


class CommitImportRequest(BaseModel):
    unit_id: Optional[str] = None
    auto_verify: Optional[bool] = True


class ImportBatchResponse(BaseModel):
    id: str
    organization_id: str
    filename: str
    file_type: str
    file_size_bytes: Optional[int] = None
    status: str
    total_rows: int
    valid_rows: int
    error_rows: int
    duplicate_rows: int
    summary: Optional[Dict[str, Any]] = None
    committed_at: Optional[datetime] = None
    created_at: datetime
    updated_at: datetime

    model_config = ConfigDict(from_attributes=True)
