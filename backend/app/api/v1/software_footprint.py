from typing import List, Dict, Any
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.api.deps import get_current_user, require_org_member
from app.models.user import User
from app.models.organization import OrganizationMember
from app.schemas.software_footprint import (
    SoftwareResourceCreate,
    SoftwareResourceUpdate,
    SoftwareResourceResponse,
    MeasurementComparisonResponse,
    SoftwareFootprintSummaryResponse,
    HistoricalEmissionsResponse,
)
from app.services.software_footprint_service import SoftwareFootprintService

router = APIRouter()


@router.get(
    "/{org_id}/software-footprint/summary",
    response_model=SoftwareFootprintSummaryResponse,
    summary="Get aggregated software footprint summary",
)
def get_footprint_summary(
    org_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Returns total software carbon emissions, energy kWh, breakdown, and sync status."""
    return SoftwareFootprintService.get_summary(db, org_id)


@router.get(
    "/{org_id}/software-footprint/resources",
    response_model=List[SoftwareResourceResponse],
    summary="List all active software resources",
)
def list_resources(
    org_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Returns list of active software infrastructure resources with their latest carbon measurements."""
    return SoftwareFootprintService.get_resources(db, org_id)


@router.post(
    "/{org_id}/software-footprint/resources",
    response_model=SoftwareResourceResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Create a new software infrastructure resource",
)
def create_resource(
    org_id: str,
    payload: SoftwareResourceCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Registers an infrastructure resource and immediately computes its baseline carbon footprint."""
    return SoftwareFootprintService.create_resource(db, org_id, payload)


@router.put(
    "/{org_id}/software-footprint/resources/{resource_id}",
    response_model=Dict[str, Any],
    summary="Update a software resource measurement and return before-and-after comparison",
)
def update_resource(
    org_id: str,
    resource_id: str,
    payload: SoftwareResourceUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """
    Updates resource utilization parameters (CPU, memory, storage) and recalculates emissions,
    returning both the updated resource and the delta before/after comparison.
    """
    try:
        updated_res, comparison = SoftwareFootprintService.update_resource(
            db, org_id, resource_id, payload
        )
        return {
            "resource": updated_res,
            "comparison": comparison,
        }
    except ValueError as e:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(e))


@router.delete(
    "/{org_id}/software-footprint/resources/{resource_id}",
    status_code=status.HTTP_200_OK,
    summary="Deactivate/delete a software resource",
)
def delete_resource(
    org_id: str,
    resource_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Soft-deletes an infrastructure resource from active footprint accounting."""
    success = SoftwareFootprintService.delete_resource(db, org_id, resource_id)
    if not success:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Software resource not found or already deleted",
        )
    return {"status": "success", "message": "Resource removed from active accounting"}


@router.get(
    "/{org_id}/software-footprint/history",
    response_model=HistoricalEmissionsResponse,
    summary="Get historical software emissions trajectory",
)
def get_footprint_history(
    org_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Returns timeline of software footprint emissions over past periods."""
    return SoftwareFootprintService.get_history(db, org_id)


@router.post(
    "/{org_id}/software-footprint/recalculate-all",
    summary="Trigger on-demand recalculation sync for all active software resources",
)
def recalculate_all_resources(
    org_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Recalculates all active resources for this organization and logs sync audit timestamp."""
    count = SoftwareFootprintService.recalculate_all_resources(db, org_id)
    return {
        "status": "success",
        "resources_recalculated": count,
        "message": f"Successfully recalculated {count} software resources.",
    }

