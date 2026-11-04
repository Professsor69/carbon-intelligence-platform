from sqlalchemy import Column, String, Integer, DateTime, ForeignKey, Index, JSON
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class ImportBatchStatus:
    PENDING = "PENDING"
    PREVIEW = "PREVIEW"
    COMMITTED = "COMMITTED"
    CANCELLED = "CANCELLED"
    FAILED = "FAILED"

    ALL = [PENDING, PREVIEW, COMMITTED, CANCELLED, FAILED]


class ImportBatch(BaseModel):
    """Tracks CSV and Excel data ingestion jobs, column mappings, validation reports, and commit status."""
    __tablename__ = "import_batches"

    organization_id = Column(
        String(36),
        ForeignKey("organizations.id", ondelete="CASCADE"),
        nullable=False,
        index=True
    )
    created_by = Column(
        String(36),
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True
    )
    filename = Column(String(255), nullable=False)
    file_type = Column(String(20), nullable=False)  # CSV, XLSX
    file_size_bytes = Column(Integer, nullable=True)
    storage_path = Column(String(500), nullable=True)
    status = Column(String(30), nullable=False, default=ImportBatchStatus.PENDING, index=True)

    # Ingestion metrics
    total_rows = Column(Integer, nullable=False, default=0)
    valid_rows = Column(Integer, nullable=False, default=0)
    error_rows = Column(Integer, nullable=False, default=0)
    duplicate_rows = Column(Integer, nullable=False, default=0)

    # Serialized wizard artifacts
    column_mapping = Column(JSON, nullable=True)
    preview_data = Column(JSON, nullable=True)
    validation_errors = Column(JSON, nullable=True)
    summary = Column(JSON, nullable=True)
    committed_at = Column(DateTime(timezone=True), nullable=True)

    # Relationships
    organization = relationship("Organization", backref="import_batches")
    creator = relationship("User", foreign_keys=[created_by])
    activity_records = relationship(
        "ActivityRecord",
        back_populates="import_batch",
        cascade="all, delete-orphan"
    )

    __table_args__ = (
        Index("ix_import_batches_org_status", "organization_id", "status"),
    )
