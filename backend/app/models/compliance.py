"""
SQLAlchemy models for Phase 6 — Enterprise Sustainability & Compliance Management.
Includes:
- ComplianceFramework & FrameworkVersion
- DisclosureTemplate & DisclosureRecord
- EnvironmentalDataRecord (Water, Waste, Additional Energy)
- AuditEvidence & DisclosureEvidenceLink
- ReportingSnapshot & ComplianceAuditLog
"""

import enum
from datetime import datetime, timezone
from sqlalchemy import (
    Column,
    String,
    Integer,
    Float,
    Boolean,
    Text,
    Date,
    DateTime,
    Enum as SQLEnum,
    ForeignKey,
    UniqueConstraint,
    Index,
)
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class FrameworkCode(str, enum.Enum):
    GHG_PROTOCOL = "GHG_PROTOCOL"
    ISO_14064_1 = "ISO_14064_1"
    BRSR = "BRSR"
    BRSR_CORE = "BRSR_CORE"


class DisclosureDataType(str, enum.Enum):
    NUMERIC = "NUMERIC"
    TEXT = "TEXT"
    BOOLEAN = "BOOLEAN"
    PERCENTAGE = "PERCENTAGE"
    STRUCTURED_TABLE = "STRUCTURED_TABLE"
    DOCUMENT_REF = "DOCUMENT_REF"


class DisclosureReviewStatus(str, enum.Enum):
    DRAFT = "DRAFT"
    SUBMITTED = "SUBMITTED"
    UNDER_REVIEW = "UNDER_REVIEW"
    ACCEPTED = "ACCEPTED"
    REJECTED = "REJECTED"


class EnvironmentalCategory(str, enum.Enum):
    WATER = "WATER"
    WASTE = "WASTE"
    ENERGY_ADDITIONAL = "ENERGY_ADDITIONAL"


class DocumentType(str, enum.Enum):
    ELECTRICITY_BILL = "ELECTRICITY_BILL"
    FUEL_INVOICE = "FUEL_INVOICE"
    UTILITY_STATEMENT = "UTILITY_STATEMENT"
    REC_CERTIFICATE = "REC_CERTIFICATE"
    PPA_CONTRACT = "PPA_CONTRACT"
    SUPPLIER_DECLARATION = "SUPPLIER_DECLARATION"
    WASTE_RECEIPT = "WASTE_RECEIPT"
    WATER_STATEMENT = "WATER_STATEMENT"
    METER_READING = "METER_READING"
    AUDIT_REPORT = "AUDIT_REPORT"
    METHODOLOGY_DOC = "METHODOLOGY_DOC"


class EvidenceReviewStatus(str, enum.Enum):
    PENDING_REVIEW = "PENDING_REVIEW"
    ACCEPTED = "ACCEPTED"
    REJECTED = "REJECTED"


class SnapshotStatus(str, enum.Enum):
    DRAFT = "DRAFT"
    SUBMITTED = "SUBMITTED"
    UNDER_REVIEW = "UNDER_REVIEW"
    READY_FOR_APPROVAL = "READY_FOR_APPROVAL"
    APPROVED = "APPROVED"
    REJECTED = "REJECTED"
    REOPENED = "REOPENED"
    SUPERSEDED = "SUPERSEDED"


class ReadinessStatus(str, enum.Enum):
    NOT_STARTED = "NOT_STARTED"
    IN_PROGRESS = "IN_PROGRESS"
    NEEDS_REVIEW = "NEEDS_REVIEW"
    READY_FOR_APPROVAL = "READY_FOR_APPROVAL"
    APPROVED = "APPROVED"
    REJECTED = "REJECTED"


class ComplianceFramework(BaseModel):
    __tablename__ = "compliance_frameworks"

    code = Column(String(50), unique=True, index=True, nullable=False)
    name = Column(String(255), nullable=False)
    description = Column(Text, nullable=True)
    governing_body = Column(String(255), nullable=False)
    is_active = Column(Boolean, default=True, nullable=False)

    versions = relationship("FrameworkVersion", back_populates="framework", cascade="all, delete-orphan")


class FrameworkVersion(BaseModel):
    __tablename__ = "framework_versions"

    framework_code = Column(String(50), ForeignKey("compliance_frameworks.code", ondelete="CASCADE"), nullable=False, index=True)
    version_code = Column(String(50), nullable=False)  # e.g., '2024-2025', '2018'
    valid_from_year = Column(Integer, nullable=False)
    valid_to_year = Column(Integer, nullable=True)
    metadata_json = Column(Text, nullable=True)
    is_default = Column(Boolean, default=False, nullable=False)

    framework = relationship("ComplianceFramework", back_populates="versions")
    templates = relationship("DisclosureTemplate", back_populates="framework_version_rel", cascade="all, delete-orphan")

    __table_args__ = (
        UniqueConstraint("framework_code", "version_code", name="uq_framework_version"),
    )


class DisclosureTemplate(BaseModel):
    __tablename__ = "disclosure_templates"

    framework_code = Column(String(50), nullable=False, index=True)
    version_code = Column(String(50), nullable=False, index=True)
    framework_version_id = Column(String(36), ForeignKey("framework_versions.id", ondelete="CASCADE"), nullable=True)
    code = Column(String(100), nullable=False, index=True)
    title = Column(String(255), nullable=False)
    section = Column(String(100), nullable=False)
    description = Column(Text, nullable=True)
    reporting_instructions = Column(Text, nullable=True)
    data_type = Column(SQLEnum(DisclosureDataType), nullable=False, default=DisclosureDataType.NUMERIC)
    unit = Column(String(50), nullable=True)
    is_required = Column(Boolean, default=True, nullable=False)
    iso_category = Column(String(50), nullable=True)  # CATEGORY_1_DIRECT, CATEGORY_2_ENERGY, etc.
    phase_source_hint = Column(String(100), nullable=True)

    framework_version_rel = relationship("FrameworkVersion", back_populates="templates")

    __table_args__ = (
        UniqueConstraint("framework_code", "version_code", "code", name="uq_template_fw_ver_code"),
    )


class DisclosureRecord(BaseModel):
    __tablename__ = "disclosure_records"

    organization_id = Column(String(36), ForeignKey("organizations.id", ondelete="CASCADE"), nullable=False, index=True)
    organization_unit_id = Column(String(36), ForeignKey("organization_units.id", ondelete="SET NULL"), nullable=True, index=True)
    framework_code = Column(String(50), nullable=False, index=True)
    version_code = Column(String(50), nullable=False, index=True)
    reporting_year = Column(Integer, nullable=False, index=True)
    template_id = Column(String(36), ForeignKey("disclosure_templates.id", ondelete="CASCADE"), nullable=False, index=True)
    template_code = Column(String(100), nullable=False, index=True)
    
    value_numeric = Column(Float, nullable=True)
    value_text = Column(Text, nullable=True)
    value_boolean = Column(Boolean, nullable=True)
    value_json = Column(Text, nullable=True)  # JSON string for tables/structured objects
    unit = Column(String(50), nullable=True)
    
    data_source = Column(String(50), default="MANUAL_ENTRY", nullable=False)
    source_reference = Column(Text, nullable=True)
    calculation_methodology = Column(Text, nullable=True)
    reporting_notes = Column(Text, nullable=True)
    
    review_status = Column(SQLEnum(DisclosureReviewStatus), default=DisclosureReviewStatus.DRAFT, nullable=False)
    responsible_owner_id = Column(String(36), ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    reviewer_id = Column(String(36), ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    review_comments = Column(Text, nullable=True)
    reviewed_at = Column(DateTime, nullable=True)

    evidence_links = relationship("DisclosureEvidenceLink", back_populates="disclosure", cascade="all, delete-orphan")

    __table_args__ = (
        UniqueConstraint("organization_id", "framework_code", "version_code", "reporting_year", "template_code", "organization_unit_id", name="uq_disclosure_entry"),
        Index("ix_disclosure_lookup", "organization_id", "framework_code", "reporting_year"),
    )


class EnvironmentalDataRecord(BaseModel):
    __tablename__ = "environmental_data_records"

    organization_id = Column(String(36), ForeignKey("organizations.id", ondelete="CASCADE"), nullable=False, index=True)
    organization_unit_id = Column(String(36), ForeignKey("organization_units.id", ondelete="SET NULL"), nullable=True, index=True)
    reporting_year = Column(Integer, nullable=False, index=True)
    period_start = Column(Date, nullable=False)
    period_end = Column(Date, nullable=False)
    category = Column(SQLEnum(EnvironmentalCategory), nullable=False, index=True)

    # Water Fields (kL)
    freshwater_withdrawal_kl = Column(Float, nullable=True)
    surface_water_kl = Column(Float, nullable=True)
    groundwater_kl = Column(Float, nullable=True)
    third_party_water_kl = Column(Float, nullable=True)
    recycled_water_kl = Column(Float, nullable=True)
    consumption_kl = Column(Float, nullable=True)
    discharge_kl = Column(Float, nullable=True)
    water_intensity = Column(Float, nullable=True)

    # Waste Fields (Metric Tonnes)
    hazardous_waste_mt = Column(Float, nullable=True)
    non_hazardous_waste_mt = Column(Float, nullable=True)
    plastic_waste_mt = Column(Float, nullable=True)
    e_waste_mt = Column(Float, nullable=True)
    biomedical_waste_mt = Column(Float, nullable=True)
    construction_demolition_mt = Column(Float, nullable=True)
    waste_recycled_mt = Column(Float, nullable=True)
    waste_reused_mt = Column(Float, nullable=True)
    waste_recovered_mt = Column(Float, nullable=True)
    waste_disposed_landfill_mt = Column(Float, nullable=True)
    waste_incinerated_mt = Column(Float, nullable=True)

    # Additional Energy Fields (beyond Phase 2 activity)
    total_electricity_kwh = Column(Float, nullable=True)
    renewable_electricity_kwh = Column(Float, nullable=True)
    non_renewable_electricity_kwh = Column(Float, nullable=True)
    total_fuel_gj = Column(Float, nullable=True)
    renewable_share_percentage = Column(Float, nullable=True)
    energy_intensity = Column(Float, nullable=True)

    unit = Column(String(50), nullable=False)
    source_type = Column(String(50), default="MANUAL_ENTRY", nullable=False)
    verification_status = Column(String(50), default="UNVERIFIED", nullable=False)
    notes = Column(Text, nullable=True)

    __table_args__ = (
        Index("ix_env_data_lookup", "organization_id", "reporting_year", "category"),
    )


class AuditEvidence(BaseModel):
    __tablename__ = "audit_evidence"

    organization_id = Column(String(36), ForeignKey("organizations.id", ondelete="CASCADE"), nullable=False, index=True)
    organization_unit_id = Column(String(36), ForeignKey("organization_units.id", ondelete="SET NULL"), nullable=True, index=True)
    document_type = Column(SQLEnum(DocumentType), nullable=False, index=True)
    file_name = Column(String(255), nullable=False)
    file_size_bytes = Column(Integer, nullable=False)
    storage_path = Column(String(512), nullable=False)
    mime_type = Column(String(100), nullable=False)
    sha256_checksum = Column(String(64), nullable=False, index=True)
    reporting_year = Column(Integer, nullable=False, index=True)
    reporting_period = Column(String(50), nullable=False)

    uploaded_by_id = Column(String(36), ForeignKey("users.id", ondelete="RESTRICT"), nullable=False)
    uploaded_at = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)
    
    review_status = Column(SQLEnum(EvidenceReviewStatus), default=EvidenceReviewStatus.PENDING_REVIEW, nullable=False)
    reviewer_id = Column(String(36), ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    reviewed_at = Column(DateTime, nullable=True)
    review_comments = Column(Text, nullable=True)

    version = Column(Integer, default=1, nullable=False)
    supersedes_evidence_id = Column(String(36), ForeignKey("audit_evidence.id", ondelete="SET NULL"), nullable=True)
    is_active = Column(Boolean, default=True, nullable=False)

    disclosure_links = relationship("DisclosureEvidenceLink", back_populates="evidence", cascade="all, delete-orphan")

    __table_args__ = (
        Index("ix_evidence_lookup", "organization_id", "reporting_year", "document_type"),
    )


class DisclosureEvidenceLink(BaseModel):
    __tablename__ = "disclosure_evidence_links"

    disclosure_id = Column(String(36), ForeignKey("disclosure_records.id", ondelete="CASCADE"), nullable=False, index=True)
    evidence_id = Column(String(36), ForeignKey("audit_evidence.id", ondelete="CASCADE"), nullable=False, index=True)
    notes = Column(Text, nullable=True)

    disclosure = relationship("DisclosureRecord", back_populates="evidence_links")
    evidence = relationship("AuditEvidence", back_populates="disclosure_links")

    __table_args__ = (
        UniqueConstraint("disclosure_id", "evidence_id", name="uq_disclosure_evidence"),
    )


class ReportingSnapshot(BaseModel):
    __tablename__ = "reporting_snapshots"

    organization_id = Column(String(36), ForeignKey("organizations.id", ondelete="CASCADE"), nullable=False, index=True)
    framework_code = Column(String(50), nullable=False, index=True)
    version_code = Column(String(50), nullable=False, index=True)
    reporting_year = Column(Integer, nullable=False, index=True)
    version = Column(Integer, default=1, nullable=False)
    parent_snapshot_id = Column(String(36), ForeignKey("reporting_snapshots.id", ondelete="SET NULL"), nullable=True)

    status = Column(SQLEnum(SnapshotStatus), default=SnapshotStatus.DRAFT, nullable=False)
    readiness_score = Column(Float, default=0.0, nullable=False)
    disclosures_count = Column(Integer, default=0, nullable=False)
    evidence_count = Column(Integer, default=0, nullable=False)
    
    # Complete frozen state serialized as JSON
    snapshot_data_json = Column(Text, nullable=False)

    submitted_by_id = Column(String(36), ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    submitted_at = Column(DateTime, nullable=True)
    reviewed_by_id = Column(String(36), ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    reviewed_at = Column(DateTime, nullable=True)
    approved_by_id = Column(String(36), ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    approved_at = Column(DateTime, nullable=True)
    
    reopen_justification = Column(Text, nullable=True)
    reopened_by_id = Column(String(36), ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    reopened_at = Column(DateTime, nullable=True)

    __table_args__ = (
        UniqueConstraint("organization_id", "framework_code", "reporting_year", "version", name="uq_org_snapshot_version"),
        Index("ix_snapshot_lookup", "organization_id", "framework_code", "reporting_year"),
    )


class ComplianceAuditLog(BaseModel):
    __tablename__ = "compliance_audit_logs"

    organization_id = Column(String(36), ForeignKey("organizations.id", ondelete="CASCADE"), nullable=False, index=True)
    entity_type = Column(String(50), nullable=False, index=True)  # DISCLOSURE, EVIDENCE, SNAPSHOT, ENVIRONMENTAL_DATA
    entity_id = Column(String(36), nullable=False, index=True)
    action = Column(String(50), nullable=False)  # CREATE, UPDATE, SUBMIT, REVIEW, APPROVE, REJECT, REOPEN
    actor_id = Column(String(36), ForeignKey("users.id", ondelete="RESTRICT"), nullable=False)
    actor_email = Column(String(255), nullable=False)
    actor_role = Column(String(50), nullable=False)
    changes_json = Column(Text, nullable=True)
    timestamp = Column(DateTime, default=lambda: datetime.now(timezone.utc), nullable=False)

    __table_args__ = (
        Index("ix_compliance_audit_lookup", "organization_id", "entity_type", "entity_id"),
    )

