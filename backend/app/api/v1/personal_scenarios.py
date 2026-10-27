"""
Personal Scenarios Router (US-06-P: Personal What-If Scenario Simulation)
========================================================================
Endpoints:
- POST /api/v1/personal/scenarios/simulate
- GET  /api/v1/personal/scenarios
- POST /api/v1/personal/scenarios
- DELETE /api/v1/personal/scenarios/{scenario_id}
"""

from typing import List
from fastapi import APIRouter, Depends, status, HTTPException
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_current_user
from app.models.user import User
from app.schemas.personal_scenario import (
    SimulatePersonalScenarioRequest,
    SimulatePersonalScenarioResponse,
    SaveScenarioRequest,
    PersonalScenarioResponse,
)
from app.services.personal_scenario_service import (
    simulate_personal_scenario,
    save_personal_scenario,
    get_user_scenarios,
    delete_personal_scenario,
)

router = APIRouter()


@router.post("/simulate", response_model=SimulatePersonalScenarioResponse)
def simulate_scenario_endpoint(
    req: SimulatePersonalScenarioRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    Run dynamic what-if simulation combining >= 10 personal activity variables.
    Computes baseline vs projected emissions and financial savings in < 1 second.
    Does NOT modify actual activity records (AC-06-05).
    """
    return simulate_personal_scenario(db, current_user.id, req)


@router.get("", response_model=List[PersonalScenarioResponse])
def list_scenarios_endpoint(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Get all saved personal scenarios for the authenticated user."""
    return get_user_scenarios(db, current_user.id)


@router.post("", response_model=PersonalScenarioResponse, status_code=status.HTTP_201_CREATED)
def save_scenario_endpoint(
    req: SaveScenarioRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Save a customized what-if scenario configuration."""
    return save_personal_scenario(db, current_user.id, req)


@router.delete("/{scenario_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_scenario_endpoint(
    scenario_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Delete a saved personal scenario."""
    deleted = delete_personal_scenario(db, current_user.id, scenario_id)
    if not deleted:
        raise HTTPException(status_code=404, detail="Scenario not found")
    return None
