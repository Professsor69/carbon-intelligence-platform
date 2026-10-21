from typing import List, Optional
from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_current_user
from app.models.user import User
from app.schemas.financial import (
    FinancialCorrelationResponse,
    CarbonPriceMetricResponse,
    ScenarioSimulationRequest,
    ScenarioSimulationResponse,
)
from app.services.financial_service import (
    calculate_financial_correlation,
    get_or_refresh_carbon_prices,
    simulate_what_if_scenario_cost,
)

router = APIRouter()


@router.get("/correlation", response_model=FinancialCorrelationResponse)
def get_carbon_financial_correlation(
    region: Optional[str] = Query("GLOBAL", description="Target region: US, EU, UK, IN, CA, GLOBAL"),
    months: int = Query(12, ge=1, le=12, description="Number of months of historical/projected correlation (max 12)"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    US-02 AC-01 & AC-02:
    Correlates monthly corporate carbon emissions with operational financial costs
    using authoritative, daily-refreshed regional carbon pricing and taxation metrics.
    Renders in under 3 seconds for up to 12 months.
    """
    # Derive org_id from user's primary enterprise organization if available
    org_id = None
    if current_user.organization_memberships:
        org_id = current_user.organization_memberships[0].organization_id

    return calculate_financial_correlation(
        db,
        org_id=org_id,
        user_id=current_user.id,
        region=region or "GLOBAL",
        months=months,
    )


@router.get("/carbon-prices", response_model=List[CarbonPriceMetricResponse])
def get_regional_carbon_prices(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    US-02 Functional Requirement 1:
    Retrieve regional carbon pricing and carbon taxation metrics,
    verifying 24-hour freshness across EU ETS, UK ETS, US EPA/SCC, India CCTS, etc.
    """
    prices = get_or_refresh_carbon_prices(db, force_refresh=False)
    return [
        CarbonPriceMetricResponse(
            region=p.region,
            pricing_scheme=p.pricing_scheme,
            price_per_tco2e=p.price_per_tco2e,
            currency=p.currency,
            price_usd=p.price_usd,
            change_24h_percent=p.change_24h_percent,
            volatility_index=p.volatility_index,
            last_refreshed_at=p.last_refreshed_at,
            data_source=p.data_source,
            is_stale=p.is_stale(max_age_hours=24),
        )
        for p in prices
    ]


@router.post("/carbon-prices/refresh", response_model=List[CarbonPriceMetricResponse])
def trigger_24h_price_refresh(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    US-02 Functional Requirement:
    Explicitly forces a fresh retrieval of all global and regional carbon market indices.
    """
    prices = get_or_refresh_carbon_prices(db, force_refresh=True)
    return [
        CarbonPriceMetricResponse(
            region=p.region,
            pricing_scheme=p.pricing_scheme,
            price_per_tco2e=p.price_per_tco2e,
            currency=p.currency,
            price_usd=p.price_usd,
            change_24h_percent=p.change_24h_percent,
            volatility_index=p.volatility_index,
            last_refreshed_at=p.last_refreshed_at,
            data_source=p.data_source,
            is_stale=False,
        )
        for p in prices
    ]


@router.post("/simulate-cost", response_model=ScenarioSimulationResponse)
def simulate_scenario_cost_savings(
    req: ScenarioSimulationRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    US-02 Functional Requirement & US-06 Reusable Contract:
    Calculates cost and savings estimates based on emission reduction targets
    and carbon taxation metrics for What-If scenario simulations.
    """
    return simulate_what_if_scenario_cost(db, req, user_id=current_user.id)
