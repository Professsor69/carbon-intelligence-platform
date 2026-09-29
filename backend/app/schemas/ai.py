"""
AI Recommendations — Pydantic Schemas
=======================================
Task-701 / US-7  (FR-AI-001, FR-AI-003, FR-AI-007)

Schemas:
    RecommendationItem        — a single AI-generated recommendation card
    RecommendationsResponse   — the full GET response (list of cards + metadata)
    ApplyRecommendationRequest — body for POST /ai/recommendations/{key}/apply
    ApplyRecommendationResponse— confirmation returned after applying
    AppliedRecommendationOut  — shape of a persisted log entry
"""

from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, Field, ConfigDict


# ---------------------------------------------------------------------------
# Effort levels for ranking recommendations (FR-AI-003)
# ---------------------------------------------------------------------------
EFFORT_LOW = "Low"
EFFORT_MEDIUM = "Medium"
EFFORT_HIGH = "High"


class RecommendationItem(BaseModel):
    """
    A single AI-generated recommendation presented on the dashboard.
    Ranked by estimated_saving_kg_co2e_per_year descending (FR-AI-003).
    """

    # Stable slug used as the key in the Apply endpoint
    key: str = Field(..., description="Stable identifier, e.g. 'switch_to_ev'")

    # Display fields
    title: str = Field(..., description="Short action headline")
    description: str = Field(..., description="2–3 sentence explanation with data rationale")
    category: str = Field(..., description="Emission category targeted, e.g. 'transportation'")
    icon: str = Field(..., description="Material icon name hint for the UI")

    # Impact metrics
    estimated_saving_kg_co2e_per_year: float = Field(
        ..., description="Projected annual CO₂e saving in kg"
    )
    effort_level: str = Field(
        ..., description="Low | Medium | High — user effort required"
    )
    estimated_cost_saving_usd_per_year: Optional[float] = Field(
        None, description="Optional annual cost saving in USD"
    )

    # Whether the user has already applied this recommendation
    is_applied: bool = Field(False, description="True if user has already clicked Apply")
    applied_at: Optional[datetime] = Field(None)


class RecommendationsResponse(BaseModel):
    """
    Full response for GET /api/v1/ai/recommendations.
    Contains at least 2 items when the user has ≥ 7 days of data (AC-AI-001).
    """

    recommendations: List[RecommendationItem]
    # Number of logged days of data the engine found
    data_days_analyzed: int
    # Whether there was enough data for personalized recommendations
    is_personalized: bool
    generated_at: datetime


class ApplyRecommendationRequest(BaseModel):
    """Optional body for POST /ai/recommendations/{key}/apply."""

    notes: Optional[str] = Field(None, max_length=500)


class ApplyRecommendationResponse(BaseModel):
    """Confirmation returned after the user applies a recommendation."""

    model_config = ConfigDict(from_attributes=True)

    log_id: str
    recommendation_key: str
    recommendation_title: str
    category: Optional[str]
    estimated_saving_kg_co2e: Optional[float]
    status: str
    applied_at: datetime
    message: str


class AppliedRecommendationOut(BaseModel):
    """Shape of a persisted recommendation log entry."""

    model_config = ConfigDict(from_attributes=True)

    id: str
    recommendation_key: str
    recommendation_title: str
    category: Optional[str]
    estimated_saving_kg_co2e: Optional[float]
    status: str
    applied_at: datetime
    notes: Optional[str]
