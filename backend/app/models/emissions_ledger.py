from datetime import datetime, timezone
import enum
from sqlalchemy import (
    Column,
    String,
    Float,
    Numeric,
    Date,
    DateTime,
    Boolean,
    ForeignKey,
    Index,
    JSON,
    Text,
)
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class GHGScope(str, enum.Enum):
    SCOPE_1 = "SCOPE_1"
    SCOPE_2_LOCATION = "SCOPE_2_LOCATION"
    SCOPE_2_MARKET = "SCOPE_2_MARKET"
    SCOPE_3 = "SCOPE_3"


class Scope1Category:
    STATIONARY_COMBUSTION = "STATIONARY_COMBUSTION"
    MOBILE_COMBUSTION = "MOBILE_COMBUSTION"
    FUGITIVE_EMISSIONS = "FUGITIVE_EMISSIONS"
    PROCESS_EMISSIONS = "PROCESS_EMISSIONS"

    ALL = [
        STATIONARY_COMBUSTION,
        MOBILE_COMBUSTION,
        FUGITIVE_EMISSIONS,
        PROCESS_EMISSIONS,
    ]


class Scope2Category:
    PURCHASED_ELECTRICITY = "PURCHASED_ELECTRICITY"
    PURCHASED_STEAM = "PURCHASED_STEAM"
    PURCHASED_HEATING = "PURCHASED_HEATING"
    PURCHASED_COOLING = "PURCHASED_COOLING"

    ALL = [
        PURCHASED_ELECTRICITY,
        PURCHASED_STEAM,
        PURCHASED_HEATING,
        PURCHASED_COOLING,
    ]


class Scope3Category:
    CAT_1_PURCHASED_GOODS = "CAT_1_PURCHASED_GOODS"
    CAT_2_CAPITAL_GOODS = "CAT_2_CAPITAL_GOODS"
    CAT_3_FUEL_ENERGY_ACTIVITIES = "CAT_3_FUEL_ENERGY_ACTIVITIES"
    CAT_4_UPSTREAM_TRANSPORTATION = "CAT_4_UPSTREAM_TRANSPORTATION"
    CAT_5_WASTE_GENERATED = "CAT_5_WASTE_GENERATED"
    CAT_6_BUSINESS_TRAVEL = "CAT_6_BUSINESS_TRAVEL"
    CAT_7_EMPLOYEE_COMMUTING = "CAT_7_EMPLOYEE_COMMUTING"
    CAT_8_UPSTREAM_LEASED_ASSETS = "CAT_8_UPSTREAM_LEASED_ASSETS"
    CAT_9_DOWNSTREAM_TRANSPORTATION = "CAT_9_DOWNSTREAM_TRANSPORTATION"
    CAT_10_PROCESSING_SOLD_PRODUCTS = "CAT_10_PROCESSING_SOLD_PRODUCTS"
    CAT_11_USE_SOLD_PRODUCTS = "CAT_11_USE_SOLD_PRODUCTS"
    CAT_12_END_OF_LIFE = "CAT_12_END_OF_LIFE"
    CAT_13_DOWNSTREAM_LEASED_ASSETS = "CAT_13_DOWNSTREAM_LEASED_ASSETS"
    CAT_14_FRANCHISES = "CAT_14_FRANCHISES"
    CAT_15_INVESTMENTS = "CAT_15_INVESTMENTS"

    ALL_15 = [
        CAT_1_PURCHASED_GOODS,
        CAT_2_CAPITAL_GOODS,
        CAT_3_FUEL_ENERGY_ACTIVITIES,
        CAT_4_UPSTREAM_TRANSPORTATION,
        CAT_5_WASTE_GENERATED,
        CAT_6_BUSINESS_TRAVEL,
        CAT_7_EMPLOYEE_COMMUTING,
        CAT_8_UPSTREAM_LEASED_ASSETS,
        CAT_9_DOWNSTREAM_TRANSPORTATION,
        CAT_10_PROCESSING_SOLD_PRODUCTS,
        CAT_11_USE_SOLD_PRODUCTS,
        CAT_12_END_OF_LIFE,
        CAT_13_DOWNSTREAM_LEASED_ASSETS,
        CAT_14_FRANCHISES,
        CAT_15_INVESTMENTS,
    ]


class CalculationMethod:
    LOCATION_BASED = "LOCATION_BASED"
    MARKET_BASED_INSTRUMENT = "MARKET_BASED_INSTRUMENT"
    SUPPLIER_SPECIFIC = "SUPPLIER_SPECIFIC"
    AVERAGE_DATA = "AVERAGE_DATA"
    SPEND_BASED = "SPEND_BASED"
    HYBRID = "HYBRID"


class EmissionsLedgerEntry(BaseModel):
    """
    Canonical, immutable double-entry emissions ledger record.
    Preserves historical calculations, factor versions, gas breakdowns, and calculation provenance.
    """
    __tablename__ = "emissions_ledger"

    # Multi-tenant scoping & organizational hierarchy
    organization_id = Column(
        String(36),
        ForeignKey("organizations.id", ondelete="CASCADE"),
        nullable=False,
        index=True
    )
    unit_id = Column(
        String(36),
        ForeignKey("organization_units.id", ondelete="SET NULL"),
        nullable=True,
        index=True
    )
    activity_record_id = Column(
        String(36),
        ForeignKey("activity_records.id", ondelete="SET NULL"),
        nullable=True,
        index=True
    )

    # Scope & taxonomy classification
    scope = Column(String(30), nullable=False, index=True)  # SCOPE_1, SCOPE_2_LOCATION, SCOPE_2_MARKET, SCOPE_3
    category = Column(String(80), nullable=False, index=True)
    subcategory = Column(String(100), nullable=True)

    # Operational activity quantities
    original_quantity = Column(Float, nullable=False)
    original_unit = Column(String(30), nullable=False)
    normalized_quantity = Column(Float, nullable=False)
    normalized_unit = Column(String(30), nullable=False)

    # Emission factor provenance
    emission_factor_id = Column(
        String(36),
        ForeignKey("emission_factors.id", ondelete="SET NULL"),
        nullable=True,
        index=True
    )
    emission_factor_version = Column(String(30), nullable=False)
    emission_factor_value = Column(Float, nullable=False)
    factor_source = Column(String(255), nullable=True)
    factor_geography = Column(String(50), nullable=True)

    # GWP & constituent greenhouse gases
    gwp_version = Column(String(20), nullable=False, default="AR6")  # AR6, AR5
    co2_kg = Column(Float, nullable=True)
    ch4_kg = Column(Float, nullable=True)
    n2o_kg = Column(Float, nullable=True)
    gas_emissions = Column(JSON, nullable=True)

    # Final quantified carbon footprint
    emissions_kg_co2e = Column(Float, nullable=False)
    emissions_tco2e = Column(Float, nullable=False)

    # Methodological attributes & Market-based tracking
    calculation_method = Column(String(50), nullable=False, default=CalculationMethod.AVERAGE_DATA)
    market_based_instrument = Column(String(100), nullable=True)  # PPA, REC, GREEN_TARIFF, RESIDUAL_MIX
    market_based_evidence_url = Column(String(500), nullable=True)

    # Reporting periods & timestamps
    reporting_period = Column(String(20), nullable=False, index=True)  # e.g., "2026-03", "2026-Q1", "2026"
    activity_date = Column(Date, nullable=False, index=True)
    calculated_at = Column(DateTime(timezone=True), default=lambda: datetime.now(timezone.utc), nullable=False)

    # Audit, verification & historical immutability
    is_verified = Column(Boolean, nullable=False, default=True)
    is_official_inventory = Column(Boolean, nullable=False, default=True, index=True)
    is_superseded = Column(Boolean, nullable=False, default=False, index=True)
    superseded_by_id = Column(String(36), nullable=True)
    recalculation_reason = Column(Text, nullable=True)
    calculation_provenance = Column(JSON, nullable=True)
    created_by = Column(
        String(36),
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True
    )

    # Relationships
    organization = relationship("Organization", backref="ledger_entries")
    organization_unit = relationship("OrganizationUnit", foreign_keys=[unit_id], backref="ledger_entries")
    activity_record = relationship("ActivityRecord", backref="ledger_entries")
    emission_factor = relationship("EmissionFactor", foreign_keys=[emission_factor_id])
    creator = relationship("User", foreign_keys=[created_by])

    __table_args__ = (
        Index("ix_ledger_org_scope_period", "organization_id", "scope", "reporting_period"),
        Index("ix_ledger_org_official_active", "organization_id", "is_official_inventory", "is_superseded"),
        Index("ix_ledger_org_date", "organization_id", "activity_date"),
    )


class CalculationRun(BaseModel):
    """Audit log of bulk calculation executions and recalculation runs."""
    __tablename__ = "calculation_runs"

    organization_id = Column(
        String(36),
        ForeignKey("organizations.id", ondelete="CASCADE"),
        nullable=False,
        index=True
    )
    reporting_period = Column(String(20), nullable=False, index=True)
    scope = Column(String(30), nullable=False, default="ALL")
    consolidation_method = Column(String(50), nullable=False, default="OPERATIONAL_CONTROL")
    gwp_version = Column(String(20), nullable=False, default="AR6")

    # Metrics
    total_activities_processed = Column(Numeric(10, 0), nullable=False, default=0)
    total_emissions_tco2e = Column(Float, nullable=False, default=0.0)
    scope1_tco2e = Column(Float, nullable=False, default=0.0)
    scope2_location_tco2e = Column(Float, nullable=False, default=0.0)
    scope2_market_tco2e = Column(Float, nullable=False, default=0.0)
    scope3_tco2e = Column(Float, nullable=False, default=0.0)

    status = Column(String(30), nullable=False, default="SUCCESS")  # SUCCESS, PARTIAL_WARNINGS, FAILED
    warnings = Column(JSON, nullable=True)
    execution_notes = Column(Text, nullable=True)
    executed_by = Column(
        String(36),
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True
    )

    organization = relationship("Organization", backref="calculation_runs")
    executor = relationship("User", foreign_keys=[executed_by])
