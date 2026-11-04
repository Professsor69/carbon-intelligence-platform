from typing import Optional, List, Dict, Any
from datetime import datetime
from pydantic import BaseModel, ConfigDict, Field


# ── Target Schemas ────────────────────────────────────────────────────────────

class MilestoneCreate(BaseModel):
    milestone_year: int = Field(..., ge=2020, le=2100)
    expected_reduction_percentage: float = Field(..., ge=0.0, le=100.0)
    target_emissions_tco2e: Optional[float] = None


class MilestoneItem(BaseModel):
    id: str
    target_id: str
    milestone_year: int
    expected_reduction_percentage: float
    target_emissions_tco2e: float
    actual_emissions_tco2e: Optional[float] = None
    is_achieved: bool = False
    metadata_json: Optional[Dict[str, Any]] = None

    model_config = ConfigDict(from_attributes=True)


class TargetCreateRequest(BaseModel):
    name: str = Field(..., min_length=2, max_length=255)
    description: Optional[str] = None
    unit_id: Optional[str] = None
    scope: Optional[str] = None  # ALL, SCOPE_1, SCOPE_2_LOCATION, SCOPE_2_MARKET, SCOPE_3
    category: Optional[str] = None
    target_type: str = Field("ABSOLUTE", description="ABSOLUTE or INTENSITY")
    intensity_metric: Optional[str] = None  # REVENUE, HEADCOUNT, FLOOR_AREA, PRODUCTION_UNITS
    intensity_unit: Optional[str] = None
    baseline_year: int = Field(..., ge=2015, le=2050)
    baseline_period: Optional[str] = None
    baseline_value: Optional[float] = None  # If omitted, auto-calculated from Phase 3 verified ledger
    target_year: int = Field(..., ge=2024, le=2100)
    target_period: Optional[str] = None
    target_reduction_percentage: float = Field(..., gt=0.0, le=100.0)
    pathway_type: str = Field("LINEAR", description="LINEAR or CUSTOM_MILESTONES")
    scope2_method: str = Field("LOCATION_BASED", description="LOCATION_BASED or MARKET_BASED")
    custom_milestones: Optional[List[MilestoneCreate]] = None
    metadata_json: Optional[Dict[str, Any]] = None


class TargetUpdateRequest(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None
    status: Optional[str] = None
    target_reduction_percentage: Optional[float] = Field(None, gt=0.0, le=100.0)
    metadata_json: Optional[Dict[str, Any]] = None


class TargetResponse(BaseModel):
    id: str
    organization_id: str
    unit_id: Optional[str] = None
    unit_name: Optional[str] = None
    name: str
    description: Optional[str] = None
    scope: Optional[str] = None
    category: Optional[str] = None
    target_type: str
    intensity_metric: Optional[str] = None
    intensity_unit: Optional[str] = None
    baseline_year: int
    baseline_period: Optional[str] = None
    baseline_value: float
    target_year: int
    target_period: Optional[str] = None
    target_reduction_percentage: float
    target_value: float
    pathway_type: str
    status: str
    scope2_method: str
    metadata_json: Optional[Dict[str, Any]] = None
    created_at: Optional[datetime] = None
    updated_at: Optional[datetime] = None
    milestones: List[MilestoneItem] = []

    model_config = ConfigDict(from_attributes=True)


class TargetListResponse(BaseModel):
    organization_id: str
    total_count: int
    targets: List[TargetResponse]


class ScopeProgressItem(BaseModel):
    scope: str
    baseline_emissions_tco2e: float
    current_emissions_tco2e: float
    reduction_achieved_tco2e: float
    reduction_percentage: float


class UnitProgressItem(BaseModel):
    unit_id: str
    unit_name: str
    baseline_emissions_tco2e: float
    current_emissions_tco2e: float
    reduction_achieved_tco2e: float


class TargetProgressResponse(BaseModel):
    target_id: str
    target_name: str
    organization_id: str
    unit_id: Optional[str] = None
    baseline_year: int
    baseline_emissions_tco2e: float
    target_year: int
    target_emissions_tco2e: float
    current_year: int
    current_actual_emissions_tco2e: float
    expected_milestone_emissions_tco2e: float
    reduction_achieved_tco2e: float
    reduction_achieved_percentage: float
    reduction_remaining_tco2e: float
    target_achievement_percentage: float
    status: str  # ON_TRACK, AHEAD, BEHIND, NOT_STARTED, ACHIEVED
    scope2_method: str
    scope_breakdown: List[ScopeProgressItem] = []
    unit_breakdown: List[UnitProgressItem] = []
    data_source: str = "PHASE_3_VERIFIED_LEDGER_ONLY"
    generated_at: datetime


# ── Scenario & Intervention Schemas ───────────────────────────────────────────

class InterventionCreateRequest(BaseModel):
    name: str = Field(..., min_length=2, max_length=255)
    intervention_type: str
    scope: str
    category: str
    unit_id: Optional[str] = None
    start_year: int = Field(..., ge=2024, le=2050)
    completion_year: int = Field(..., ge=2024, le=2055)
    reduction_percentage: float = Field(..., gt=0.0, le=100.0)
    capex: Optional[float] = Field(None, ge=0.0)
    annual_opex_savings: Optional[float] = Field(None, ge=0.0)
    annual_opex_cost: Optional[float] = Field(None, ge=0.0)
    carbon_price_per_tco2e: Optional[float] = Field(None, ge=0.0)
    discount_rate: Optional[float] = Field(None, ge=0.0, le=1.0)
    assumptions_json: Optional[Dict[str, Any]] = None


class InterventionUpdateRequest(BaseModel):
    name: Optional[str] = None
    reduction_percentage: Optional[float] = Field(None, gt=0.0, le=100.0)
    start_year: Optional[int] = None
    completion_year: Optional[int] = None
    capex: Optional[float] = None
    annual_opex_savings: Optional[float] = None
    annual_opex_cost: Optional[float] = None
    carbon_price_per_tco2e: Optional[float] = None
    discount_rate: Optional[float] = None
    assumptions_json: Optional[Dict[str, Any]] = None


class InterventionResponse(BaseModel):
    id: str
    scenario_id: str
    organization_id: str
    unit_id: Optional[str] = None
    unit_name: Optional[str] = None
    name: str
    intervention_type: str
    scope: str
    category: str
    start_year: int
    completion_year: int
    baseline_emissions_tco2e: float
    reduction_percentage: float
    annual_reduction_tco2e: float
    cumulative_reduction_tco2e: float
    capex: Optional[float] = None
    annual_opex_savings: Optional[float] = None
    annual_opex_cost: Optional[float] = None
    carbon_price_per_tco2e: Optional[float] = None
    discount_rate: Optional[float] = None
    payback_period_years: Optional[float] = None
    npv: Optional[float] = None
    cost_per_tco2e_avoided: Optional[float] = None
    is_eligible: bool = True
    eligibility_reason: Optional[str] = None
    assumptions_json: Optional[Dict[str, Any]] = None
    created_at: Optional[datetime] = None

    model_config = ConfigDict(from_attributes=True)


class ScenarioCreateRequest(BaseModel):
    name: str = Field(..., min_length=2, max_length=255)
    description: Optional[str] = None
    unit_id: Optional[str] = None
    baseline_year: int = Field(..., ge=2015, le=2050)
    target_year: int = Field(..., ge=2024, le=2100)
    scope2_method: str = Field("LOCATION_BASED", description="LOCATION_BASED or MARKET_BASED")
    currency: str = Field("INR", description="INR, USD, EUR, GBP")
    metadata_json: Optional[Dict[str, Any]] = None
    interventions: Optional[List[InterventionCreateRequest]] = None


class ScenarioUpdateRequest(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None
    status: Optional[str] = None
    currency: Optional[str] = None
    metadata_json: Optional[Dict[str, Any]] = None


class ScenarioVersionCreateRequest(BaseModel):
    name: str = Field(..., min_length=2, max_length=255)
    description: Optional[str] = None


class ScenarioVersionResponse(BaseModel):
    id: str
    scenario_id: str
    version_number: int
    name: str
    description: Optional[str] = None
    snapshot_data: Dict[str, Any]
    created_at: Optional[datetime] = None

    model_config = ConfigDict(from_attributes=True)


# ── Simulation & Comparison Schemas ──────────────────────────────────────────

class OverlapWarning(BaseModel):
    scope: str
    category: str
    unit_id: Optional[str] = None
    interventions_involved: List[str]
    nominal_reduction_tco2e: float
    adjusted_reduction_tco2e: float
    overlap_difference_tco2e: float
    explanation: str


class FinancialAssessment(BaseModel):
    currency: str = "INR"
    is_complete: bool = False
    missing_inputs: List[str] = []
    total_capex: Optional[float] = None
    total_annual_opex_savings: Optional[float] = None
    total_annual_opex_cost: Optional[float] = None
    net_annual_savings: Optional[float] = None
    payback_period_years: Optional[float] = None
    npv: Optional[float] = None
    discount_rate_applied: Optional[float] = None
    cumulative_tco2e_avoided: float = 0.0
    cost_per_tco2e_avoided: Optional[float] = None
    carbon_price_sensitivity: List[Dict[str, Any]] = []


class AnnualPathwayPoint(BaseModel):
    year: int
    baseline_emissions_tco2e: float
    simulated_emissions_tco2e: float
    annual_reduction_tco2e: float
    cumulative_reduction_tco2e: float
    active_interventions_count: int


class ScopeReductionBreakdown(BaseModel):
    scope: str
    baseline_emissions_tco2e: float
    simulated_emissions_tco2e: float
    reduction_tco2e: float
    reduction_percentage: float


class SimulationResult(BaseModel):
    scenario_id: str
    scenario_name: str
    organization_id: str
    scope2_method: str
    baseline_year: int
    target_year: int
    baseline_emissions_tco2e: float
    target_year_simulated_emissions_tco2e: float
    total_annual_reduction_tco2e: float
    total_cumulative_reduction_tco2e: float
    reduction_percentage: float
    pathway: List[AnnualPathwayPoint] = []
    scope_breakdown: List[ScopeReductionBreakdown] = []
    category_breakdown: List[Dict[str, Any]] = []
    overlaps_detected: List[OverlapWarning] = []
    financial_assessment: FinancialAssessment
    interventions_count: int
    generated_at: datetime


class ScenarioResponse(BaseModel):
    id: str
    organization_id: str
    unit_id: Optional[str] = None
    unit_name: Optional[str] = None
    name: str
    description: Optional[str] = None
    baseline_year: int
    target_year: int
    scope2_method: str
    status: str
    currency: str
    current_version: int
    metadata_json: Optional[Dict[str, Any]] = None
    created_at: Optional[datetime] = None
    updated_at: Optional[datetime] = None
    interventions: List[InterventionResponse] = []
    simulation_result: Optional[SimulationResult] = None

    model_config = ConfigDict(from_attributes=True)


class ScenarioListResponse(BaseModel):
    organization_id: str
    total_count: int
    scenarios: List[ScenarioResponse]


class ScenarioCompareRequest(BaseModel):
    scenario_ids: List[str] = Field(..., min_length=2, max_length=5)


class ScenarioComparisonItem(BaseModel):
    scenario_id: str
    scenario_name: str
    version_number: int
    baseline_emissions_tco2e: float
    target_year_simulated_emissions_tco2e: float
    annual_reduction_tco2e: float
    cumulative_reduction_tco2e: float
    reduction_percentage: float
    interventions_count: int
    total_capex: Optional[float] = None
    payback_period_years: Optional[float] = None
    npv: Optional[float] = None
    cost_per_tco2e_avoided: Optional[float] = None
    pathway: List[AnnualPathwayPoint] = []


class ScenarioCompareResponse(BaseModel):
    organization_id: str
    baseline_year: int
    target_year: int
    scope2_method: str
    currency: str
    scenarios: List[ScenarioComparisonItem]
    generated_at: datetime


class InterventionTemplateItem(BaseModel):
    intervention_type: str
    title: str
    description: str
    default_scope: str
    default_category: str
    typical_reduction_range: str
    typical_payback_years: str
    required_inputs: List[str]
    assumptions_summary: str

