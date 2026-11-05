"""
AI Recommendations — FastAPI Router
=====================================
Task-701 / Task-702 / User Story 7

Endpoints
---------
GET  /api/v1/ai/recommendations
    Returns ≥ 2 personalised AI-generated recommendations ranked by impact.
    Satisfies: FR-AI-001, FR-AI-003, AC-AI-001, US-7 AC-1

POST /api/v1/ai/recommendations/{key}/apply
    Logs the user's intent to follow the recommendation.
    Begins impact-tracking via recommendation_logs table.
    Satisfies: FR-AI-007, US-7 AC-2

GET  /api/v1/ai/recommendations/applied
    Lists all recommendations the user has applied (for history / settings).
"""

from typing import List

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_current_user
from app.models.user import User
from app.schemas.ai import (
    ApplyRecommendationRequest,
    ApplyRecommendationResponse,
    AppliedRecommendationOut,
    RecommendationsResponse,
    SubmitRecommendationFeedbackRequest,
    RecommendationFeedbackResponse,
)
from app.services.ai_recommendation_service import (
    apply_recommendation,
    get_applied_recommendations,
    get_recommendations,
    record_recommendation_feedback,
)

router = APIRouter()


@router.get("/recommendations", response_model=RecommendationsResponse)
def fetch_ai_recommendations(
    top_n: int = Query(5, ge=2, le=10, description="Maximum number of recommendations"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    Generate and return AI-driven carbon reduction recommendations
    personalised to the authenticated user's emission history.

    Returns at least 2 recommendations even when data is sparse
    (generic guidance for new users).  Returns up to `top_n` (default 5)
    personalised recommendations when ≥ 7 days of data are present.

    **Acceptance Criteria (US-7)**:
    - Given ≥ 1 week of logged data, presents ≥ 2 AI-generated recommendations.
    """
    return get_recommendations(db, current_user.id, top_n=top_n)


@router.post(
    "/recommendations/{recommendation_key}/apply",
    response_model=ApplyRecommendationResponse,
)
def apply_ai_recommendation(
    recommendation_key: str,
    body: ApplyRecommendationRequest = ApplyRecommendationRequest(),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    Record the user's intent to follow a specific recommendation.

    Creates a `recommendation_log` entry with status='applied', anchoring
    future impact measurement against this user's emission data.

    Idempotent: calling Apply on an already-applied recommendation returns
    the existing log entry without creating a duplicate.

    **Acceptance Criteria (US-7)**:
    - When a user clicks "Apply", the system logs intent and begins tracking.
    """
    return apply_recommendation(
        db,
        current_user.id,
        recommendation_key=recommendation_key,
        notes=body.notes,
        create_initiative=body.create_initiative,
    )


@router.post(
    "/recommendations/{recommendation_key}/feedback",
    response_model=RecommendationFeedbackResponse,
)
def submit_recommendation_feedback(
    recommendation_key: str,
    body: SubmitRecommendationFeedbackRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    Record user relevance rating and feedback on an AI recommendation (AC-07-05 / FR-07-08).
    Tracks feedback to maintain >= 80% relevance quality target.
    """
    return record_recommendation_feedback(
        db,
        current_user.id,
        recommendation_key=recommendation_key,
        is_relevant=body.is_relevant,
        rating_score=body.rating_score,
        feedback_text=body.feedback_text,
    )


@router.get("/recommendations/applied", response_model=List[AppliedRecommendationOut])
def list_applied_recommendations(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    Return all recommendations the user has applied, ordered most-recent first.
    Used by the UI to show which strategies are actively being tracked.
    """
    return get_applied_recommendations(db, current_user.id)

