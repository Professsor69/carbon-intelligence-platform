from typing import List, Optional
from datetime import datetime
from pydantic import BaseModel, ConfigDict, Field


class CarbonPriceMetricResponse(BaseModel):
    region: str
    pricing_scheme: str
    price_per_tco2e: float
    currency: str
    price_usd: float
    change_24h_percent: float
    volatility_index: str
    last_refreshed_at: datetime
    data_source: str
    is_stale: bool = False

    model_config = ConfigDict(from_attributes=True)


class MonthlyCorrelationDataPoint(BaseModel):
    month: str  # e.g. "2025-11"
    month_label: str  # e.g. "Nov 2025"
    scope1_tco2e: float
    scope2_tco2e: float
    scope3_tco2e: float
    total_emissions_tco2e: float
    carbon_price_per_tco2e: float
    direct_tax_liability_usd: float
    energy_surcharge_cost_usd: float
    supply_chain_exposure_usd: float
    total_financial_cost_usd: float
    operational_cost_ratio_percent: float


class FinancialSummaryMetrics(BaseModel):
    total_emissions_12m_tco2e: float
    total_financial_liability_12m_usd: float
    annualized_projected_cost_usd: float
    average_monthly_cost_usd: float
    highest_cost_month: str
    highest_cost_amount_usd: float
    yoy_change_percent: float
    effective_carbon_price_usd: float
    potential_savings_20pct_reduction: float
    potential_savings_30pct_reduction: float
    potential_savings_50pct_reduction: float
    data_refresh_status: str


class FinancialCorrelationResponse(BaseModel):
    organization_id: str
    organization_name: str
    region: str
    pricing_metric: CarbonPriceMetricResponse
    time_series: List[MonthlyCorrelationDataPoint]
    summary: FinancialSummaryMetrics


class ScenarioSimulationRequest(BaseModel):
    reduction_percentage: float = Field(..., ge=0, le=100)
    target_region: Optional[str] = None
    custom_carbon_price: Optional[float] = None
    baseline_emissions_override: Optional[float] = None


class ScenarioSimulationResponse(BaseModel):
    reduction_percentage: float
    region_used: str
    carbon_price_used: float
    baseline_emissions_tco2e: float
    simulated_emissions_tco2e: float
    baseline_financial_cost_usd: float
    simulated_financial_cost_usd: float
    estimated_annual_savings_usd: float
    projected_5yr_savings_usd: float
    us06_simulation_contract_version: str = "1.0"
