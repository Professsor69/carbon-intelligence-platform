import uuid
from datetime import datetime, timezone
from sqlalchemy import Column, String, Float, Integer, Boolean, DateTime, ForeignKey, Index, Text, JSON
from app.models.base import BaseModel


class SoftwareResource(BaseModel):
    """Represents a monitored cloud or on-premise software infrastructure resource."""
    __tablename__ = "software_resources"

    organization_id = Column(
        String(36),
        ForeignKey("organizations.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    name = Column(String(150), nullable=False)
    resource_type = Column(String(50), nullable=False, default="SERVER")  # SERVER, DATABASE, STORAGE
    cloud_provider = Column(String(50), nullable=False, default="AWS")    # AWS, GCP, AZURE, ON_PREMISE
    region = Column(String(100), nullable=False, default="us-east-1")
    
    # Specification parameters
    cpu_cores = Column(Integer, nullable=False, default=4)
    cpu_utilization_pct = Column(Float, nullable=False, default=40.0)
    memory_gb = Column(Float, nullable=False, default=16.0)
    memory_utilization_pct = Column(Float, nullable=False, default=50.0)
    storage_gb = Column(Float, nullable=False, default=250.0)
    storage_type = Column(String(20), nullable=False, default="SSD")      # SSD, HDD
    
    is_active = Column(Boolean, nullable=False, default=True)
    notes = Column(Text, nullable=True)

    __table_args__ = (
        Index("ix_soft_res_org_type", "organization_id", "resource_type"),
    )


class SoftwareFootprintMeasurement(BaseModel):
    """Historical and latest calculated carbon measurements for a software resource."""
    __tablename__ = "software_footprint_measurements"

    resource_id = Column(
        String(36),
        ForeignKey("software_resources.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    organization_id = Column(
        String(36),
        ForeignKey("organizations.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    timestamp = Column(
        DateTime(timezone=True),
        default=lambda: datetime.now(timezone.utc),
        nullable=False,
        index=True,
    )

    # Input utilization snapshot
    cpu_utilization_pct = Column(Float, nullable=False)
    memory_utilization_pct = Column(Float, nullable=False)
    storage_gb = Column(Float, nullable=False)

    # Daily energy breakdown in kWh
    daily_compute_kwh = Column(Float, nullable=False, default=0.0)
    daily_memory_kwh = Column(Float, nullable=False, default=0.0)
    daily_storage_kwh = Column(Float, nullable=False, default=0.0)
    daily_total_kwh = Column(Float, nullable=False, default=0.0)

    # Factors & emissions
    pue_applied = Column(Float, nullable=False, default=1.15)
    grid_emission_factor_kg_per_kwh = Column(Float, nullable=False, default=0.436)
    daily_emissions_kg = Column(Float, nullable=False, default=0.0)
    annual_emissions_tco2e = Column(Float, nullable=False, default=0.0)

    # Calculation audit metadata
    calculation_method = Column(String(50), nullable=False, default="SPECPOWER_CLOUD_PUE_V1")
    is_latest = Column(Boolean, nullable=False, default=True, index=True)
    calculation_details = Column(JSON, nullable=True)

    __table_args__ = (
        Index("ix_soft_meas_res_latest", "resource_id", "is_latest"),
        Index("ix_soft_meas_org_latest", "organization_id", "is_latest"),
    )


class SoftwareFootprintSyncLog(BaseModel):
    """Audit log of scheduled or manual background recalculations."""
    __tablename__ = "software_footprint_sync_logs"

    organization_id = Column(
        String(36),
        ForeignKey("organizations.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    sync_timestamp = Column(
        DateTime(timezone=True),
        default=lambda: datetime.now(timezone.utc),
        nullable=False,
    )
    status = Column(String(50), nullable=False, default="SUCCESS")  # SUCCESS, PARTIAL, FAILED
    resources_count = Column(Integer, nullable=False, default=0)
    total_emissions_tco2e = Column(Float, nullable=False, default=0.0)
    total_daily_kwh = Column(Float, nullable=False, default=0.0)
    message = Column(Text, nullable=True)

