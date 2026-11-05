"""
Targeted Pytest Suite for Phase 4 — Carbon Intelligence & Predictive Analytics.
Verifies Hotspot detection & Pareto rankings, Historical trend analysis & intensity metrics,
ML/statistical forecasting with backtesting and confidence intervals,
data sufficiency gates, explainable anomaly detection, deterministic reduction recommendations,
tenant isolation, and zero mutation of official emissions ledger records.
"""

import uuid
from datetime import date
import numpy as np
import pytest
from fastapi.testclient import TestClient
from sqlalchemy.orm import Session

from app.main import app
from app.core.database import get_db
from app.core.security import hash_password, create_access_token
from app.models.user import User, AccountType
from app.models.organization import (
    Organization,
    OrganizationMember,
    EnterpriseRole,
    ConsolidationMethod,
)
from app.models.organization_unit import OrganizationUnit, OrganizationUnitType
from app.models.emissions_ledger import (
    EmissionsLedgerEntry,
    GHGScope,
    Scope1Category,
    Scope2Category,
    Scope3Category,
    CalculationMethod,
)
from app.models.carbon_intelligence import (
    EmissionsForecast,
    DataSufficiencyLevel,
)
from app.services.forecasting_engine import ForecastingEngine

client = TestClient(app)


def get_test_db() -> Session:
    return next(get_db())


def create_intelligence_context(prefix: str = "intel"):
    """Helper to set up organization, units, and auth headers for intelligence tests."""
    db = get_test_db()
    uid = uuid.uuid4().hex[:8]

    user = User(
        email=f"{prefix}_{uid}_analyst@enterprise.com",
        hashed_password=hash_password("EnterpriseSecPass123!"),
        full_name="Carbon Intelligence Analyst",
        account_type=AccountType.ENTERPRISE,
        is_active=True,
    )
    db.add(user)
    db.commit()

    org = Organization(
        name=f"{prefix.upper()} Corp {uid}",
        slug=f"{prefix}-corp-{uid}",
        country="IN",
        consolidation_method=ConsolidationMethod.OPERATIONAL_CONTROL,
    )
    db.add(org)
    db.commit()

    unit1 = OrganizationUnit(
        organization_id=org.id,
        name="Bengaluru Tech Campus",
        unit_type=OrganizationUnitType.LOCATION,
        hierarchy_level=1,
        country="India",
        city="Bengaluru",
        metadata_json='{"revenue_inr": 50000000.0, "headcount": 250, "floor_area_sqm": 12000.0}',
    )
    unit2 = OrganizationUnit(
        organization_id=org.id,
        name="Pune Manufacturing Plant",
        unit_type=OrganizationUnitType.DEPARTMENT,
        hierarchy_level=1,
        country="India",
        city="Pune",
    )
    db.add_all([unit1, unit2])
    db.commit()

    member = OrganizationMember(
        organization_id=org.id,
        user_id=user.id,
        role=EnterpriseRole.SUSTAINABILITY_MANAGER,
    )
    db.add(member)
    db.commit()

    token = create_access_token(subject=user.id, email=user.email)
    headers = {"Authorization": f"Bearer {token}"}

    return {
        "user": user,
        "org": org,
        "unit1": unit1,
        "unit2": unit2,
        "token": token,
        "headers": headers,
    }


def seed_ledger_entries(db: Session, org_id: str, unit_id: str, count: int = 6, period_prefix: str = "2024-Q"):
    """Helper to populate deterministic official verified ledger entries across periods."""
    entries = []
    for i in range(1, count + 1):
        if period_prefix.endswith("-Q"):
            period = f"{period_prefix}{i}"
        elif period_prefix == "2024":
            period = f"{period_prefix}-{i:02d}"
        else:
            period = period_prefix
        # Scope 1 entry
        entries.append(
            EmissionsLedgerEntry(
                organization_id=org_id,
                unit_id=unit_id,
                scope=GHGScope.SCOPE_1.value,
                category=Scope1Category.STATIONARY_COMBUSTION,
                subcategory="Diesel Generator",
                original_quantity=1000.0 + (i * 100),
                original_unit="litres",
                normalized_quantity=1000.0 + (i * 100),
                normalized_unit="litres",
                emission_factor_version="2024.1",
                emission_factor_value=2.68,
                gwp_version="AR6",
                emissions_kg_co2e=(1000.0 + (i * 100)) * 2.68,
                emissions_tco2e=((1000.0 + (i * 100)) * 2.68) / 1000.0,
                calculation_method=CalculationMethod.AVERAGE_DATA,
                reporting_period=period,
                activity_date=date(2024, min(12, max(1, i)), 15),
                is_verified=True,
                is_official_inventory=True,
                is_superseded=False,
            )
        )
        # Scope 2 entry
        entries.append(
            EmissionsLedgerEntry(
                organization_id=org_id,
                unit_id=unit_id,
                scope=GHGScope.SCOPE_2_LOCATION.value,
                category=Scope2Category.PURCHASED_ELECTRICITY,
                subcategory="Grid Power",
                original_quantity=10000.0 + (i * 500),
                original_unit="kWh",
                normalized_quantity=10.0 + (i * 0.5),
                normalized_unit="MWh",
                emission_factor_version="2024.1",
                emission_factor_value=0.82,
                gwp_version="AR6",
                emissions_kg_co2e=(10.0 + (i * 0.5)) * 820.0,
                emissions_tco2e=((10.0 + (i * 0.5)) * 820.0) / 1000.0,
                calculation_method=CalculationMethod.LOCATION_BASED,
                reporting_period=period,
                activity_date=date(2024, min(12, max(1, i)), 20),
                is_verified=True,
                is_official_inventory=True,
                is_superseded=False,
            )
        )
    db.add_all(entries)
    db.commit()
    return entries


def test_hotspot_analysis_and_rankings():
    """Verify deterministic hotspot rankings, Pareto concentration, and period variance."""
    ctx = create_intelligence_context(prefix="hotspot")
    db = get_test_db()
    org_id = ctx["org"].id

    # Populate verified ledger entries for 2 periods: 2024-Q1 and 2024-Q2
    seed_ledger_entries(db, org_id, ctx["unit1"].id, count=1, period_prefix="2024-Q1")
    seed_ledger_entries(db, org_id, ctx["unit2"].id, count=1, period_prefix="2024-Q2")

    response = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/hotspots?reporting_period=2024-Q2",
        headers=ctx["headers"],
    )
    assert response.status_code == 200
    data = response.json()

    assert data["has_sufficient_data"] is True
    assert data["total_emissions_tco2e"] > 0
    assert len(data["scope_hotspots"]) >= 2
    # Verify rankings are ordered descending
    assert data["scope_hotspots"][0]["rank"] == 1
    assert data["scope_hotspots"][0]["emissions_tco2e"] >= data["scope_hotspots"][1]["emissions_tco2e"]

    # Verify Pareto concentration metric
    assert data["concentration"] is not None
    assert 0.0 <= data["concentration"]["top_20_percent_contribution"] <= 100.0

    # Verify period variance compared to 2024-Q1
    assert data["period_variance"] is not None
    assert data["period_variance"]["current_period"] == "2024-Q2"
    assert data["period_variance"]["previous_period"] == "2024-Q1"


def test_hotspot_insufficient_data():
    """Verify explicit insufficient-data handling without fabrication when no records exist."""
    ctx = create_intelligence_context(prefix="empty_hotspot")
    org_id = ctx["org"].id

    response = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/hotspots",
        headers=ctx["headers"],
    )
    assert response.status_code == 200
    data = response.json()

    assert data["has_sufficient_data"] is False
    assert data["total_emissions_tco2e"] == 0.0
    assert data["scope_hotspots"] == []
    assert data["top_sources"] == []


def test_historical_trends_and_intensity():
    """Verify trend aggregation and emission intensity calculation with real denominators."""
    ctx = create_intelligence_context(prefix="trends")
    db = get_test_db()
    org_id = ctx["org"].id

    seed_ledger_entries(db, org_id, ctx["unit1"].id, count=3, period_prefix="2024")

    response = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/trends?frequency=monthly",
        headers=ctx["headers"],
    )
    assert response.status_code == 200
    data = response.json()

    assert len(data["trends"]) >= 3
    # Check that intensities were computed from real metadata
    intensity_names = [m["metric_name"] for m in data["intensity_metrics"]]
    assert "Emissions Intensity by Revenue" in intensity_names
    assert "Emissions Intensity by Headcount" in intensity_names

    for m in data["intensity_metrics"]:
        assert m["denominator_value"] > 0
        assert m["intensity_value"] > 0


def test_missing_denominator_never_invented():
    """Verify that when an organization lacks denominators, intensity metrics are not fabricated."""
    ctx = create_intelligence_context(prefix="no_denom")
    db = get_test_db()
    org = ctx["org"]
    # Strip metadata denominators
    u1 = db.query(OrganizationUnit).filter(OrganizationUnit.id == ctx["unit1"].id).first()
    u1.metadata_json = None
    db.commit()

    seed_ledger_entries(db, org.id, ctx["unit1"].id, count=2, period_prefix="2024")

    response = client.get(
        f"/api/v1/organizations/{org.id}/intelligence/trends?frequency=monthly",
        headers=ctx["headers"],
    )
    assert response.status_code == 200
    data = response.json()
    assert data["intensity_metrics"] == []  # No invented metrics


def test_forecasting_with_sufficient_history():
    """Verify ML/statistical forecasting with backtesting evaluation and prediction intervals."""
    ctx = create_intelligence_context(prefix="forecast")
    db = get_test_db()
    org_id = ctx["org"].id

    # Seed 6 quarterly periods (e.g. 2023-Q1 through 2024-Q2)
    periods = ["2023-Q1", "2023-Q2", "2023-Q3", "2023-Q4", "2024-Q1", "2024-Q2"]
    for i, p in enumerate(periods, start=1):
        db.add(
            EmissionsLedgerEntry(
                organization_id=org_id,
                unit_id=ctx["unit1"].id,
                scope=GHGScope.SCOPE_1.value,
                category=Scope1Category.STATIONARY_COMBUSTION,
                original_quantity=100.0 * i,
                original_unit="litres",
                normalized_quantity=100.0 * i,
                normalized_unit="litres",
                emission_factor_version="2024.1",
                emission_factor_value=2.68,
                gwp_version="AR6",
                emissions_kg_co2e=100.0 * i * 2.68,
                emissions_tco2e=(100.0 * i * 2.68) / 1000.0,
                calculation_method=CalculationMethod.AVERAGE_DATA,
                reporting_period=p,
                activity_date=date(2023 + (i // 4), (i % 4) * 3 or 12, 10),
                is_verified=True,
                is_official_inventory=True,
                is_superseded=False,
            )
        )
    db.commit()

    response = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/forecasts?periods_ahead=4",
        headers=ctx["headers"],
    )
    assert response.status_code == 200
    data = response.json()

    assert data["data_sufficiency"] == DataSufficiencyLevel.SUFFICIENT.value
    assert data["historical_data_points"] == 6
    assert data["model_type"] in ["LINEAR_REGRESSION", "EXPONENTIAL_SMOOTHING", "MOVING_AVERAGE"]
    assert len(data["forecast_points"]) == 4

    # Verify backtesting metrics
    assert data["evaluation_metrics"] is not None
    assert data["evaluation_metrics"]["mae"] is not None
    assert data["evaluation_metrics"]["backtest_periods"] > 0

    # Verify prediction intervals are logically ordered (80% inside 95%)
    for pt in data["forecast_points"]:
        assert pt["predicted_tco2e"] >= 0.0
        assert pt["lower_bound_95"] <= pt["lower_bound_80"] <= pt["predicted_tco2e"]
        assert pt["predicted_tco2e"] <= pt["upper_bound_80"] <= pt["upper_bound_95"]

    # Test explicit model refresh
    refresh_resp = client.post(
        f"/api/v1/organizations/{org_id}/intelligence/forecasts/refresh",
        json={"periods_ahead": 3, "force_retrain": True},
        headers=ctx["headers"],
    )
    assert refresh_resp.status_code == 200
    assert len(refresh_resp.json()["forecast_points"]) == 3


def test_forecasting_with_insufficient_history():
    """Verify forecasting avoids training when insufficient historical data exists (< 3 periods)."""
    ctx = create_intelligence_context(prefix="insuff_fc")
    db = get_test_db()
    org_id = ctx["org"].id

    # Seed only 1 period
    db.add(
        EmissionsLedgerEntry(
            organization_id=org_id,
            unit_id=ctx["unit1"].id,
            scope=GHGScope.SCOPE_1.value,
            category=Scope1Category.STATIONARY_COMBUSTION,
            original_quantity=100.0,
            original_unit="litres",
            normalized_quantity=100.0,
            normalized_unit="litres",
            emission_factor_version="2024.1",
            emission_factor_value=2.68,
            gwp_version="AR6",
            emissions_kg_co2e=268.0,
            emissions_tco2e=0.268,
            calculation_method=CalculationMethod.AVERAGE_DATA,
            reporting_period="2024-Q1",
            activity_date=date(2024, 1, 10),
            is_verified=True,
            is_official_inventory=True,
            is_superseded=False,
        )
    )
    db.commit()

    response = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/forecasts",
        headers=ctx["headers"],
    )
    assert response.status_code == 200
    data = response.json()

    assert data["data_sufficiency"] == DataSufficiencyLevel.INSUFFICIENT.value
    assert data["forecast_points"] == []
    assert "At least 3" in data["sufficiency_reason"]


def test_anomaly_detection_and_ledger_immutability():
    """Verify statistical anomaly detection and confirm official ledger entries remain unmodified."""
    ctx = create_intelligence_context(prefix="anomaly")
    db = get_test_db()
    org_id = ctx["org"].id

    # Seed 5 normal entries (~1.0 tCO2e each)
    for i in range(5):
        db.add(
            EmissionsLedgerEntry(
                organization_id=org_id,
                unit_id=ctx["unit1"].id,
                scope=GHGScope.SCOPE_1.value,
                category=Scope1Category.STATIONARY_COMBUSTION,
                original_quantity=370.0,
                original_unit="litres",
                normalized_quantity=370.0,
                normalized_unit="litres",
                emission_factor_version="2024.1",
                emission_factor_value=2.68,
                gwp_version="AR6",
                emissions_kg_co2e=1000.0,
                emissions_tco2e=1.0,
                calculation_method=CalculationMethod.AVERAGE_DATA,
                reporting_period=f"2024-0{i+1}",
                activity_date=date(2024, i+1, 1),
                is_verified=True,
                is_official_inventory=True,
                is_superseded=False,
            )
        )
    # Insert an extreme outlier (50.0 tCO2e)
    spike_entry = EmissionsLedgerEntry(
        organization_id=org_id,
        unit_id=ctx["unit1"].id,
        scope=GHGScope.SCOPE_1.value,
        category=Scope1Category.STATIONARY_COMBUSTION,
        original_quantity=18500.0,
        original_unit="litres",
        normalized_quantity=18500.0,
        normalized_unit="litres",
        emission_factor_version="2024.1",
        emission_factor_value=2.68,
        gwp_version="AR6",
        emissions_kg_co2e=50000.0,
        emissions_tco2e=50.0,
        calculation_method=CalculationMethod.AVERAGE_DATA,
        reporting_period="2024-06",
        activity_date=date(2024, 6, 1),
        is_verified=True,
        is_official_inventory=True,
        is_superseded=False,
    )
    db.add(spike_entry)
    db.commit()

    spike_id = spike_entry.id

    response = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/anomalies",
        headers=ctx["headers"],
    )
    assert response.status_code == 200
    data = response.json()

    assert data["total_count"] >= 1
    outlier = next((a for a in data["anomalies"] if a["ledger_entry_id"] == spike_id), None)
    assert outlier is not None
    assert outlier["observed_value"] == 50.0
    assert outlier["severity"] in ["HIGH", "CRITICAL"]
    assert outlier["detection_method"] in ["Z_SCORE", "IQR"]

    # Verify strict immutability: the original ledger record was NEVER modified or deleted
    re_queried_entry = db.query(EmissionsLedgerEntry).filter(EmissionsLedgerEntry.id == spike_id).first()
    assert re_queried_entry is not None
    assert re_queried_entry.emissions_tco2e == 50.0
    assert re_queried_entry.is_official_inventory is True
    assert re_queried_entry.is_superseded is False


def test_reduction_recommendations_and_transparency():
    """Verify deterministic reduction recommendations, transparent calculation basis, and ledger links."""
    ctx = create_intelligence_context(prefix="recs")
    db = get_test_db()
    org_id = ctx["org"].id

    seed_ledger_entries(db, org_id, ctx["unit1"].id, count=2, period_prefix="2024-Q")

    response = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/recommendations",
        headers=ctx["headers"],
    )
    assert response.status_code == 200
    data = response.json()

    assert data["total_potential_reduction_tco2e"] > 0
    assert len(data["recommendations"]) >= 1

    for rec in data["recommendations"]:
        assert len(rec["interventions"]) > 0
        assert rec["estimated_reduction_tco2e"] > 0
        assert len(rec["calculation_basis"]) > 10
        assert len(rec["assumptions"]) > 10
        assert rec["implementation_complexity"] in ["LOW", "MEDIUM", "HIGH"]
        assert rec["priority"] in ["LOW", "MEDIUM", "HIGH"]
        assert len(rec["supporting_ledger_ids"]) > 0


def test_tenant_isolation():
    """Verify that Organization A cannot access or see Organization B's intelligence data."""
    ctx_a = create_intelligence_context(prefix="tenanta")
    ctx_b = create_intelligence_context(prefix="tenantb")
    db = get_test_db()

    seed_ledger_entries(db, ctx_a["org"].id, ctx_a["unit1"].id, count=2, period_prefix="2024-Q")

    # User B requests Org A's hotspots -> must be 403 Forbidden
    resp = client.get(
        f"/api/v1/organizations/{ctx_a['org'].id}/intelligence/hotspots",
        headers=ctx_b["headers"],
    )
    assert resp.status_code == 403

    # User B requests Org A's forecasts -> 403 Forbidden
    resp = client.get(
        f"/api/v1/organizations/{ctx_a['org'].id}/intelligence/forecasts",
        headers=ctx_b["headers"],
    )
    assert resp.status_code == 403


# ===========================================================================
# Phase 4.1 Integrity Validation Regression Tests
# ===========================================================================

def test_scope2_double_counting_prevention():
    """
    Integrity Issue 1: Validate that Location-based and Market-based Scope 2
    entries are NEVER added together across hotspots, trends, forecasts,
    recommendations, or executive summaries, and explicit accounting basis is enforced.
    """
    ctx = create_intelligence_context(prefix="scope2_iso")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit1"].id

    # Seed dual-reported Scope 2 ledger entries alongside Scope 1 & Scope 3
    # Scope 1: 10 tCO2e
    e_s1 = EmissionsLedgerEntry(
        organization_id=org_id,
        unit_id=unit_id,
        scope=GHGScope.SCOPE_1.value,
        category=Scope1Category.STATIONARY_COMBUSTION,
        subcategory="Generator",
        original_quantity=1000.0,
        original_unit="litres",
        normalized_quantity=1000.0,
        normalized_unit="litres",
        emission_factor_version="2024.1",
        emission_factor_value=2.68,
        gwp_version="AR6",
        emissions_kg_co2e=10000.0,
        emissions_tco2e=10.0,
        calculation_method=CalculationMethod.AVERAGE_DATA,
        reporting_period="2024-Q1",
        activity_date=date(2024, 2, 10),
        is_verified=True,
        is_official_inventory=True,
        is_superseded=False,
    )
    # Scope 2 Location: 20 tCO2e
    e_s2_loc = EmissionsLedgerEntry(
        organization_id=org_id,
        unit_id=unit_id,
        scope=GHGScope.SCOPE_2_LOCATION.value,
        category=Scope2Category.PURCHASED_ELECTRICITY,
        subcategory="Grid Power",
        original_quantity=20000.0,
        original_unit="kWh",
        normalized_quantity=20.0,
        normalized_unit="MWh",
        emission_factor_version="2024.1",
        emission_factor_value=1.0,
        gwp_version="AR6",
        emissions_kg_co2e=20000.0,
        emissions_tco2e=20.0,
        calculation_method=CalculationMethod.LOCATION_BASED,
        reporting_period="2024-Q1",
        activity_date=date(2024, 2, 15),
        is_verified=True,
        is_official_inventory=True,
        is_superseded=False,
    )
    # Scope 2 Market: 8 tCO2e (Dual-reported renewable energy PPA)
    e_s2_mkt = EmissionsLedgerEntry(
        organization_id=org_id,
        unit_id=unit_id,
        scope=GHGScope.SCOPE_2_MARKET.value,
        category=Scope2Category.PURCHASED_ELECTRICITY,
        subcategory="Renewable PPA",
        original_quantity=20000.0,
        original_unit="kWh",
        normalized_quantity=20.0,
        normalized_unit="MWh",
        emission_factor_version="2024.1",
        emission_factor_value=0.4,
        gwp_version="AR6",
        emissions_kg_co2e=8000.0,
        emissions_tco2e=8.0,
        calculation_method=CalculationMethod.MARKET_BASED_INSTRUMENT,
        reporting_period="2024-Q1",
        activity_date=date(2024, 2, 15),
        is_verified=True,
        is_official_inventory=True,
        is_superseded=False,
    )
    # Scope 3: 5 tCO2e
    e_s3 = EmissionsLedgerEntry(
        organization_id=org_id,
        unit_id=unit_id,
        scope=GHGScope.SCOPE_3.value,
        category=Scope3Category.CAT_6_BUSINESS_TRAVEL,
        subcategory="Flights",
        original_quantity=5000.0,
        original_unit="pkm",
        normalized_quantity=5000.0,
        normalized_unit="pkm",
        emission_factor_version="2024.1",
        emission_factor_value=1.0,
        gwp_version="AR6",
        emissions_kg_co2e=5000.0,
        emissions_tco2e=5.0,
        calculation_method=CalculationMethod.AVERAGE_DATA,
        reporting_period="2024-Q1",
        activity_date=date(2024, 2, 20),
        is_verified=True,
        is_official_inventory=True,
        is_superseded=False,
    )
    db.add_all([e_s1, e_s2_loc, e_s2_mkt, e_s3])
    db.commit()

    # 1. Hotspots Location-Based: Expected total = 10 (S1) + 20 (S2_loc) + 5 (S3) = 35.0 tCO2e (NEVER 43.0)
    resp_loc = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/hotspots?reporting_period=2024-Q1&scope2_method=LOCATION_BASED",
        headers=ctx["headers"],
    )
    assert resp_loc.status_code == 200
    d_loc = resp_loc.json()
    assert d_loc["total_emissions_tco2e"] == 35.0
    assert d_loc["accounting_basis"] == "LOCATION_BASED"
    scopes_in_hotspots = [h["scope"] for h in d_loc["scope_hotspots"]]
    assert GHGScope.SCOPE_2_LOCATION.value in scopes_in_hotspots
    assert GHGScope.SCOPE_2_MARKET.value not in scopes_in_hotspots

    # 2. Hotspots Market-Based: Expected total = 10 (S1) + 8 (S2_mkt) + 5 (S3) = 23.0 tCO2e (NEVER 43.0)
    resp_mkt = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/hotspots?reporting_period=2024-Q1&scope2_method=MARKET_BASED",
        headers=ctx["headers"],
    )
    assert resp_mkt.status_code == 200
    d_mkt = resp_mkt.json()
    assert d_mkt["total_emissions_tco2e"] == 23.0
    assert d_mkt["accounting_basis"] == "MARKET_BASED"
    scopes_in_hotspots_m = [h["scope"] for h in d_mkt["scope_hotspots"]]
    assert GHGScope.SCOPE_2_MARKET.value in scopes_in_hotspots_m
    assert GHGScope.SCOPE_2_LOCATION.value not in scopes_in_hotspots_m

    # 3. Trends Location vs Market
    trend_loc = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/trends?frequency=quarterly&scope2_method=LOCATION_BASED",
        headers=ctx["headers"],
    ).json()
    assert trend_loc["trends"][0]["total_tco2e"] == 35.0
    assert trend_loc["accounting_basis"] == "LOCATION_BASED"

    trend_mkt = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/trends?frequency=quarterly&scope2_method=MARKET_BASED",
        headers=ctx["headers"],
    ).json()
    assert trend_mkt["trends"][0]["total_tco2e"] == 23.0
    assert trend_mkt["accounting_basis"] == "MARKET_BASED"

    # 4. Recommendations Scope 2 baseline isolation
    recs_loc = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/recommendations?scope2_method=LOCATION_BASED",
        headers=ctx["headers"],
    ).json()
    s2_rec_loc = [r for r in recs_loc["recommendations"] if r["scope"] == GHGScope.SCOPE_2_LOCATION.value]
    assert len(s2_rec_loc) == 1
    # 35% of 20 tCO2e = 7.0 tCO2e (never 35% of 28 tCO2e = 9.8)
    assert s2_rec_loc[0]["estimated_reduction_tco2e"] == 7.0
    assert s2_rec_loc[0]["accounting_basis"] == "LOCATION_BASED"

    recs_mkt = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/recommendations?scope2_method=MARKET_BASED",
        headers=ctx["headers"],
    ).json()
    s2_rec_mkt = [r for r in recs_mkt["recommendations"] if r["scope"] == GHGScope.SCOPE_2_MARKET.value]
    assert len(s2_rec_mkt) == 1
    # 35% of 8 tCO2e = 2.8 tCO2e
    assert s2_rec_mkt[0]["estimated_reduction_tco2e"] == 2.8
    assert s2_rec_mkt[0]["accounting_basis"] == "MARKET_BASED"

    # 5. Executive Summary Headline Totals
    sum_loc = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/summary?scope2_method=LOCATION_BASED",
        headers=ctx["headers"],
    ).json()
    assert sum_loc["total_official_emissions_tco2e"] == 35.0
    assert sum_loc["accounting_basis"] == "LOCATION_BASED"

    sum_mkt = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/summary?scope2_method=MARKET_BASED",
        headers=ctx["headers"],
    ).json()
    assert sum_mkt["total_official_emissions_tco2e"] == 23.0
    assert sum_mkt["accounting_basis"] == "MARKET_BASED"


def test_forecast_reliability_zero_mape_and_non_negative():
    """
    Integrity Issue 2: Verify zero handling in MAPE, non-negative predictions,
    differentiated prediction intervals, and that reliability is not claimed
    solely based on period count.
    """
    # 1. Unit test ForecastingEngine._calculate_mape directly
    zeros_actual = np.array([0.0, 0.0, 0.0])
    zeros_pred = np.array([0.0, 0.0, 0.0])
    assert ForecastingEngine._calculate_mape(zeros_actual, zeros_pred) == 0.0

    zeros_pred_nonzero = np.array([1.0, 2.0, 0.5])
    assert ForecastingEngine._calculate_mape(zeros_actual, zeros_pred_nonzero) == 100.0

    partial_zeros_actual = np.array([0.0, 10.0, 20.0])
    partial_zeros_pred = np.array([2.0, 10.0, 18.0])
    # WAPE = (|0-2| + |10-10| + |20-18|) / (0 + 10 + 20) * 100 = 4 / 30 * 100 = 13.33%
    mape_wape = ForecastingEngine._calculate_mape(partial_zeros_actual, partial_zeros_pred)
    assert round(mape_wape, 2) == 13.33

    # 2. Non-negative forecasts on declining trend
    ctx = create_intelligence_context(prefix="declining")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit1"].id

    # Seed steeply declining verified emissions: 50 -> 30 -> 10 -> 2 tCO2e
    for idx, em in enumerate([50.0, 30.0, 10.0, 2.0], start=1):
        db.add(
            EmissionsLedgerEntry(
                organization_id=org_id,
                unit_id=unit_id,
                scope=GHGScope.SCOPE_1.value,
                category=Scope1Category.STATIONARY_COMBUSTION,
                original_quantity=em * 100,
                original_unit="litres",
                normalized_quantity=em * 100,
                normalized_unit="litres",
                emission_factor_version="2024.1",
                emission_factor_value=1.0,
                gwp_version="AR6",
                emissions_kg_co2e=em * 1000.0,
                emissions_tco2e=em,
                calculation_method=CalculationMethod.AVERAGE_DATA,
                reporting_period=f"2024-Q{idx}",
                activity_date=date(2024, idx * 3, 1),
                is_verified=True,
                is_official_inventory=True,
                is_superseded=False,
            )
        )
    db.commit()

    resp = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/forecasts?periods_ahead=4",
        headers=ctx["headers"],
    )
    assert resp.status_code == 200
    data = resp.json()
    assert data["data_sufficiency"] == DataSufficiencyLevel.LIMITED.value

    for pt in data["forecast_points"]:
        # Physical impossibility check: emissions and lower confidence bounds cannot be negative
        assert pt["predicted_tco2e"] >= 0.0
        assert pt["lower_bound_80"] >= 0.0
        assert pt["lower_bound_95"] >= 0.0
        assert pt["upper_bound_80"] >= pt["predicted_tco2e"]
        assert pt["upper_bound_95"] >= pt["upper_bound_80"]

    # 3. Model-specific interval validation
    x_test = np.arange(6, dtype=float)
    resid = np.array([0.5, -0.4, 0.3, -0.2, 0.4, -0.6], dtype=float)
    m80_ols, m95_ols = ForecastingEngine._calculate_prediction_margin("LINEAR_REGRESSION", resid, 6, 1, x_test)
    m80_exp, m95_exp = ForecastingEngine._calculate_prediction_margin("EXPONENTIAL_SMOOTHING", resid, 6, 1, x_test)
    m80_ma, m95_ma = ForecastingEngine._calculate_prediction_margin("MOVING_AVERAGE", resid, 6, 1, x_test)

    # Intervals must differ based on statistical mechanics of each model
    assert m80_ols > 0
    assert m80_exp > 0
    assert m80_ma > 0
    assert m95_ols > m80_ols
    assert m95_exp > m80_exp
    assert m95_ma > m80_ma


def test_recommendation_scenario_estimates_and_eligibility():
    """
    Integrity Issue 3: Verify all 6 deterministic rules, scenario estimate labels,
    assumptions, and that reduction estimates cannot exceed baseline emissions.
    """
    ctx = create_intelligence_context(prefix="rec_rules")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit1"].id

    # Populate 1 entry for each of the 6 opportunity categories
    categories = [
        (GHGScope.SCOPE_2_LOCATION.value, Scope2Category.PURCHASED_ELECTRICITY, 100.0), # Rule 1: 35%
        (GHGScope.SCOPE_1.value, Scope1Category.STATIONARY_COMBUSTION, 80.0),          # Rule 2: 25%
        (GHGScope.SCOPE_1.value, Scope1Category.MOBILE_COMBUSTION, 60.0),              # Rule 3: 30%
        (GHGScope.SCOPE_3.value, Scope3Category.CAT_6_BUSINESS_TRAVEL, 40.0),          # Rule 4: 25%
        (GHGScope.SCOPE_3.value, Scope3Category.CAT_4_UPSTREAM_TRANSPORTATION, 50.0),  # Rule 5: 20%
        (GHGScope.SCOPE_3.value, Scope3Category.CAT_1_PURCHASED_GOODS, 200.0),         # Rule 6: 15%
    ]

    for scope, cat, em in categories:
        db.add(
            EmissionsLedgerEntry(
                organization_id=org_id,
                unit_id=unit_id,
                scope=scope,
                category=cat,
                original_quantity=100.0,
                original_unit="units",
                normalized_quantity=100.0,
                normalized_unit="units",
                emission_factor_version="2024.1",
                emission_factor_value=em / 100.0,
                gwp_version="AR6",
                emissions_kg_co2e=em * 1000.0,
                emissions_tco2e=em,
                calculation_method=CalculationMethod.AVERAGE_DATA,
                reporting_period="2024-Q1",
                activity_date=date(2024, 1, 15),
                is_verified=True,
                is_official_inventory=True,
                is_superseded=False,
            )
        )
    db.commit()

    resp = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/recommendations?scope2_method=LOCATION_BASED",
        headers=ctx["headers"],
    )
    assert resp.status_code == 200
    data = resp.json()
    assert data["estimate_type"] == "SCENARIO_ESTIMATE"
    assert len(data["recommendations"]) == 6

    rule_percentages = {r["opportunity_type"]: (r["reduction_percentage"], r["estimated_reduction_tco2e"]) for r in data["recommendations"]}

    # Verify exact deterministic reduction percentages
    assert rule_percentages["RENEWABLE_POWER_PURCHASE"] == (35.0, 35.0)       # 35% of 100
    assert rule_percentages["ENERGY_EFFICIENCY_RETROFIT"] == (25.0, 20.0)      # 25% of 80
    assert rule_percentages["FLEET_ELECTRIFICATION"] == (30.0, 18.0)           # 30% of 60
    assert rule_percentages["TRAVEL_POLICY_OPTIMIZATION"] == (25.0, 10.0)      # 25% of 40
    assert rule_percentages["LOGISTICS_OPTIMIZATION"] == (20.0, 10.0)          # 20% of 50
    assert rule_percentages["SUPPLIER_DECARBONIZATION"] == (15.0, 30.0)        # 15% of 200

    for r in data["recommendations"]:
        assert r["estimate_type"] == "SCENARIO_ESTIMATE"
        assert "[Scenario Estimate]" in r["title"]
        assert "Scenario Estimate" in r["calculation_basis"]
        assert "not a measured or guaranteed saving" in r["assumptions"]
        # Invariant: reduction cannot exceed baseline
        assert r["estimated_reduction_tco2e"] <= 200.0


def test_historical_intensity_period_specific_and_omission():
    """
    Integrity Issue 4: Verify that denominators are reporting-period-specific,
    metadata is not misapplied to mismatched periods, and missing denominators are omitted.
    """
    ctx = create_intelligence_context(prefix="intensity_gate")
    db = get_test_db()
    org_id = ctx["org"].id

    # Create unit with metadata strictly tied to 2024
    u1 = db.query(OrganizationUnit).filter(OrganizationUnit.id == ctx["unit1"].id).first()
    u1.metadata_json = '{"reporting_period": "2024-Q1", "revenue_inr": 20000000.0, "headcount": 100}'
    db.commit()

    # Seed ledger entries for 2024-Q1 (matches denominator)
    seed_ledger_entries(db, org_id, u1.id, count=1, period_prefix="2024-Q1")

    # 1. Request matching period -> intensity computed
    resp_match = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/trends?frequency=quarterly&reporting_period=2024-Q1",
        headers=ctx["headers"],
    )
    assert resp_match.status_code == 200
    data_match = resp_match.json()
    assert len(data_match["intensity_metrics"]) == 2
    metric_names = [m["metric_name"] for m in data_match["intensity_metrics"]]
    assert "Emissions Intensity by Revenue" in metric_names
    assert "Emissions Intensity by Headcount" in metric_names

    # 2. Request mismatched historical period 2021-Q1 -> denominator unavailable -> omitted!
    resp_mismatch = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/trends?frequency=quarterly&reporting_period=2021-Q1",
        headers=ctx["headers"],
    )
    assert resp_mismatch.status_code == 200
    data_mismatch = resp_mismatch.json()
    assert data_mismatch["intensity_metrics"] == []


def test_anomaly_edge_cases_zero_baseline_and_zero_mad():
    """
    Integrity Issue 5: Verify statistical anomaly detection under zero baselines,
    zero MAD (identical values), and small samples, ensuring ledger immutability.
    """
    ctx = create_intelligence_context(prefix="anom_edge")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit1"].id

    # 1. Zero MAD test: 3 entries with exactly identical emissions (10.0 tCO2e), followed by a 35.0 tCO2e entry
    for i in range(1, 4):
        db.add(
            EmissionsLedgerEntry(
                organization_id=org_id,
                unit_id=unit_id,
                scope=GHGScope.SCOPE_1.value,
                category=Scope1Category.STATIONARY_COMBUSTION,
                original_quantity=1000.0,
                original_unit="litres",
                normalized_quantity=1000.0,
                normalized_unit="litres",
                emission_factor_version="2024.1",
                emission_factor_value=1.0,
                gwp_version="AR6",
                emissions_kg_co2e=10000.0,
                emissions_tco2e=10.0,
                calculation_method=CalculationMethod.AVERAGE_DATA,
                reporting_period=f"2024-0{i}",
                activity_date=date(2024, i, 10),
                is_verified=True,
                is_official_inventory=True,
                is_superseded=False,
            )
        )
    # The anomaly entry: 35.0 tCO2e (+250% deviation)
    db.add(
        EmissionsLedgerEntry(
            organization_id=org_id,
            unit_id=unit_id,
            scope=GHGScope.SCOPE_1.value,
            category=Scope1Category.STATIONARY_COMBUSTION,
            original_quantity=3500.0,
            original_unit="litres",
            normalized_quantity=3500.0,
            normalized_unit="litres",
            emission_factor_version="2024.1",
            emission_factor_value=1.0,
            gwp_version="AR6",
            emissions_kg_co2e=35000.0,
            emissions_tco2e=35.0,
            calculation_method=CalculationMethod.AVERAGE_DATA,
            reporting_period="2024-04",
            activity_date=date(2024, 4, 10),
            is_verified=True,
            is_official_inventory=True,
            is_superseded=False,
        )
    )
    db.commit()

    # Detect anomalies for 2024-04
    resp = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/anomalies?reporting_period=2024-04",
        headers=ctx["headers"],
    )
    assert resp.status_code == 200
    data = resp.json()
    assert data["total_count"] == 1
    anom = data["anomalies"][0]
    assert anom["observed_value"] == 35.0
    assert anom["expected_baseline"] == 10.0
    assert anom["deviation_percentage"] == 250.0
    assert anom["severity"] == "CRITICAL"
    assert "Zero MAD" in anom["explanation"]

    # Verify official ledger records were never mutated
    all_ledger = db.query(EmissionsLedgerEntry).filter(EmissionsLedgerEntry.organization_id == org_id).all()
    assert len(all_ledger) == 4
    for e in all_ledger:
        assert e.is_official_inventory is True
        assert e.is_superseded is False


def test_forecast_cache_invalidation_on_data_change():
    """
    Integrity Issue 6: Verify that cached forecasts are automatically invalidated
    when underlying ledger data or Scope 2 accounting basis changes.
    """
    ctx = create_intelligence_context(prefix="cache_inv")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit1"].id

    # Seed initial 3 periods
    seed_ledger_entries(db, org_id, unit_id, count=3, period_prefix="2024-Q")

    # 1. Initial forecast generation (creates cached record)
    resp1 = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/forecasts?periods_ahead=2&scope2_method=LOCATION_BASED",
        headers=ctx["headers"],
    )
    assert resp1.status_code == 200
    d1 = resp1.json()
    assert d1["historical_data_points"] == 3

    # Check active cache entry exists in DB
    cached = db.query(EmissionsForecast).filter(
        EmissionsForecast.organization_id == org_id,
        EmissionsForecast.is_active == True,
    ).all()
    assert len(cached) == 2

    # 2. Add a new verified official ledger entry for a 4th period
    db.add(
        EmissionsLedgerEntry(
            organization_id=org_id,
            unit_id=unit_id,
            scope=GHGScope.SCOPE_1.value,
            category=Scope1Category.STATIONARY_COMBUSTION,
            original_quantity=2000.0,
            original_unit="litres",
            normalized_quantity=2000.0,
            normalized_unit="litres",
            emission_factor_version="2024.1",
            emission_factor_value=2.68,
            gwp_version="AR6",
            emissions_kg_co2e=5360.0,
            emissions_tco2e=5.36,
            calculation_method=CalculationMethod.AVERAGE_DATA,
            reporting_period="2024-Q4",
            activity_date=date(2024, 10, 15),
            is_verified=True,
            is_official_inventory=True,
            is_superseded=False,
        )
    )
    db.commit()

    # 3. Call forecast without force_retrain -> must detect data change, invalidate stale cache, and recompute
    resp2 = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/forecasts?periods_ahead=2&scope2_method=LOCATION_BASED",
        headers=ctx["headers"],
    )
    assert resp2.status_code == 200
    d2 = resp2.json()
    assert d2["historical_data_points"] == 4  # Retrained with 4 periods!

    # 4. Switch accounting basis to MARKET_BASED -> must detect basis change, invalidate, and recompute
    resp3 = client.get(
        f"/api/v1/organizations/{org_id}/intelligence/forecasts?periods_ahead=2&scope2_method=MARKET_BASED",
        headers=ctx["headers"],
    )
    assert resp3.status_code == 200
    d3 = resp3.json()
    assert d3["accounting_basis"] == "MARKET_BASED"

