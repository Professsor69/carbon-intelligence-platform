from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.api.deps import get_current_user
from app.models.user import User
from app.models.organization import EnterpriseRole
from app.schemas.factor import (
    EmissionFactorCreate,
    EmissionFactorVersionCreate,
    EmissionFactorResponse,
)
from app.services.factor_service import FactorRegistryService

router = APIRouter()


@router.get(
    "",
    response_model=List[EmissionFactorResponse],
    summary="List and filter emission factors"
)
@router.get(
    "/",
    response_model=List[EmissionFactorResponse],
    include_in_schema=False
)
def list_emission_factors(
    geography: Optional[str] = Query(None, description="Country/Region code e.g. IN, GB, US, IN-NEWNE"),
    category: Optional[str] = Query(None, description="Category: ELECTRICITY, STATIONARY_FUEL, etc."),
    source_org: Optional[str] = Query(None, alias="source_org", description="Organization e.g. CEA, DEFRA, EPA"),
    year: Optional[int] = Query(None, description="Publication year"),
    search: Optional[str] = Query(None, description="Search factor name, activity, or citation"),
    status: Optional[str] = Query(None, description="DRAFT, APPROVED, ARCHIVED"),
    org_id: Optional[str] = Query(None, description="Optional tenant context for custom factors"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Retrieves authoritative emission factors matching filters and search terms."""
    return FactorRegistryService.list_factors(
        db=db,
        organization_id=org_id,
        geography=geography,
        category=category,
        source_org=source_org,
        year=year,
        search_query=search,
        status=status,
    )


@router.get(
    "/{factor_id}",
    response_model=EmissionFactorResponse,
    summary="Get single emission factor"
)
def get_emission_factor(
    factor_id: str,
    org_id: Optional[str] = Query(None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    factor = FactorRegistryService.get_factor(db, factor_id, organization_id=org_id)
    if not factor:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Emission factor not found.")
    return factor


@router.post(
    "",
    response_model=EmissionFactorResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Create custom emission factor"
)
@router.post(
    "/",
    response_model=EmissionFactorResponse,
    status_code=status.HTTP_201_CREATED,
    include_in_schema=False
)
def create_emission_factor(
    payload: EmissionFactorCreate,
    org_id: Optional[str] = Query(None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Creates a new emission factor. Can be global (if platform admin) or tenant-custom (if org_id provided)."""
    # If org_id provided, verify user is admin or manager in that org
    if org_id:
        membership = next((m for m in current_user.organization_memberships if m.organization_id == org_id), None)
        if not membership or membership.role not in [EnterpriseRole.ORG_ADMIN, EnterpriseRole.SUSTAINABILITY_MANAGER]:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Only organization administrators and sustainability managers can create emission factors."
            )

    factor = FactorRegistryService.create_custom_factor(
        db=db,
        organization_id=org_id or "",
        user_id=current_user.id,
        data=payload.model_dump(),
    )
    return factor


@router.post(
    "/{factor_id}/version",
    response_model=EmissionFactorResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Create new version of an emission factor"
)
def version_emission_factor(
    factor_id: str,
    payload: EmissionFactorVersionCreate,
    org_id: Optional[str] = Query(None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Creates an updated version of an existing factor with full lineage retention."""
    if org_id:
        membership = next((m for m in current_user.organization_memberships if m.organization_id == org_id), None)
        if not membership or membership.role not in [EnterpriseRole.ORG_ADMIN, EnterpriseRole.SUSTAINABILITY_MANAGER]:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Only organization administrators and sustainability managers can version emission factors."
            )

    try:
        new_factor = FactorRegistryService.create_new_version(
            db=db,
            factor_id=factor_id,
            new_version_string=payload.version,
            new_factor_value=payload.factor,
            effective_from=payload.effective_from,
            effective_to=payload.effective_to,
            user_id=current_user.id,
            organization_id=org_id,
        )
    except ValueError as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

    return new_factor
