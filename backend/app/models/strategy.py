import enum
from sqlalchemy import (
    Column,
    String,
    Float,
    Integer,
    Boolean,
    ForeignKey,
    Index,
    JSON,
    Text,
)
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class TargetType(str, enum.Enum):
    ABSOLUTE = "ABSOLUTE"
    INTENSITY = "INTENSITY"


class TargetStatus(str, enum.Enum):
    ACTIVE = "ACTIVE"
    ON_TRACK = "ON_TRACK"
    BEHIND = "BEHIND"
    AT_RISK = "AT_RISK"
    ACHIEVED = "ACHIEVED"
    EXPIRED = "EXPIRED"
    ARCHIVED = "ARCHIVED"


class PathwayType(str, enum.Enum):
    LINEAR = "LINEAR"
    CUSTOM_MILESTONES = "CUSTOM_MILESTONES"


class IntensityMetric(str, enum.Enum):
    REVENUE = "REVENUE"
    HEADCOUNT = "HEADCOUNT"
    FLOOR_AREA = "FLOOR_AREA"
    PRODUCTION_UNITS = "PRODUCTION_UNITS"


class ScenarioStatus(str, enum.Enum):
    DRAFT = "DRAFT"
    ACTIVE = "ACTIVE"
    ARCHIVED = "ARCHIVED"


class InterventionType(str, enum.Enum):
    SOLAR_PV = "SOLAR_PV"
    RENEWABLE_PPA = "RENEWABLE_PPA"
    FLEET_ELECTRIFICATION = "FLEET_ELECTRIFICATION"
    FUEL_SWITCHING = "FUEL_SWITCHING"
    BOILER_EFFICIENCY = "BOILER_EFFICIENCY"
    ENERGY_EFFICIENCY = "ENERGY_EFFICIENCY"
    BUSINESS_TRAVEL_REDUCTION = "BUSINESS_TRAVEL_REDUCTION"
    EMPLOYEE_COMMUTING = "EMPLOYEE_COMMUTING"
    SUPPLIER_DECARBONIZATION = "SUPPLIER_DECARBONIZATION"
    WASTE_REDUCTION = "WASTE_REDUCTION"
    CUSTOM = "CUSTOM"


class ReductionTarget(BaseModel):
    """
    Enterprise emissions reduction target adhering to GHG Protocol principles.
    Supports absolute and intensity targets, organizational scoping, and milestone pathways.
    """
    __tablename__ = "reduction_targets"

    organization_id = Column(
        String(36),
        ForeignKey("organizations.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    unit_id = Column(
        String(36),
        ForeignKey("organization_units.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
    name = Column(String(255), nullable=False)
    description = Column(Text, nullable=True)
    scope = Column(String(30), nullable=True)  # ALL, SCOPE_1, SCOPE_2_LOCATION, SCOPE_2_MARKET, SCOPE_3
    category = Column(String(100), nullable=True)  # Specific GHG category or None for all
    target_type = Column(String(30), nullable=False, default=TargetType.ABSOLUTE.value)
    intensity_metric = Column(String(50), nullable=True)
    intensity_unit = Column(String(50), nullable=True)
    baseline_year = Column(Integer, nullable=False)
    baseline_period = Column(String(20), nullable=True)
    baseline_value = Column(Float, nullable=False)  # tCO2e or tCO2e/unit
    target_year = Column(Integer, nullable=False)
    target_period = Column(String(20), nullable=True)
    target_reduction_percentage = Column(Float, nullable=False)  # e.g. 50.0 for 50%
    target_value = Column(Float, nullable=False)  # Target emissions or intensity value
    pathway_type = Column(String(30), nullable=False, default=PathwayType.LINEAR.value)
    status = Column(String(30), nullable=False, default=TargetStatus.ACTIVE.value)
    scope2_method = Column(String(30), nullable=False, default="LOCATION_BASED")
    metadata_json = Column(JSON, nullable=True)
    created_by_user_id = Column(String(36), ForeignKey("users.id", ondelete="SET NULL"), nullable=True)

    milestones = relationship(
        "TargetMilestone",
        back_populates="target",
        cascade="all, delete-orphan",
        order_by="TargetMilestone.milestone_year",
    )

    __table_args__ = (
        Index("idx_reduction_target_org_status", "organization_id", "status"),
        Index("idx_reduction_target_org_year", "organization_id", "target_year"),
    )


class TargetMilestone(BaseModel):
    """
    Annual milestone within an emissions reduction target pathway.
    """
    __tablename__ = "target_milestones"

    target_id = Column(
        String(36),
        ForeignKey("reduction_targets.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    milestone_year = Column(Integer, nullable=False)
    expected_reduction_percentage = Column(Float, nullable=False)
    target_emissions_tco2e = Column(Float, nullable=False)
    actual_emissions_tco2e = Column(Float, nullable=True)  # Populated from Phase 3 verified ledger
    is_achieved = Column(Boolean, nullable=False, default=False)
    metadata_json = Column(JSON, nullable=True)

    target = relationship("ReductionTarget", back_populates="milestones")

    __table_args__ = (
        Index("idx_milestone_target_year", "target_id", "milestone_year", unique=True),
    )


class DecarbonizationScenario(BaseModel):
    """
    Named decarbonization scenario containing multiple operational and technological interventions.
    """
    __tablename__ = "decarbonization_scenarios"

    organization_id = Column(
        String(36),
        ForeignKey("organizations.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    unit_id = Column(
        String(36),
        ForeignKey("organization_units.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
    name = Column(String(255), nullable=False)
    description = Column(Text, nullable=True)
    baseline_year = Column(Integer, nullable=False)
    target_year = Column(Integer, nullable=False)
    scope2_method = Column(String(30), nullable=False, default="LOCATION_BASED")
    status = Column(String(30), nullable=False, default=ScenarioStatus.ACTIVE.value)
    currency = Column(String(10), nullable=False, default="INR")
    current_version = Column(Integer, nullable=False, default=1)
    metadata_json = Column(JSON, nullable=True)
    created_by_user_id = Column(String(36), ForeignKey("users.id", ondelete="SET NULL"), nullable=True)

    interventions = relationship(
        "ScenarioIntervention",
        back_populates="scenario",
        cascade="all, delete-orphan",
        order_by="ScenarioIntervention.start_year",
    )
    versions = relationship(
        "ScenarioVersion",
        back_populates="scenario",
        cascade="all, delete-orphan",
        order_by="ScenarioVersion.version_number.desc()",
    )

    __table_args__ = (
        Index("idx_scenario_org_status", "organization_id", "status"),
    )


class ScenarioIntervention(BaseModel):
    """
    Specific decarbonization intervention applied within a scenario.
    """
    __tablename__ = "scenario_interventions"

    scenario_id = Column(
        String(36),
        ForeignKey("decarbonization_scenarios.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    organization_id = Column(
        String(36),
        ForeignKey("organizations.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    unit_id = Column(
        String(36),
        ForeignKey("organization_units.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
    name = Column(String(255), nullable=False)
    intervention_type = Column(String(50), nullable=False)
    scope = Column(String(30), nullable=False)
    category = Column(String(100), nullable=False)
    start_year = Column(Integer, nullable=False)
    completion_year = Column(Integer, nullable=False)
    baseline_emissions_tco2e = Column(Float, nullable=False, default=0.0)
    reduction_percentage = Column(Float, nullable=False)  # 0.0 to 100.0%
    annual_reduction_tco2e = Column(Float, nullable=False, default=0.0)
    cumulative_reduction_tco2e = Column(Float, nullable=False, default=0.0)
    capex = Column(Float, nullable=True)
    annual_opex_savings = Column(Float, nullable=True)
    annual_opex_cost = Column(Float, nullable=True)
    carbon_price_per_tco2e = Column(Float, nullable=True)
    discount_rate = Column(Float, nullable=True)
    payback_period_years = Column(Float, nullable=True)
    npv = Column(Float, nullable=True)
    cost_per_tco2e_avoided = Column(Float, nullable=True)
    is_eligible = Column(Boolean, nullable=False, default=True)
    eligibility_reason = Column(String(255), nullable=True)
    assumptions_json = Column(JSON, nullable=True)

    scenario = relationship("DecarbonizationScenario", back_populates="interventions")

    __table_args__ = (
        Index("idx_intervention_scenario_scope", "scenario_id", "scope"),
    )


class ScenarioVersion(BaseModel):
    """
    Immutable snapshot of a scenario version and its calculation results for audit reproducibility.
    """
    __tablename__ = "scenario_versions"

    scenario_id = Column(
        String(36),
        ForeignKey("decarbonization_scenarios.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    version_number = Column(Integer, nullable=False)
    name = Column(String(255), nullable=False)
    description = Column(Text, nullable=True)
    snapshot_data = Column(JSON, nullable=False)  # Complete frozen state of scenario and interventions
    created_by_user_id = Column(String(36), ForeignKey("users.id", ondelete="SET NULL"), nullable=True)

    scenario = relationship("DecarbonizationScenario", back_populates="versions")

    __table_args__ = (
        Index("idx_scenario_version_unique", "scenario_id", "version_number", unique=True),
    )

