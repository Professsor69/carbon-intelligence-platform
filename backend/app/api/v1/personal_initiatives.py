"""
Personal Initiatives & Attribution Router (US-10-P: Personal Reduction Attribution)
===================================================================================
Endpoints:
- GET    /api/v1/personal/initiatives
- POST   /api/v1/personal/initiatives
- GET    /api/v1/personal/initiatives/{initiative_id}/attribution
- PATCH  /api/v1/personal/initiatives/{initiative_id}/status
- DELETE /api/v1/personal/initiatives/{initiative_id}
"""

from typing import List
from fastapi import APIRouter, Depends, status, HTTPException
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_current_user
from app.models.user import User
from app.schemas.personal_initiative import (
    CreateInitiativeRequest,
    UpdateInitiativeStatusRequest,
    InitiativeAttributionReport,
    PersonalInitiativeSummary,
)
from app.services.reduction_attribution_service import (
    create_personal_initiative,
    get_user_initiatives,
    get_initiative_attribution_report,
    update_initiative_status,
    delete_personal_initiative,
)

router = APIRouter()


@router.get("", response_model=List[PersonalInitiativeSummary])
def list_initiatives_endpoint(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """List all tracked sustainability lifestyle initiatives for the user."""
    return get_user_initiatives(db, current_user.id)


@router.post("", response_model=PersonalInitiativeSummary, status_code=status.HTTP_201_CREATED)
def create_initiative_endpoint(
    req: CreateInitiativeRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Record a new personal sustainability initiative (AC-10-01)."""
    init = create_personal_initiative(db, current_user.id, req)
    return PersonalInitiativeSummary(
        id=init.id,
        title=init.title,
        description=init.description,
        start_date=init.start_date.isoformat(),
        category=init.category,
        recommendation_key=init.recommendation_key,
        target_reduction_percentage=init.target_reduction_percentage,
        status=init.status,
        estimated_daily_saving_kg=init.estimated_daily_saving_kg,
        percentage_reduction=init.percentage_reduction,
        has_sufficient_data=False,
    )


@router.get("/{initiative_id}/attribution", response_model=InitiativeAttributionReport)
def get_initiative_attribution_endpoint(
    initiative_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    Generate an attribution report within 5 seconds displaying
    before-and-after emission trends and estimated reduction (AC-10-02, AC-10-03).
    """
    return get_initiative_attribution_report(db, current_user.id, initiative_id)


@router.patch("/{initiative_id}/status")
def update_status_endpoint(
    initiative_id: str,
    req: UpdateInitiativeStatusRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Update initiative status (active, completed, evaluating)."""
    init = update_initiative_status(db, current_user.id, initiative_id, req)
    return {"status": init.status, "initiative_id": init.id}


@router.delete("/{initiative_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_initiative_endpoint(
    initiative_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Delete a tracked personal initiative."""
    deleted = delete_personal_initiative(db, current_user.id, initiative_id)
    if not deleted:
        raise HTTPException(status_code=404, detail="Initiative not found")
    return None
