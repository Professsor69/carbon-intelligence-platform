from typing import Optional, List
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.api.deps import get_current_user, require_org_member, require_roles
from app.models.user import User
from app.models.organization import OrganizationMember, EnterpriseRole
from app.schemas.strategy import (
    TargetCreateRequest,
    TargetResponse,
    TargetListResponse,
    TargetProgressResponse,
    ScenarioCreateRequest,
    ScenarioResponse,
    ScenarioListResponse,
    InterventionCreateRequest,
    InterventionResponse,
    ScenarioVersionCreateRequest,
    ScenarioVersionResponse,
    ScenarioCompareRequest,
    ScenarioCompareResponse,
    InterventionTemplateItem,
)
from app.services.target_service import TargetService
from app.services.simulation_engine import SimulationEngine

router = APIRouter()


# ── Target Management Endpoints ───────────────────────────────────────────────

@router.post(
    "/{org_id}/strategy/targets",
    response_model=TargetResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Create enterprise emissions reduction target",
)
def create_reduction_target(
    org_id: str,
    req: TargetCreateRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(
        require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.SUSTAINABILITY_MANAGER])
    ),
):
    """
    Creates an absolute or intensity emissions reduction target with linear or custom milestone pathways.
    Baseline emissions are deterministically resolved from verified Phase 3 ledger entries.
    """
    try:
        target = TargetService.create_target(
            db=db,
            organization_id=org_id,
            user_id=current_user.id,
            req=req,
        )
        return TargetService.get_target_by_id(db=db, organization_id=org_id, target_id=target.id)
    except ValueError as ve:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(ve))
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e))


@router.get(
    "/{org_id}/strategy/targets",
    response_model=TargetListResponse,
    summary="List reduction targets for organization",
)
def list_reduction_targets(
    org_id: str,
    unit_id: Optional[str] = Query(None, description="Optional organizational unit filter"),
    status_filter: Optional[str] = Query(None, alias="status", description="Optional status filter"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    try:
        return TargetService.get_targets(
            db=db,
            organization_id=org_id,
            unit_id=unit_id,
            status=status_filter,
        )
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e))


@router.get(
    "/{org_id}/strategy/targets/{target_id}",
    response_model=TargetResponse,
    summary="Get reduction target details and milestones",
)
def get_reduction_target(
    org_id: str,
    target_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    try:
        return TargetService.get_target_by_id(
            db=db,
            organization_id=org_id,
            target_id=target_id,
        )
    except ValueError as ve:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(ve))
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e))


@router.get(
    "/{org_id}/strategy/targets/{target_id}/progress",
    response_model=TargetProgressResponse,
    summary="Track target progress against verified ledger",
)
def get_target_progress(
    org_id: str,
    target_id: str,
    eval_year: Optional[int] = Query(None, description="Evaluation year (defaults to latest period)"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """
    Compares actual verified Phase 3 emissions against the target milestone.
    Simulated savings are never treated as measured progress.
    """
    try:
        return TargetService.get_target_progress(
            db=db,
            organization_id=org_id,
            target_id=target_id,
            eval_year=eval_year,
        )
    except ValueError as ve:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(ve))
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e))


@router.delete(
    "/{org_id}/strategy/targets/{target_id}",
    status_code=status.HTTP_204_NO_CONTENT,
    summary="Delete reduction target",
)
def delete_reduction_target(
    org_id: str,
    target_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(
        require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.SUSTAINABILITY_MANAGER])
    ),
):
    try:
        TargetService.delete_target(db=db, organization_id=org_id, target_id=target_id)
        return None
    except ValueError as ve:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(ve))
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e))


# ── Scenario & Simulation Endpoints ───────────────────────────────────────────

@router.get(
    "/{org_id}/strategy/interventions/library",
    response_model=List[InterventionTemplateItem],
    summary="Get vetted intervention templates library",
)
def get_intervention_library(
    org_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """
    Returns the vetted catalog of decarbonization intervention templates across Scopes 1, 2, and 3.
    """
    return SimulationEngine.get_intervention_templates()


@router.post(
    "/{org_id}/strategy/scenarios",
    response_model=ScenarioResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Create decarbonization scenario",
)
def create_scenario(
    org_id: str,
    req: ScenarioCreateRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(
        require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.SUSTAINABILITY_MANAGER])
    ),
):
    try:
        scenario = SimulationEngine.create_scenario(
            db=db,
            organization_id=org_id,
            user_id=current_user.id,
            req=req,
        )
        return SimulationEngine.get_scenario_by_id(
            db=db,
            organization_id=org_id,
            scenario_id=scenario.id,
            include_simulation=True,
        )
    except ValueError as ve:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(ve))
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e))


@router.get(
    "/{org_id}/strategy/scenarios",
    response_model=ScenarioListResponse,
    summary="List decarbonization scenarios",
)
def list_scenarios(
    org_id: str,
    unit_id: Optional[str] = Query(None, description="Optional unit filter"),
    status_filter: Optional[str] = Query(None, alias="status", description="Optional status filter"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    try:
        return SimulationEngine.get_scenarios(
            db=db,
            organization_id=org_id,
            unit_id=unit_id,
            status=status_filter,
        )
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e))


@router.get(
    "/{org_id}/strategy/scenarios/{scenario_id}",
    response_model=ScenarioResponse,
    summary="Get scenario details, pathway simulation and financial assessment",
)
def get_scenario(
    org_id: str,
    scenario_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    try:
        return SimulationEngine.get_scenario_by_id(
            db=db,
            organization_id=org_id,
            scenario_id=scenario_id,
            include_simulation=True,
        )
    except ValueError as ve:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(ve))
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e))


@router.post(
    "/{org_id}/strategy/scenarios/{scenario_id}/interventions",
    response_model=InterventionResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Add intervention to scenario",
)
def add_scenario_intervention(
    org_id: str,
    scenario_id: str,
    req: InterventionCreateRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(
        require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.SUSTAINABILITY_MANAGER])
    ),
):
    try:
        itv = SimulationEngine.add_intervention(
            db=db,
            organization_id=org_id,
            scenario_id=scenario_id,
            req=req,
        )
        return InterventionResponse(
            id=itv.id,
            scenario_id=itv.scenario_id,
            organization_id=itv.organization_id,
            unit_id=itv.unit_id,
            unit_name="Corporate HQ / Unassigned",
            name=itv.name,
            intervention_type=itv.intervention_type,
            scope=itv.scope,
            category=itv.category,
            start_year=itv.start_year,
            completion_year=itv.completion_year,
            baseline_emissions_tco2e=itv.baseline_emissions_tco2e,
            reduction_percentage=itv.reduction_percentage,
            annual_reduction_tco2e=itv.annual_reduction_tco2e,
            cumulative_reduction_tco2e=itv.cumulative_reduction_tco2e,
            capex=itv.capex,
            annual_opex_savings=itv.annual_opex_savings,
            annual_opex_cost=itv.annual_opex_cost,
            carbon_price_per_tco2e=itv.carbon_price_per_tco2e,
            discount_rate=itv.discount_rate,
            payback_period_years=itv.payback_period_years,
            npv=itv.npv,
            cost_per_tco2e_avoided=itv.cost_per_tco2e_avoided,
            is_eligible=itv.is_eligible,
            eligibility_reason=itv.eligibility_reason,
            assumptions_json=itv.assumptions_json,
            created_at=itv.created_at,
        )
    except ValueError as ve:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(ve))
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e))


@router.delete(
    "/{org_id}/strategy/scenarios/{scenario_id}/interventions/{intervention_id}",
    status_code=status.HTTP_204_NO_CONTENT,
    summary="Remove intervention from scenario",
)
def remove_scenario_intervention(
    org_id: str,
    scenario_id: str,
    intervention_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(
        require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.SUSTAINABILITY_MANAGER])
    ),
):
    try:
        SimulationEngine.delete_intervention(
            db=db,
            organization_id=org_id,
            scenario_id=scenario_id,
            intervention_id=intervention_id,
        )
        return None
    except ValueError as ve:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(ve))
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e))


@router.post(
    "/{org_id}/strategy/scenarios/{scenario_id}/versions",
    response_model=ScenarioVersionResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Freeze and save scenario version snapshot",
)
def create_scenario_version(
    org_id: str,
    scenario_id: str,
    req: ScenarioVersionCreateRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(
        require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.SUSTAINABILITY_MANAGER])
    ),
):
    try:
        ver = SimulationEngine.create_scenario_version(
            db=db,
            organization_id=org_id,
            scenario_id=scenario_id,
            user_id=current_user.id,
            name=req.name,
            description=req.description,
        )
        return ScenarioVersionResponse(
            id=ver.id,
            scenario_id=ver.scenario_id,
            version_number=ver.version_number,
            name=ver.name,
            description=ver.description,
            snapshot_data=ver.snapshot_data,
            created_at=ver.created_at,
        )
    except ValueError as ve:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(ve))
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e))


@router.post(
    "/{org_id}/strategy/scenarios/compare",
    response_model=ScenarioCompareResponse,
    summary="Compare multiple decarbonization scenarios side-by-side",
)
def compare_scenarios(
    org_id: str,
    req: ScenarioCompareRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    try:
        return SimulationEngine.compare_scenarios(
            db=db,
            organization_id=org_id,
            scenario_ids=req.scenario_ids,
        )
    except ValueError as ve:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(ve))
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e))


@router.delete(
    "/{org_id}/strategy/scenarios/{scenario_id}",
    status_code=status.HTTP_204_NO_CONTENT,
    summary="Delete scenario",
)
def delete_scenario(
    org_id: str,
    scenario_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(
        require_roles([EnterpriseRole.ORG_ADMIN, EnterpriseRole.SUSTAINABILITY_MANAGER])
    ),
):
    try:
        SimulationEngine.delete_scenario(db=db, organization_id=org_id, scenario_id=scenario_id)
        return None
    except ValueError as ve:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(ve))
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e))

