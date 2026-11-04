from sqlalchemy import Column, String, Float, Date, ForeignKey, Index, JSON, Text
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class ActivityCategory:
    # Scope 1
    STATIONARY_COMBUSTION = "STATIONARY_COMBUSTION"
    STATIONARY_FUEL = "STATIONARY_FUEL"  # Alias
    MOBILE_COMBUSTION = "MOBILE_COMBUSTION"
    COMPANY_VEHICLES = "COMPANY_VEHICLES"  # Alias
    FUGITIVE_EMISSIONS = "FUGITIVE_EMISSIONS"
    REFRIGERANTS = "REFRIGERANTS"  # Alias
    PROCESS_EMISSIONS = "PROCESS_EMISSIONS"

    # Scope 2
    PURCHASED_ELECTRICITY = "PURCHASED_ELECTRICITY"
    ELECTRICITY = "ELECTRICITY"  # Alias
    PURCHASED_STEAM = "PURCHASED_STEAM"
    PURCHASED_HEATING = "PURCHASED_HEATING"
    PURCHASED_COOLING = "PURCHASED_COOLING"

    # Scope 3 (All 15 GHG Protocol categories)
    CAT_1_PURCHASED_GOODS = "CAT_1_PURCHASED_GOODS"
    PURCHASED_GOODS = "PURCHASED_GOODS"  # Alias
    CAT_2_CAPITAL_GOODS = "CAT_2_CAPITAL_GOODS"
    CAT_3_FUEL_ENERGY_ACTIVITIES = "CAT_3_FUEL_ENERGY_ACTIVITIES"
    CAT_4_UPSTREAM_TRANSPORTATION = "CAT_4_UPSTREAM_TRANSPORTATION"
    FREIGHT_TRANSPORTATION = "FREIGHT_TRANSPORTATION"  # Alias
    CAT_5_WASTE_GENERATED = "CAT_5_WASTE_GENERATED"
    WASTE = "WASTE"  # Alias
    CAT_6_BUSINESS_TRAVEL = "CAT_6_BUSINESS_TRAVEL"
    BUSINESS_TRAVEL = "BUSINESS_TRAVEL"  # Alias
    CAT_7_EMPLOYEE_COMMUTING = "CAT_7_EMPLOYEE_COMMUTING"
    EMPLOYEE_COMMUTING = "EMPLOYEE_COMMUTING"  # Alias
    CAT_8_UPSTREAM_LEASED_ASSETS = "CAT_8_UPSTREAM_LEASED_ASSETS"
    CAT_9_DOWNSTREAM_TRANSPORTATION = "CAT_9_DOWNSTREAM_TRANSPORTATION"
    CAT_10_PROCESSING_SOLD_PRODUCTS = "CAT_10_PROCESSING_SOLD_PRODUCTS"
    CAT_11_USE_SOLD_PRODUCTS = "CAT_11_USE_SOLD_PRODUCTS"
    CAT_12_END_OF_LIFE = "CAT_12_END_OF_LIFE"
    CAT_13_DOWNSTREAM_LEASED_ASSETS = "CAT_13_DOWNSTREAM_LEASED_ASSETS"
    CAT_14_FRANCHISES = "CAT_14_FRANCHISES"
    CAT_15_INVESTMENTS = "CAT_15_INVESTMENTS"

    ALL = [
        ELECTRICITY,
        PURCHASED_ELECTRICITY,
        PURCHASED_STEAM,
        PURCHASED_HEATING,
        PURCHASED_COOLING,
        STATIONARY_FUEL,
        STATIONARY_COMBUSTION,
        COMPANY_VEHICLES,
        MOBILE_COMBUSTION,
        REFRIGERANTS,
        FUGITIVE_EMISSIONS,
        PROCESS_EMISSIONS,
        PURCHASED_GOODS,
        CAT_1_PURCHASED_GOODS,
        CAT_2_CAPITAL_GOODS,
        CAT_3_FUEL_ENERGY_ACTIVITIES,
        CAT_4_UPSTREAM_TRANSPORTATION,
        FREIGHT_TRANSPORTATION,
        CAT_5_WASTE_GENERATED,
        WASTE,
        CAT_6_BUSINESS_TRAVEL,
        BUSINESS_TRAVEL,
        CAT_7_EMPLOYEE_COMMUTING,
        EMPLOYEE_COMMUTING,
        CAT_8_UPSTREAM_LEASED_ASSETS,
        CAT_9_DOWNSTREAM_TRANSPORTATION,
        CAT_10_PROCESSING_SOLD_PRODUCTS,
        CAT_11_USE_SOLD_PRODUCTS,
        CAT_12_END_OF_LIFE,
        CAT_13_DOWNSTREAM_LEASED_ASSETS,
        CAT_14_FRANCHISES,
        CAT_15_INVESTMENTS,
    ]


class ActivityReviewStatus:
    DRAFT = "DRAFT"
    PENDING_REVIEW = "PENDING_REVIEW"
    VERIFIED = "VERIFIED"
    REJECTED = "REJECTED"

    ALL = [DRAFT, PENDING_REVIEW, VERIFIED, REJECTED]


class ActivityRecord(BaseModel):
    """Canonical enterprise normalized activity data record."""
    __tablename__ = "activity_records"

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
    category = Column(String(50), nullable=False, index=True)
    activity_type = Column(String(100), nullable=True)
    activity_date = Column(Date, nullable=False, index=True)
    reporting_period = Column(String(20), nullable=True)  # e.g., "2026-Q1", "2026-10"

    # Operational inputs & normalized units
    quantity = Column(Float, nullable=False)
    unit = Column(String(30), nullable=False)  # Original unit
    normalized_quantity = Column(Float, nullable=False)
    normalized_unit = Column(String(30), nullable=False)  # Canonical standard unit

    # Source provenance
    source_supplier = Column(String(255), nullable=True)
    import_batch_id = Column(
        String(36),
        ForeignKey("import_batches.id", ondelete="SET NULL"),
        nullable=True,
        index=True
    )
    data_source = Column(String(50), nullable=False, default="MANUAL")  # MANUAL, CSV_IMPORT, EXCEL_IMPORT
    supporting_evidence_url = Column(String(500), nullable=True)
    supporting_evidence_filename = Column(String(255), nullable=True)

    # Verification & audit state
    review_status = Column(String(30), nullable=False, default=ActivityReviewStatus.PENDING_REVIEW, index=True)
    notes = Column(Text, nullable=True)
    record_metadata = Column(JSON, nullable=True)
    market_based_instrument = Column(String(100), nullable=True)  # PPA_SOLAR, GREEN_TARIFF, REC, etc.
    contract_emission_factor = Column(Float, nullable=True)  # Custom supplier/contract factor (e.g. 0.0)
    created_by = Column(
        String(36),
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True
    )

    # Relationships
    organization = relationship("Organization", backref="activity_records")
    organization_unit = relationship("OrganizationUnit", foreign_keys=[unit_id], backref="activity_records")
    import_batch = relationship("ImportBatch", back_populates="activity_records")
    creator = relationship("User", foreign_keys=[created_by])

    __table_args__ = (
        Index("ix_activity_records_org_cat_date", "organization_id", "category", "activity_date"),
        Index("ix_activity_records_org_review", "organization_id", "review_status"),
    )
