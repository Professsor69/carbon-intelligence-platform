from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from sqlalchemy import select, and_, desc

from app.core.database import get_db
from app.api.deps import get_current_user, require_org_member, require_roles
from app.models.user import User
from app.models.organization import OrganizationMember, EnterpriseRole
from app.models.emissions_ledger import EmissionsLedgerEntry, CalculationRun, GHGScope
from app.schemas.accounting import (
    CalculationRequest,
    RecalculationRequest,
    EmissionsLedgerResponse,
    EmissionsSummaryResponse,
    Scope2ComparisonResponse,
    CalculationRunResponse,
)
from app.services.accounting_engine import CarbonAccountingEngine

router = APIRouter()


@router.post(
    "/{org_id}/accounting/calculate",
    response_model=CalculationRunResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Execute GHG Protocol calculation for organization activities"
)
def calculate_emissions(
    org_id: str,
    payload: CalculationRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
    _: OrganizationMember = Depends(
        require_roles(
            EnterpriseRole.ORG_ADMIN,
            EnterpriseRole.SUSTAINABILITY_MANAGER,
            EnterpriseRole.FACILITY_MANAGER,
        )
    ),
):
    """Calculates canonical Scope 1, Scope 2 (Dual Method), and Scope 3 emissions ledger records."""
    try:
        calc_run, _ = CarbonAccountingEngine.process_organization_activities(
            db=db,
            organization_id=org_id,
            reporting_period=payload.reporting_period,
            gwp_version=payload.gwp_version,
            include_unverified=payload.include_unverified,
            user_id=current_user.id,
            execution_notes=payload.execution_notes,
        )
        return calc_run
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))


@router.post(
    "/{org_id}/accounting/recalculate",
    response_model=CalculationRunResponse,
    status_code=status.HTTP_200_OK,
    summary="Recalculate period emissions preserving historical calculation audit trail"
)
def recalculate_emissions(
    org_id: str,
    payload: RecalculationRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
    _: OrganizationMember = Depends(
        require_roles(
            EnterpriseRole.ORG_ADMIN,
            EnterpriseRole.SUSTAINABILITY_MANAGER,
        )
    ),
):
    """Supersedes previous ledger records without deleting historical provenance."""
    try:
        calc_run, _ = CarbonAccountingEngine.recalculate_period_emissions(
            db=db,
            organization_id=org_id,
            reporting_period=payload.reporting_period,
            recalculation_reason=payload.recalculation_reason,
            gwp_version=payload.gwp_version,
            user_id=current_user.id,
        )
        return calc_run
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))


@router.get(
    "/{org_id}/accounting/ledger",
    response_model=List[EmissionsLedgerResponse],
    summary="Retrieve canonical emissions ledger entries"
)
def get_emissions_ledger(
    org_id: str,
    scope: Optional[str] = Query(None, description="SCOPE_1, SCOPE_2_LOCATION, SCOPE_2_MARKET, SCOPE_3"),
    category: Optional[str] = Query(None),
    unit_id: Optional[str] = Query(None),
    period: Optional[str] = Query(None),
    official_only: Optional[bool] = Query(None),
    active_only: bool = Query(True),
    limit: int = Query(200, ge=1, le=1000),
    offset: int = Query(0, ge=0),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Queries canonical, immutable emissions ledger records with audit provenance."""
    query = select(EmissionsLedgerEntry).where(EmissionsLedgerEntry.organization_id == org_id)

    if scope:
        query = query.where(EmissionsLedgerEntry.scope == scope)
    if category:
        query = query.where(EmissionsLedgerEntry.category == category)
    if unit_id:
        query = query.where(EmissionsLedgerEntry.unit_id == unit_id)
    if period and str(period).strip().upper() not in ["ALL", ""]:
        query = query.where(EmissionsLedgerEntry.reporting_period == str(period).strip())
    if official_only is not None:
        query = query.where(EmissionsLedgerEntry.is_official_inventory.is_(official_only))
    if active_only:
        query = query.where(EmissionsLedgerEntry.is_superseded.is_(False))

    query = query.order_by(desc(EmissionsLedgerEntry.activity_date), desc(EmissionsLedgerEntry.created_at)).offset(offset).limit(limit)
    return list(db.execute(query).scalars().all())


@router.get(
    "/{org_id}/accounting/ledger/{entry_id}",
    response_model=EmissionsLedgerResponse,
    summary="Get emissions ledger entry details and provenance"
)
def get_ledger_entry_detail(
    org_id: str,
    entry_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    entry = db.execute(
        select(EmissionsLedgerEntry).where(
            and_(
                EmissionsLedgerEntry.id == entry_id,
                EmissionsLedgerEntry.organization_id == org_id,
            )
        )
    ).scalars().first()

    if not entry:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Ledger entry not found.")
    return entry


@router.get(
    "/{org_id}/accounting/summary",
    response_model=EmissionsSummaryResponse,
    summary="Get aggregated emissions footprint with organizational boundary consolidation"
)
def get_emissions_summary(
    org_id: str,
    period: Optional[str] = Query(None),
    unit_id: Optional[str] = Query(None),
    consolidation: Optional[str] = Query(None, description="OPERATIONAL_CONTROL, FINANCIAL_CONTROL, EQUITY_SHARE"),
    official_only: bool = Query(True),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Computes headline emissions across Scope 1, Scope 2 (Location vs Market), and Scope 3."""
    try:
        return CarbonAccountingEngine.get_organization_emissions_summary(
            db=db,
            organization_id=org_id,
            reporting_period=period,
            unit_id=unit_id,
            consolidation_method=consolidation,
            official_only=official_only,
        )
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))


@router.get(
    "/{org_id}/accounting/scope2-comparison",
    response_model=Scope2ComparisonResponse,
    summary="Compare Scope 2 Location-Based vs Market-Based emissions"
)
def get_scope2_comparison(
    org_id: str,
    period: Optional[str] = Query(None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """Evaluates Scope 2 dual-reporting methods side-by-side with contractual instrument details."""
    summary = CarbonAccountingEngine.get_organization_emissions_summary(
        db=db,
        organization_id=org_id,
        reporting_period=period,
        official_only=True,
    )

    loc = summary["scope2_location_tco2e"]
    mkt = summary["scope2_market_tco2e"]
    variance = loc - mkt
    variance_pct = (variance / loc * 100.0) if loc > 0 else 0.0

    # Query active contractual instruments
    mkt_query = select(EmissionsLedgerEntry.market_based_instrument).where(
        and_(
            EmissionsLedgerEntry.organization_id == org_id,
            EmissionsLedgerEntry.scope == GHGScope.SCOPE_2_MARKET,
            EmissionsLedgerEntry.is_superseded.is_(False),
            EmissionsLedgerEntry.market_based_instrument.isnot(None),
        )
    )
    if period and str(period).strip().upper() not in ["ALL", ""]:
        mkt_query = mkt_query.where(EmissionsLedgerEntry.reporting_period == str(period).strip())

    instruments = list(set([i for i in db.execute(mkt_query).scalars().all() if i]))

    return Scope2ComparisonResponse(
        reporting_period=period or "ALL",
        location_based_tco2e=loc,
        market_based_tco2e=mkt,
        variance_tco2e=round(variance, 4),
        variance_percentage=round(variance_pct, 2),
        renewable_ppa_percentage=round(variance_pct, 2) if variance_pct > 0 else 0.0,
        active_market_instruments=instruments,
        instruments_used=instruments,
        market_instruments_count=len(instruments),
        methodology_notes="GHG Protocol Scope 2 Guidance Dual-Reporting (Location-Based vs Market-Based)",
    )


@router.get(
    "/{org_id}/accounting/runs",
    response_model=List[CalculationRunResponse],
    summary="Get audit log of calculation runs"
)
def get_calculation_runs(
    org_id: str,
    limit: int = Query(50, ge=1, le=200),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    query = select(CalculationRun).where(CalculationRun.organization_id == org_id).order_by(desc(CalculationRun.created_at)).limit(limit)
    return list(db.execute(query).scalars().all())
