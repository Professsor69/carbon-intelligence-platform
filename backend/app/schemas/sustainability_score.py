"""
Personal Sustainability Score Schemas (US-09-P: Personal Sustainability Scoring)
================================================================================
Satisfies:
- FR-09-01: Normalized score 0-100 or A-F grading scale
- FR-09-02: Consistent scoring methodology based on footprint reduction & efficiency
- FR-09-04: Display current score on personal dashboard
- FR-09-05: Maintain historical scores for trend analysis
- FR-09-06: Explain principal factors contributing to score
- FR-09-07: Handle missing data and provisional coverage transparently
"""

from typing import List, Optional, Dict, Any
from pydantic import BaseModel, Field, ConfigDict


class ScoreFactorBreakdown(BaseModel):
    factor_name: str
    achieved_score: float
    max_score: float
    weight_percentage: float
    rating: str  # Excellent, Good, Fair, Needs Attention
    description: str


class ScoreTrendPoint(BaseModel):
    period: str  # e.g., "2026-05", "2026-06", "Current"
    score: int
    grade: str
    emissions_daily_kg: float


class PersonalSustainabilityScoreResponse(BaseModel):
    score: int = Field(..., ge=0, le=100, description="Normalized score 0-100")
    grade: str = Field(..., description="Letter grade: A+, A, B, C, D, F")
    is_provisional: bool = Field(..., description="True if tracked days < 7")
    period_date: str
    headline: str
    explanation: str
    primary_strength: str
    primary_improvement_area: str
    factors: List[ScoreFactorBreakdown]
    historical_trend: List[ScoreTrendPoint]
    tracked_days_count: int
    data_confidence_percentage: float
    recalculated_at: str
