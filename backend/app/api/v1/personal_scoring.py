"""
Personal Sustainability Scoring Router (US-09-P: Personal Sustainability Scoring)
================================================================================
Endpoints:
- GET /api/v1/personal/sustainability-score
"""

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_current_user
from app.models.user import User
from app.schemas.sustainability_score import PersonalSustainabilityScoreResponse
from app.services.sustainability_score_service import calculate_personal_sustainability_score

router = APIRouter()


@router.get("", response_model=PersonalSustainabilityScoreResponse)
def get_sustainability_score_endpoint(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    Get the authenticated user's personal sustainability score (0-100),
    letter grade (A-F), pillar breakdown, and 6-month historical trend.
    """
    return calculate_personal_sustainability_score(db, current_user.id)
