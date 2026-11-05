from typing import Optional
from datetime import datetime, timezone
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.api.deps import get_current_user, require_org_member, require_roles
from app.models.user import User
from app.models.organization import OrganizationMember, EnterpriseRole
from app.schemas.intelligence import (
    HotspotsResponse,
    TrendsResponse,
    ForecastResponse,
    ForecastRefreshRequest,
    AnomaliesResponse,
    RecommendationsResponse,
    IntelligenceSummaryResponse,
)
from app.services.hotspot_engine import HotspotEngine
from app.services.trend_engine import TrendEngine
from app.services.forecasting_engine import ForecastingEngine
from app.services.anomaly_engine import AnomalyEngine
from app.services.recommendation_engine import RecommendationEngine

router = APIRouter()


@router.get(
    "/{org_id}/intelligence/hotspots",
    response_model=HotspotsResponse,
    summary="Emissions hotspot detection and ranking",
)
def get_emissions_hotspots(
    org_id: str,
    reporting_period: Optional[str] = Query(None, description="Optional reporting period e.g. 2024-Q2"),
    unit_id: Optional[str] = Query(None, description="Optional organizational unit filter"),
    scope2_method: str = Query("LOCATION_BASED", description="Scope 2 accounting method: LOCATION_BASED or MARKET_BASED"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """
    Deterministically computes emissions hotspots across Scopes, categories, organizational units,
    and individual activity sources based on verified official ledger records.
    Requires explicit Scope 2 accounting basis to prevent double-counting.
    """
    try:
        return HotspotEngine.analyze_hotspots(
            db=db,
            organization_id=org_id,
            reporting_period=reporting_period,
            unit_id=unit_id,
            scope2_method=scope2_method,
        )
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))


@router.get(
    "/{org_id}/intelligence/trends",
    response_model=TrendsResponse,
    summary="Historical emissions trend and intensity analysis",
)
def get_historical_trends(
    org_id: str,
    frequency: str = Query("monthly", description="Aggregation frequency: monthly, quarterly, annual"),
    scope: Optional[str] = Query(None, description="Filter by GHG scope"),
    unit_id: Optional[str] = Query(None, description="Optional organizational unit filter"),
    scope2_method: str = Query("LOCATION_BASED", description="Scope 2 accounting method: LOCATION_BASED or MARKET_BASED"),
    reporting_period: Optional[str] = Query(None, description="Optional reporting period for period-specific denominators"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """
    Aggregates historical verified emissions chronologically and computes emissions intensity
    against actual organization denominators (revenue, headcount, area, production).
    """
    try:
        return TrendEngine.analyze_trends(
            db=db,
            organization_id=org_id,
            frequency=frequency,
            scope=scope,
            unit_id=unit_id,
            scope2_method=scope2_method,
            reporting_period=reporting_period,
        )
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))


@router.get(
    "/{org_id}/intelligence/forecasts",
    response_model=ForecastResponse,
    summary="Time-series emissions forecasting",
)
def get_emissions_forecasts(
    org_id: str,
    unit_id: Optional[str] = Query(None, description="Optional organizational unit filter"),
    scope: Optional[str] = Query(None, description="Optional scope filter"),
    periods_ahead: int = Query(4, ge=1, le=12, description="Number of future periods to predict"),
    scope2_method: str = Query("LOCATION_BASED", description="Scope 2 accounting method: LOCATION_BASED or MARKET_BASED"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """
    Retrieves statistical / ML emissions forecast with confidence intervals, model metadata,
    and historical backtesting evaluation metrics. Returns cached forecast if valid and fresh.
    """
    try:
        return ForecastingEngine.generate_or_get_forecast(
            db=db,
            organization_id=org_id,
            unit_id=unit_id,
            scope=scope,
            periods_ahead=periods_ahead,
            force_retrain=False,
            scope2_method=scope2_method,
        )
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))


@router.post(
    "/{org_id}/intelligence/forecasts/refresh",
    response_model=ForecastResponse,
    summary="Explicitly retrain/refresh emissions forecast model",
)
def refresh_emissions_forecasts(
    org_id: str,
    payload: ForecastRefreshRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
    _: OrganizationMember = Depends(
        require_roles(
            EnterpriseRole.ORG_ADMIN,
            EnterpriseRole.SUSTAINABILITY_MANAGER,
            EnterpriseRole.AUDITOR,
        )
    ),
):
    """
    Explicitly forces retraining and backtesting evaluation across candidate forecasting models.
    """
    try:
        return ForecastingEngine.generate_or_get_forecast(
            db=db,
            organization_id=org_id,
            unit_id=payload.unit_id,
            scope=payload.scope,
            periods_ahead=payload.periods_ahead,
            force_retrain=True,
            scope2_method=payload.scope2_method or "LOCATION_BASED",
        )
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))


@router.get(
    "/{org_id}/intelligence/anomalies",
    response_model=AnomaliesResponse,
    summary="Statistical emissions anomaly detection",
)
def get_emissions_anomalies(
    org_id: str,
    reporting_period: Optional[str] = Query(None, description="Optional reporting period filter"),
    unit_id: Optional[str] = Query(None, description="Optional organizational unit filter"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """
    Detects unusual deviations in activity consumption, emissions intensity, or unit emissions
    using robust statistical Z-score and Interquartile Range (IQR) methods.
    """
    try:
        return AnomalyEngine.detect_and_sync_anomalies(
            db=db,
            organization_id=org_id,
            reporting_period=reporting_period,
            unit_id=unit_id,
        )
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))


@router.get(
    "/{org_id}/intelligence/recommendations",
    response_model=RecommendationsResponse,
    summary="Carbon reduction recommendations",
)
def get_reduction_recommendations(
    org_id: str,
    unit_id: Optional[str] = Query(None, description="Optional organizational unit filter"),
    scope2_method: str = Query("LOCATION_BASED", description="Scope 2 accounting method: LOCATION_BASED or MARKET_BASED"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """
    Generates explainable, rule-based reduction recommendations with transparent calculations,
    implementation complexity, scenario estimates, and supporting ledger traceability.
    """
    try:
        return RecommendationEngine.generate_and_sync_recommendations(
            db=db,
            organization_id=org_id,
            unit_id=unit_id,
            scope2_method=scope2_method,
        )
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))


@router.get(
    "/{org_id}/intelligence/summary",
    response_model=IntelligenceSummaryResponse,
    summary="Comprehensive Carbon Intelligence executive summary",
)
def get_intelligence_summary(
    org_id: str,
    scope2_method: str = Query("LOCATION_BASED", description="Scope 2 accounting method: LOCATION_BASED or MARKET_BASED"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    membership: OrganizationMember = Depends(require_org_member),
):
    """
    Returns unified summary metrics across hotspots, forecasts, anomalies, and reduction potential
    under an explicit Scope 2 accounting basis.
    """
    try:
        now = datetime.now(timezone.utc)
        norm_method = (scope2_method or "LOCATION_BASED").strip().upper()
        effective_scope2 = "MARKET_BASED" if norm_method in ["MARKET", "MARKET_BASED", "SCOPE_2_MARKET"] else "LOCATION_BASED"

        hotspots = HotspotEngine.analyze_hotspots(db, org_id, scope2_method=effective_scope2)
        forecast = ForecastingEngine.generate_or_get_forecast(db, org_id, periods_ahead=1, force_retrain=False, scope2_method=effective_scope2)
        anomalies = AnomalyEngine.detect_and_sync_anomalies(db, org_id)
        recs = RecommendationEngine.generate_and_sync_recommendations(db, org_id, scope2_method=effective_scope2)

        top_hotspot_cat = hotspots.scope_hotspots[0].category if hotspots.scope_hotspots else None
        top_hotspot_scope = hotspots.scope_hotspots[0].scope if hotspots.scope_hotspots else None
        top_hotspot_pct = hotspots.scope_hotspots[0].percentage_contribution if hotspots.scope_hotspots else None

        next_forecast_p = forecast.forecast_points[0].forecast_period if forecast.forecast_points else None
        next_forecast_val = forecast.forecast_points[0].predicted_tco2e if forecast.forecast_points else None

        return IntelligenceSummaryResponse(
            organization_id=org_id,
            accounting_basis=effective_scope2,
            total_official_emissions_tco2e=hotspots.total_emissions_tco2e,
            top_hotspot_category=top_hotspot_cat,
            top_hotspot_scope=top_hotspot_scope,
            top_hotspot_percentage=top_hotspot_pct,
            forecast_next_period=next_forecast_p,
            forecast_next_predicted_tco2e=next_forecast_val,
            forecast_reliability=forecast.model_reliability,
            active_anomalies_count=anomalies.total_count,
            critical_anomalies_count=anomalies.critical_count,
            total_reduction_potential_tco2e=recs.total_potential_reduction_tco2e,
            recommendations_count=len(recs.recommendations),
            generated_at=now,
        )
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))
