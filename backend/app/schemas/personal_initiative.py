"""
Personal Initiative & Attribution Schemas (US-10-P: Personal Reduction Attribution)
===================================================================================
Satisfies:
- FR-10-01: Create initiative with title, description, start date, category
- FR-10-02: Store initiative records persistently
- FR-10-03: Associate with personal activities & US-07 recommendations
- FR-10-04: Generate attribution report within 5 seconds
- FR-10-05: Before-and-after emission trend comparison
- FR-10-06: Comparable reporting periods and documented baseline
- FR-10-07: Display baseline, post-implementation, difference, and % change
- FR-10-09: Clearly label reductions as estimates
"""

from datetime import date
from typing import List, Optional, Dict, Any
from pydantic import BaseModel, Field, ConfigDict


class CreateInitiativeRequest(BaseModel):
    title: str = Field(..., min_length=2, max_length=255)
    description: Optional[str] = Field(None, max_length=1000)
    start_date: date = Field(..., description="Date the initiative / lifestyle change began")
    category: str = Field("transportation", description="transportation, electricity, diet, general")
    recommendation_key: Optional[str] = Field(None, description="Optional link to applied AI recommendation")
    target_reduction_percentage: float = Field(20.0, ge=1.0, le=90.0)


class UpdateInitiativeStatusRequest(BaseModel):
    status: str = Field(..., description="active, completed, evaluating")


class TrendDataPoint(BaseModel):
    date: str
    emissions_kg: float
    is_post_implementation: bool
    moving_average_7d: float


class InitiativeAttributionReport(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    initiative_id: str
    title: str
    description: Optional[str]
    start_date: str
    category: str
    recommendation_key: Optional[str]
    target_reduction_percentage: float
    status: str
    
    # Sufficiency flag
    has_sufficient_data: bool
    days_since_start: int
    data_sufficiency_message: str
    
    # Comparative Periods
    baseline_period_label: str
    post_period_label: str
    
    # Quantified Metrics (Clearly labelled as estimates FR-10-09)
    baseline_daily_emissions_kg: float
    post_daily_emissions_kg: float
    estimated_daily_reduction_kg: float
    estimated_annual_reduction_kg: float
    actual_percentage_reduction: float
    target_achieved: bool
    attribution_confidence_percentage: float
    
    # Time Series for Before-and-After Trend Chart (AC-10-03)
    trend_series: List[TrendDataPoint]
    
    methodology_statement: str
    generated_at: str


class PersonalInitiativeSummary(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    title: str
    description: Optional[str]
    start_date: str
    category: str
    recommendation_key: Optional[str]
    target_reduction_percentage: float
    status: str
    estimated_daily_saving_kg: Optional[float]
    percentage_reduction: Optional[float]
    has_sufficient_data: bool
