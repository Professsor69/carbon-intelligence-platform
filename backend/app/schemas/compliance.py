"""
Pydantic v2 schemas for Phase 6 — Enterprise Sustainability & Compliance Management.
"""

from typing import List, Optional, Dict, Any
from datetime import date, datetime
from pydantic import BaseModel, ConfigDict, Field


# ── Framework & Version Schemas ─────────────────────────────────────────────

class FrameworkVersionResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    framework_code: str
    version_code: str
    valid_from_year: int
    valid_to_year: Optional[int] = None
    metadata_json: Optional[str] = None
    is_default: bool


class FrameworkResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    code: str
    name: str
    description: Optional[str] = None
    governing_body: str
    is_active: bool
    versions: List[FrameworkVersionResponse] = []


# ── Disclosure Template Schemas ────────────────────────────────────────────

class DisclosureTemplateResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    framework_code: str
    version_code: str
    code: str
    title: str
    section: str
    description: Optional[str] = None
    reporting_instructions: Optional[str] = None
    data_type: str
    unit: Optional[str] = None
    is_required: bool
    iso_category: Optional[str] = None
    phase_source_hint: Optional[str] = None


# ── Disclosure Record Schemas ──────────────────────────────────────────────

class DisclosureRecordResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    organization_id: str
    organization_unit_id: Optional[str] = None
    framework_code: str
    version_code: str
    reporting_year: int
    template_id: str
    template_code: str
    template_title: Optional[str] = None
    section: Optional[str] = None
    data_type: str = "NUMERIC"
    is_required: bool = True
    
    value_numeric: Optional[float] = None
    value_text: Optional[str] = None
    value_boolean: Optional[bool] = None
    value_json: Optional[str] = None
    unit: Optional[str] = None
    
    data_source: str
    source_reference: Optional[str] = None
    calculation_methodology: Optional[str] = None
    reporting_notes: Optional[str] = None
    
    review_status: str
    responsible_owner_id: Optional[str] = None
    reviewer_id: Optional[str] = None
    review_comments: Optional[str] = None
    reviewed_at: Optional[datetime] = None
    
    evidence_count: int = 0
    evidence_ids: List[str] = []


class DisclosureUpdateRequest(BaseModel):
    value_numeric: Optional[float] = None
    value_text: Optional[str] = None
    value_boolean: Optional[bool] = None
    value_json: Optional[str] = None
    unit: Optional[str] = None
    calculation_methodology: Optional[str] = None
    reporting_notes: Optional[str] = None


class DisclosurePrepopulateRequest(BaseModel):
    framework_code: str
    version_code: Optional[str] = None
    reporting_year: int
    scope2_method: str = Field(default="LOCATION_BASED", pattern="^(LOCATION_BASED|MARKET_BASED)$")
    organization_unit_id: Optional[str] = None


class DisclosureEvidenceLinkRequest(BaseModel):
    evidence_id: str
    notes: Optional[str] = None


# ── Environmental Data Records (Water, Waste, Energy) ──────────────────────

class EnvironmentalDataCreateRequest(BaseModel):
    organization_unit_id: Optional[str] = None
    reporting_year: int
    period_start: date
    period_end: date
    category: str = Field(pattern="^(WATER|WASTE|ENERGY_ADDITIONAL)$")

    # Water fields (kL)
    freshwater_withdrawal_kl: Optional[float] = None
    surface_water_kl: Optional[float] = None
    groundwater_kl: Optional[float] = None
    third_party_water_kl: Optional[float] = None
    recycled_water_kl: Optional[float] = None
    consumption_kl: Optional[float] = None
    discharge_kl: Optional[float] = None
    water_intensity: Optional[float] = None

    # Waste fields (MT)
    hazardous_waste_mt: Optional[float] = None
    non_hazardous_waste_mt: Optional[float] = None
    plastic_waste_mt: Optional[float] = None
    e_waste_mt: Optional[float] = None
    biomedical_waste_mt: Optional[float] = None
    construction_demolition_mt: Optional[float] = None
    waste_recycled_mt: Optional[float] = None
    waste_reused_mt: Optional[float] = None
    waste_recovered_mt: Optional[float] = None
    waste_disposed_landfill_mt: Optional[float] = None
    waste_incinerated_mt: Optional[float] = None

    # Additional Energy fields
    total_electricity_kwh: Optional[float] = None
    renewable_electricity_kwh: Optional[float] = None
    non_renewable_electricity_kwh: Optional[float] = None
    total_fuel_gj: Optional[float] = None
    renewable_share_percentage: Optional[float] = None
    energy_intensity: Optional[float] = None

    unit: str
    source_type: str = "MANUAL_ENTRY"
    verification_status: str = "UNVERIFIED"
    notes: Optional[str] = None


class EnvironmentalDataResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    organization_id: str
    organization_unit_id: Optional[str] = None
    reporting_year: int
    period_start: date
    period_end: date
    category: str

    freshwater_withdrawal_kl: Optional[float] = None
    surface_water_kl: Optional[float] = None
    groundwater_kl: Optional[float] = None
    third_party_water_kl: Optional[float] = None
    recycled_water_kl: Optional[float] = None
    consumption_kl: Optional[float] = None
    discharge_kl: Optional[float] = None
    water_intensity: Optional[float] = None

    hazardous_waste_mt: Optional[float] = None
    non_hazardous_waste_mt: Optional[float] = None
    plastic_waste_mt: Optional[float] = None
    e_waste_mt: Optional[float] = None
    biomedical_waste_mt: Optional[float] = None
    construction_demolition_mt: Optional[float] = None
    waste_recycled_mt: Optional[float] = None
    waste_reused_mt: Optional[float] = None
    waste_recovered_mt: Optional[float] = None
    waste_disposed_landfill_mt: Optional[float] = None
    waste_incinerated_mt: Optional[float] = None

    total_electricity_kwh: Optional[float] = None
    renewable_electricity_kwh: Optional[float] = None
    non_renewable_electricity_kwh: Optional[float] = None
    total_fuel_gj: Optional[float] = None
    renewable_share_percentage: Optional[float] = None
    energy_intensity: Optional[float] = None

    unit: str
    source_type: str
    verification_status: str
    notes: Optional[str] = None
    created_at: datetime


class EnvironmentalDataImportRow(BaseModel):
    category: str
    period_start: str
    period_end: str
    unit: str
    values: Dict[str, Any]
    notes: Optional[str] = None


class EnvironmentalDataImportRequest(BaseModel):
    reporting_year: int
    organization_unit_id: Optional[str] = None
    records: List[EnvironmentalDataImportRow]


# ── Audit Evidence Schemas ──────────────────────────────────────────────────

class AuditEvidenceCreateRequest(BaseModel):
    organization_unit_id: Optional[str] = None
    document_type: str
    file_name: str
    file_size_bytes: int
    storage_path: str
    mime_type: str
    sha256_checksum: str
    reporting_year: int
    reporting_period: str
    supersedes_evidence_id: Optional[str] = None


class AuditEvidenceResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    organization_id: str
    organization_unit_id: Optional[str] = None
    document_type: str
    file_name: str
    file_size_bytes: int
    storage_path: str
    mime_type: str
    sha256_checksum: str
    reporting_year: int
    reporting_period: str
    uploaded_by_id: str
    uploaded_at: datetime
    review_status: str
    reviewer_id: Optional[str] = None
    reviewed_at: Optional[datetime] = None
    review_comments: Optional[str] = None
    version: int
    supersedes_evidence_id: Optional[str] = None
    is_active: bool
    linked_disclosures_count: int = 0


class AuditEvidenceReviewRequest(BaseModel):
    action: str = Field(pattern="^(ACCEPT|REJECT)$")
    review_comments: Optional[str] = None


# ── Compliance Assessment Schemas ──────────────────────────────────────────

class ComplianceValidationItem(BaseModel):
    code: str
    title: str
    severity: str  # ERROR, WARNING, INFO
    message: str
    template_code: Optional[str] = None


class ComplianceAssessmentResponse(BaseModel):
    organization_id: str
    framework_code: str
    framework_name: str
    version_code: str
    reporting_year: int
    readiness_status: str
    readiness_score: float  # 0 to 100
    is_ready_for_approval: bool
    total_required_disclosures: int
    completed_required_disclosures: int
    total_optional_disclosures: int
    completed_optional_disclosures: int
    evidence_coverage_percentage: float
    missing_disclosures: List[str] = []
    evidence_gaps: List[str] = []
    validation_errors: List[ComplianceValidationItem] = []
    validation_warnings: List[ComplianceValidationItem] = []
    disclaimer: str = "Internal completeness readiness score only. Does not represent external certification, regulatory submission, or independent assurance."


# ── Approval & Review Workflow Schemas ─────────────────────────────────────

class WorkflowSubmitRequest(BaseModel):
    framework_code: str
    version_code: str
    reporting_year: int
    notes: Optional[str] = None


class WorkflowReviewRequest(BaseModel):
    framework_code: str
    version_code: str
    reporting_year: int
    action: str = Field(pattern="^(APPROVE_FOR_FINAL|REJECT)$")
    review_comments: str


class WorkflowApproveRequest(BaseModel):
    framework_code: str
    version_code: str
    reporting_year: int
    approval_notes: Optional[str] = None


class WorkflowReopenRequest(BaseModel):
    framework_code: str
    version_code: str
    reporting_year: int
    reopen_justification: str


class ReportingSnapshotResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    organization_id: str
    framework_code: str
    version_code: str
    reporting_year: int
    version: int
    parent_snapshot_id: Optional[str] = None
    status: str
    readiness_score: float
    disclosures_count: int
    evidence_count: int
    submitted_by_id: Optional[str] = None
    submitted_at: Optional[datetime] = None
    reviewed_by_id: Optional[str] = None
    reviewed_at: Optional[datetime] = None
    approved_by_id: Optional[str] = None
    approved_at: Optional[datetime] = None
    reopen_justification: Optional[str] = None
    reopened_by_id: Optional[str] = None
    reopened_at: Optional[datetime] = None
    created_at: datetime
    snapshot_data: Optional[Dict[str, Any]] = None


# ── Report Generation & Export Schemas ─────────────────────────────────────

class ReportGenerateRequest(BaseModel):
    framework_code: str
    version_code: Optional[str] = None
    reporting_year: int
    format: str = Field(default="JSON", pattern="^(JSON|PDF_TEXT|CSV)$")
    use_approved_snapshot_only: bool = False
    snapshot_id: Optional[str] = None


class ReportSectionItem(BaseModel):
    section_name: str
    title: str
    content: Dict[str, Any]


class ReportGenerateResponse(BaseModel):
    organization_id: str
    organization_name: str
    framework_code: str
    framework_name: str
    version_code: str
    reporting_year: int
    generated_at: str
    report_type: str
    is_approved_snapshot: bool
    snapshot_version: Optional[int] = None
    readiness_score: float
    sections: List[ReportSectionItem] = []
    disclaimer: str
    formatted_export: Optional[str] = None  # Markdown / CSV text


class EvidenceIndexItem(BaseModel):
    evidence_id: str
    document_type: str
    file_name: str
    file_size_bytes: int
    sha256_checksum: str
    reporting_period: str
    review_status: str
    reviewer_email: Optional[str] = None
    linked_disclosures: List[str] = []


class EvidenceIndexResponse(BaseModel):
    organization_id: str
    reporting_year: int
    total_evidence_count: int
    accepted_evidence_count: int
    items: List[EvidenceIndexItem] = []

