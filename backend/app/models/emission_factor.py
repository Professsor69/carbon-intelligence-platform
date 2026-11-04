from datetime import datetime, timezone
from sqlalchemy import Column, String, Float, DateTime, Date, Integer, JSON, ForeignKey, Boolean
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class EmissionFactorStatus:
    DRAFT = "DRAFT"
    APPROVED = "APPROVED"
    ARCHIVED = "ARCHIVED"

    ALL = [DRAFT, APPROVED, ARCHIVED]


class EmissionFactor(BaseModel):
    """Authoritative, versioned emission factor registry supporting India CEA, DEFRA, EPA eGRID, and custom factors."""
    __tablename__ = "emission_factors"

    # Core identification & taxonomy
    name = Column(String(150), nullable=True, index=True)
    category = Column(String(50), nullable=False, index=True)  # electricity, stationary_fuel, transportation, etc.
    activity_type = Column(String(100), nullable=False, index=True)  # grid_electricity, diesel, natural_gas, etc.
    applicable_activity = Column(String(150), nullable=True)

    # Geographic applicability
    geography = Column(String(50), nullable=False, default="GLOBAL", index=True)  # IN, GB, US, IN-NEWNE, US-CAMX, GLOBAL
    region = Column(String(50), nullable=False, default="GLOBAL")  # Kept for backward compatibility

    # Numerical factor & unit definition
    factor = Column(Float, nullable=False)  # kg CO2e per unit
    unit = Column(String(30), nullable=False)  # kWh, liter, km, kg, tonne-km
    factor_unit = Column(String(50), nullable=False)  # kg_co2e_per_kwh, kg_co2e_per_liter

    # Constituent greenhouse gases breakdown (CO2, CH4, N2O, HFCs, etc.)
    gas_coverage = Column(JSON, nullable=True)

    # Source provenance & regulatory citations
    source_organization = Column(String(100), nullable=True, index=True)  # CEA, DEFRA, EPA, IPCC
    source = Column(String(200), nullable=False)  # e.g., "DEFRA 2024 / GHG Protocol"
    source_reference = Column(String(255), nullable=True)  # Document / Report title
    publication_year = Column(Integer, nullable=True, index=True)

    # Versioning & effective validity period
    version = Column(String(20), nullable=False, default="1.0")
    is_current_version = Column(Boolean, nullable=False, default=True)
    effective_from = Column(Date, nullable=True)
    effective_to = Column(Date, nullable=True)
    valid_from = Column(DateTime(timezone=True), default=lambda: datetime.now(timezone.utc), nullable=False)
    valid_to = Column(DateTime(timezone=True), nullable=True)

    # Governance & tenancy
    approval_status = Column(String(30), nullable=False, default=EmissionFactorStatus.APPROVED, index=True)
    organization_id = Column(
        String(36),
        ForeignKey("organizations.id", ondelete="CASCADE"),
        nullable=True,
        index=True
    )  # NULL for authoritative/global standards; non-null for tenant-custom factors
    created_by = Column(
        String(36),
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True
    )

    # Relationships
    activities = relationship("PersonalActivity", back_populates="emission_factor")
    organization = relationship("Organization", backref="custom_emission_factors")
    creator = relationship("User", foreign_keys=[created_by])
