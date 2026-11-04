from datetime import datetime, date
from typing import List, Dict, Any, Optional
from pydantic import BaseModel, ConfigDict, Field


# -------------------------------------------------------------
# Hotspot Schemas
# -------------------------------------------------------------
class ScopeCategoryHotspot(BaseModel):
    scope: str
    category: str
    emissions_tco2e: float
    percentage_contribution: float
    entries_count: int
    rank: int


class UnitHotspot(BaseModel):
    unit_id: Optional[str] = None
    unit_name: str
    unit_type: Optional[str] = None
    emissions_tco2e: float
    percentage_contribution: float
    rank: int


class SourceHotspot(BaseModel):
    ledger_id: str
    activity_id: Optional[str] = None
    source_name: str
    scope: str
    category: str
    emissions_tco2e: float
    percentage_contribution: float
    activity_date: Optional[date] = None


class PeriodVariance(BaseModel):
    current_period: str
    previous_period: Optional[str] = None
    current_emissions_tco2e: float
    previous_emissions_tco2e: Optional[float] = None
    absolute_change_tco2e: Optional[float] = None
    percentage_change: Optional[float] = None


class ConcentrationMetric(BaseModel):
    top_20_percent_contribution: float
    total_sources_count: int
    top_sources_count: int
    is_concentrated: bool


class HotspotsResponse(BaseModel):
    organization_id: str
    reporting_period: Optional[str] = None
    accounting_basis: str = "LOCATION_BASED"
    total_emissions_tco2e: float
    has_sufficient_data: bool
    data_note: Optional[str] = None
    scope_hotspots: List[ScopeCategoryHotspot] = []
    unit_hotspots: List[UnitHotspot] = []
    top_sources: List[SourceHotspot] = []
    period_variance: Optional[PeriodVariance] = None
    concentration: Optional[ConcentrationMetric] = None
    generated_at: datetime


# -------------------------------------------------------------
# Historical Trends Schemas
# -------------------------------------------------------------
class PeriodTrendPoint(BaseModel):
    period: str
    total_tco2e: float
    scope_1_tco2e: float
    scope_2_location_tco2e: float
    scope_2_market_tco2e: float
    scope_3_tco2e: float
    category_breakdown: Dict[str, float] = {}


class IntensityMetric(BaseModel):
    metric_name: str
    denominator_name: str
    denominator_unit: str
    denominator_value: float
    intensity_value: float
    intensity_unit: str
    reporting_period: Optional[str] = None


class TrendsResponse(BaseModel):
    organization_id: str
    frequency: str
    accounting_basis: str = "LOCATION_BASED"
    trends: List[PeriodTrendPoint] = []
    intensity_metrics: List[IntensityMetric] = []
    unit_breakdowns: Dict[str, List[Dict[str, Any]]] = {}
    generated_at: datetime


# -------------------------------------------------------------
# Forecasting Schemas
# -------------------------------------------------------------
class ForecastDataPoint(BaseModel):
    forecast_period: str
    predicted_tco2e: float
    lower_bound_80: Optional[float] = None
    upper_bound_80: Optional[float] = None
    lower_bound_95: Optional[float] = None
    upper_bound_95: Optional[float] = None


class ForecastEvaluationMetrics(BaseModel):
    mae: Optional[float] = None
    mape: Optional[float] = None
    rmse: Optional[float] = None
    backtest_periods: int = 0
    selected_reason: Optional[str] = None


class ForecastResponse(BaseModel):
    organization_id: str
    unit_id: Optional[str] = None
    scope: Optional[str] = None
    accounting_basis: Optional[str] = "LOCATION_BASED"
    model_type: str
    model_version: str
    data_sufficiency: str
    model_reliability: str
    sufficiency_reason: Optional[str] = None
    training_start_period: Optional[str] = None
    training_end_period: Optional[str] = None
    historical_data_points: int = 0
    evaluation_metrics: Optional[ForecastEvaluationMetrics] = None
    forecast_points: List[ForecastDataPoint] = []
    historical_points: List[Dict[str, Any]] = []
    generated_at: datetime


class ForecastRefreshRequest(BaseModel):
    unit_id: Optional[str] = None
    scope: Optional[str] = None
    scope2_method: Optional[str] = "LOCATION_BASED"
    periods_ahead: int = Field(4, ge=1, le=12)
    force_retrain: bool = False


# -------------------------------------------------------------
# Anomaly Detection Schemas
# -------------------------------------------------------------
class AnomalyItem(BaseModel):
    id: str
    organization_id: str
    unit_id: Optional[str] = None
    unit_name: Optional[str] = None
    activity_record_id: Optional[str] = None
    ledger_entry_id: Optional[str] = None
    scope: str
    category: Optional[str] = None
    reporting_period: str
    observed_value: float
    expected_baseline: float
    deviation_percentage: float
    detection_method: str
    severity: str
    metric_name: str
    explanation: str
    status: str
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class AnomaliesResponse(BaseModel):
    organization_id: str
    total_count: int
    critical_count: int
    high_count: int
    medium_count: int
    low_count: int
    anomalies: List[AnomalyItem] = []
    generated_at: datetime


# -------------------------------------------------------------
# Reduction Recommendations Schemas
# -------------------------------------------------------------
class RecommendationItem(BaseModel):
    id: str
    organization_id: str
    unit_id: Optional[str] = None
    unit_name: Optional[str] = None
    scope: str
    category: Optional[str] = None
    accounting_basis: str = "LOCATION_BASED"
    estimate_type: str = "SCENARIO_ESTIMATE"
    opportunity_type: str
    title: str
    description: str
    interventions: List[str] = []
    estimated_reduction_tco2e: float
    reduction_percentage: float
    calculation_basis: str
    assumptions: str
    implementation_complexity: str
    priority: str
    is_ai_generated: bool
    ai_explanation: Optional[str] = None
    supporting_ledger_ids: Optional[List[str]] = None
    supporting_activity_ids: Optional[List[str]] = None
    status: str
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class RecommendationsResponse(BaseModel):
    organization_id: str
    accounting_basis: str = "LOCATION_BASED"
    estimate_type: str = "SCENARIO_ESTIMATE"
    total_potential_reduction_tco2e: float
    recommendations: List[RecommendationItem] = []
    generated_at: datetime


# -------------------------------------------------------------
# Overall Intelligence Summary
# -------------------------------------------------------------
class IntelligenceSummaryResponse(BaseModel):
    organization_id: str
    accounting_basis: str = "LOCATION_BASED"
    total_official_emissions_tco2e: float
    top_hotspot_category: Optional[str] = None
    top_hotspot_scope: Optional[str] = None
    top_hotspot_percentage: Optional[float] = None
    forecast_next_period: Optional[str] = None
    forecast_next_predicted_tco2e: Optional[float] = None
    forecast_reliability: Optional[str] = None
    active_anomalies_count: int = 0
    critical_anomalies_count: int = 0
    total_reduction_potential_tco2e: float = 0.0
    recommendations_count: int = 0
    generated_at: datetime
