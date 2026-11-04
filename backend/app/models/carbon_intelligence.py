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
from app.models.base import BaseModel


class ForecastModelType(str, enum.Enum):
    LINEAR_REGRESSION = "LINEAR_REGRESSION"
    EXPONENTIAL_SMOOTHING = "EXPONENTIAL_SMOOTHING"
    MOVING_AVERAGE = "MOVING_AVERAGE"
    ENSEMBLE = "ENSEMBLE"


class DataSufficiencyLevel(str, enum.Enum):
    SUFFICIENT = "SUFFICIENT"
    LIMITED = "LIMITED"
    INSUFFICIENT = "INSUFFICIENT"


class ModelReliability(str, enum.Enum):
    HIGH = "HIGH"
    MEDIUM = "MEDIUM"
    LOW = "LOW"


class AnomalySeverity(str, enum.Enum):
    LOW = "LOW"
    MEDIUM = "MEDIUM"
    HIGH = "HIGH"
    CRITICAL = "CRITICAL"


class AnomalyMethod(str, enum.Enum):
    Z_SCORE = "Z_SCORE"
    IQR = "IQR"
    ROLLING_BASELINE = "ROLLING_BASELINE"


class RecommendationComplexity(str, enum.Enum):
    LOW = "LOW"
    MEDIUM = "MEDIUM"
    HIGH = "HIGH"


class RecommendationPriority(str, enum.Enum):
    LOW = "LOW"
    MEDIUM = "MEDIUM"
    HIGH = "HIGH"


class EmissionsForecast(BaseModel):
    """
    ML/Statistical Forecast entries.
    Strictly decoupled from official emissions ledger. Never mutates ledger entries.
    """
    __tablename__ = "emissions_forecasts"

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
    scope = Column(String(30), nullable=True, index=True)  # Null/TOTAL or specific scope
    forecast_period = Column(String(20), nullable=False, index=True)  # e.g. 2025-Q1, 2025-04
    predicted_tco2e = Column(Float, nullable=False)
    lower_bound_80 = Column(Float, nullable=True)
    upper_bound_80 = Column(Float, nullable=True)
    lower_bound_95 = Column(Float, nullable=True)
    upper_bound_95 = Column(Float, nullable=True)
    model_type = Column(String(50), nullable=False)
    model_version = Column(String(30), nullable=False, default="1.0.0")
    training_start_period = Column(String(20), nullable=True)
    training_end_period = Column(String(20), nullable=True)
    data_points_count = Column(Integer, nullable=False, default=0)
    evaluation_metrics = Column(JSON, nullable=True)  # {"mae": X, "mape": Y, "rmse": Z}
    data_sufficiency = Column(String(30), nullable=False, default=DataSufficiencyLevel.SUFFICIENT.value)
    model_reliability = Column(String(30), nullable=False, default=ModelReliability.HIGH.value)
    is_active = Column(Boolean, nullable=False, default=True)

    __table_args__ = (
        Index("idx_forecast_org_period", "organization_id", "forecast_period"),
    )


class EmissionsAnomaly(BaseModel):
    """
    Detected anomalies across activity consumption, emissions, or unit intensities.
    Traceable to source ledger or activity records without modifying them.
    """
    __tablename__ = "emissions_anomalies"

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
    activity_record_id = Column(
        String(36),
        ForeignKey("activity_records.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
    ledger_entry_id = Column(
        String(36),
        ForeignKey("emissions_ledger.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
    scope = Column(String(30), nullable=False, index=True)
    category = Column(String(80), nullable=True)
    reporting_period = Column(String(20), nullable=False, index=True)
    observed_value = Column(Float, nullable=False)
    expected_baseline = Column(Float, nullable=False)
    deviation_percentage = Column(Float, nullable=False)
    detection_method = Column(String(50), nullable=False)  # Z_SCORE, IQR, ROLLING_BASELINE
    severity = Column(String(20), nullable=False)  # LOW, MEDIUM, HIGH, CRITICAL
    metric_name = Column(String(100), nullable=False, default="emissions_tco2e")
    explanation = Column(Text, nullable=False)
    status = Column(String(30), nullable=False, default="DETECTED")
    metadata_json = Column(JSON, nullable=True)

    __table_args__ = (
        Index("idx_anomaly_org_period", "organization_id", "reporting_period"),
    )


class ReductionRecommendation(BaseModel):
    """
    Deterministic & AI-assisted carbon reduction initiatives.
    Contains transparent calculation basis, assumptions, complexity, and ledger traceability.
    """
    __tablename__ = "reduction_recommendations"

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
    scope = Column(String(30), nullable=False, index=True)
    category = Column(String(80), nullable=True)
    opportunity_type = Column(String(60), nullable=False)
    title = Column(String(200), nullable=False)
    description = Column(Text, nullable=False)
    interventions = Column(JSON, nullable=True)  # List[str] of concrete action steps
    estimated_reduction_tco2e = Column(Float, nullable=False)
    reduction_percentage = Column(Float, nullable=False)
    calculation_basis = Column(Text, nullable=False)
    assumptions = Column(Text, nullable=False)
    implementation_complexity = Column(String(20), nullable=False, default=RecommendationComplexity.MEDIUM.value)
    priority = Column(String(20), nullable=False, default=RecommendationPriority.MEDIUM.value)
    is_ai_generated = Column(Boolean, nullable=False, default=False)
    ai_explanation = Column(Text, nullable=True)
    supporting_ledger_ids = Column(JSON, nullable=True)  # List[str] UUIDs
    supporting_activity_ids = Column(JSON, nullable=True)  # List[str] UUIDs
    status = Column(String(30), nullable=False, default="PROPOSED")

    __table_args__ = (
        Index("idx_recommendation_org_scope", "organization_id", "scope"),
    )
