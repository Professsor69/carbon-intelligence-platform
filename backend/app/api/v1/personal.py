from typing import List
from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_current_user
from app.models.user import User
from app.schemas.personal import (
    PersonalActivityCreate,
    PersonalActivityUpdate,
    PersonalActivityResponse,
    TodayCarbonResponse,
    HistoryCarbonResponse,
    BreakdownCarbonResponse,
    EmissionFactorResponse,
)
from app.services.personal_service import (
    create_activity,
    list_activities,
    get_activity_by_id,
    update_activity,
    delete_activity,
    get_today_carbon_summary,
    get_carbon_history_series,
    get_carbon_category_breakdown,
    get_all_emission_factors,
)
from app.schemas.hotspot import PersonalHotspotsResponse
from app.services.hotspot_service import calculate_personal_hotspots

router = APIRouter()


@router.get("/emission-factors", response_model=List[EmissionFactorResponse])
def get_emission_factors(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Retrieve authoritative emission factors for activity estimation in UI."""
    return get_all_emission_factors(db)


@router.post("/activities", response_model=PersonalActivityResponse, status_code=status.HTTP_201_CREATED)
def create_personal_activity(
    req: PersonalActivityCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Log an activity, calculate authoritative emissions on backend, and persist to database."""
    return create_activity(db, current_user.id, req)


@router.get("/activities", response_model=List[PersonalActivityResponse])
def get_personal_activities(
    limit: int = Query(50, ge=1, le=100),
    offset: int = Query(0, ge=0),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """List authenticated user's logged carbon activities."""
    return list_activities(db, current_user.id, limit=limit, offset=offset)


@router.get("/activities/{id}", response_model=PersonalActivityResponse)
def get_single_personal_activity(
    id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Get single personal activity with user ownership enforcement."""
    return get_activity_by_id(db, current_user.id, id)


@router.patch("/activities/{id}", response_model=PersonalActivityResponse)
def update_personal_activity(
    id: str,
    req: PersonalActivityUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Edit activity and trigger recalculation of carbon emissions on backend."""
    return update_activity(db, current_user.id, id, req)


@router.delete("/activities/{id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_personal_activity_endpoint(
    id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Delete personal activity with ownership confirmation."""
    delete_activity(db, current_user.id, id)
    return None


@router.get("/carbon/today", response_model=TodayCarbonResponse)
def get_today_carbon(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Get today's total carbon footprint and activity count."""
    return get_today_carbon_summary(db, current_user.id)


@router.get("/carbon/history", response_model=HistoryCarbonResponse)
def get_carbon_history(
    days: int = Query(7, description="Number of days: 7, 30, or 365 (12 months)"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Get continuous daily carbon history series for chart visualization."""
    return get_carbon_history_series(db, current_user.id, days=days)


@router.get("/carbon/breakdown", response_model=BreakdownCarbonResponse)
def get_carbon_breakdown(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Get carbon breakdown by category (transportation vs electricity) with percentages."""
    return get_carbon_category_breakdown(db, current_user.id)


@router.get("/carbon/hotspots", response_model=PersonalHotspotsResponse)
def get_personal_hotspots_endpoint(
    days: int = Query(30, description="Analysis window in days (default: 30)"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Get personal carbon hotspots ranked with trend classification (worsening, improving, stable)."""
    return calculate_personal_hotspots(db, current_user.id, days=days)

