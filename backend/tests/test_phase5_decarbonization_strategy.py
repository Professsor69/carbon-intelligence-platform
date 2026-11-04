"""
Phase 5 Targeted Pytest Suite — Enterprise Decarbonization Strategy & What-If Simulation.
Validates:
1. Target creation, validation, and scoping (organization-wide, subsidiary/location, scope-specific, category-specific).
2. Annual milestone pathway calculations (linear and custom milestones).
3. Baseline emissions resolution from Phase 3 verified ledger with Scope 2 non-summation.
4. Intervention eligibility detection (ineligible interventions flagged with zero baseline).
5. Deterministic scenario simulation across timeline.
6. Overlapping intervention double-counting prevention (sequential residual abatement).
7. Scenario version snapshotting and audit reproducibility.
8. Financial calculations (CAPEX, OPEX, Payback, NPV, Cost/tCO2e avoided, Carbon price sensitivity).
9. Missing financial inputs explicit handling (zero fabricated returns).
10. Currency handling (INR primary, USD configurable).
11. Actual versus simulated separation in target progress tracking.
12. Target progress performance evaluation (ON_TRACK, AHEAD, BEHIND, scope and unit breakdown).
13. Strict multi-tenant isolation across all strategy endpoints.
14. Official Phase 3 emissions ledger records immutability invariant.
"""

import uuid
from datetime import date
import pytest
from fastapi.testclient import TestClient
from sqlalchemy.orm import Session

from app.main import app
from app.core.database import get_db, Base, engine
from app.core.security import hash_password, create_access_token

Base.metadata.create_all(bind=engine)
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

client = TestClient(app)


def get_test_db() -> Session:
    return next(get_db())


def create_strategy_context(prefix: str = "strat"):
    """Creates isolated user, organization, units, and membership."""
    db = get_test_db()
    uid = str(uuid.uuid4())[:8]

    user = User(
        email=f"{prefix}_{uid}@enterprise.com",
        hashed_password=hash_password("StrategyPass123!"),
        full_name=f"{prefix.capitalize()} Strategist",
        account_type=AccountType.ENTERPRISE,
        is_active=True,
    )
    db.add(user)
    db.commit()

    org = Organization(
        name=f"{prefix.upper()} Energy {uid}",
        slug=f"{prefix}-energy-{uid}",
        country="IN",
        consolidation_method=ConsolidationMethod.OPERATIONAL_CONTROL,
    )
    db.add(org)
    db.commit()

    unit1 = OrganizationUnit(
        organization_id=org.id,
        name="Bengaluru HQ Campus",
        unit_type=OrganizationUnitType.LOCATION,
        hierarchy_level=1,
        country="India",
        city="Bengaluru",
        metadata_json='{"headcount": 500, "floor_area_sqm": 25000.0, "revenue": 100000000.0}',
    )
    unit2 = OrganizationUnit(
        organization_id=org.id,
        name="Pune Assembly Plant",
        unit_type=OrganizationUnitType.DEPARTMENT,
        hierarchy_level=1,
        country="India",
        city="Pune",
        metadata_json='{"headcount": 300, "floor_area_sqm": 15000.0, "revenue": 60000000.0}',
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


def seed_baseline_ledger(db: Session, org_id: str, unit_id: str, year: int = 2024):
    """
    Populates known-value verified Phase 3 ledger entries for baseline year.
    Total: Scope 1 (50 tCO2e), Scope 2 Loc (100 tCO2e), Scope 2 Mkt (40 tCO2e), Scope 3 (30 tCO2e).
    Total Location-Based: 180.0 tCO2e
    Total Market-Based: 120.0 tCO2e
    """
    entries = [
        # Scope 1 Stationary Combustion (Boiler diesel): 30 tCO2e
        EmissionsLedgerEntry(
            organization_id=org_id,
            unit_id=unit_id,
            scope=GHGScope.SCOPE_1.value,
            category=Scope1Category.STATIONARY_COMBUSTION,
            subcategory="Industrial Boiler",
            original_quantity=3000.0,
            original_unit="litres",
            normalized_quantity=3000.0,
            normalized_unit="litres",
            emission_factor_version="2024.1",
            emission_factor_value=1.0,
            gwp_version="AR6",
            emissions_kg_co2e=30000.0,
            emissions_tco2e=30.0,
            calculation_method=CalculationMethod.AVERAGE_DATA,
            reporting_period=f"{year}-Q1",
            activity_date=date(year, 2, 10),
            is_verified=True,
            is_official_inventory=True,
            is_superseded=False,
        ),
        # Scope 1 Mobile Combustion (Commercial Fleet): 20 tCO2e
        EmissionsLedgerEntry(
            organization_id=org_id,
            unit_id=unit_id,
            scope=GHGScope.SCOPE_1.value,
            category=Scope1Category.MOBILE_COMBUSTION,
            subcategory="Delivery Vans",
            original_quantity=2000.0,
            original_unit="litres",
            normalized_quantity=2000.0,
            normalized_unit="litres",
            emission_factor_version="2024.1",
            emission_factor_value=1.0,
            gwp_version="AR6",
            emissions_kg_co2e=20000.0,
            emissions_tco2e=20.0,
            calculation_method=CalculationMethod.AVERAGE_DATA,
            reporting_period=f"{year}-Q2",
            activity_date=date(year, 5, 15),
            is_verified=True,
            is_official_inventory=True,
            is_superseded=False,
        ),
        # Scope 2 Location-Based Electricity: 100 tCO2e
        EmissionsLedgerEntry(
            organization_id=org_id,
            unit_id=unit_id,
            scope=GHGScope.SCOPE_2_LOCATION.value,
            category=Scope2Category.PURCHASED_ELECTRICITY,
            subcategory="Grid Power",
            original_quantity=100000.0,
            original_unit="kWh",
            normalized_quantity=100.0,
            normalized_unit="MWh",
            emission_factor_version="2024.1",
            emission_factor_value=1.0,
            gwp_version="AR6",
            emissions_kg_co2e=100000.0,
            emissions_tco2e=100.0,
            calculation_method=CalculationMethod.LOCATION_BASED,
            reporting_period=f"{year}-Q3",
            activity_date=date(year, 8, 20),
            is_verified=True,
            is_official_inventory=True,
            is_superseded=False,
        ),
        # Scope 2 Market-Based Electricity: 40 tCO2e (Dual reporting)
        EmissionsLedgerEntry(
            organization_id=org_id,
            unit_id=unit_id,
            scope=GHGScope.SCOPE_2_MARKET.value,
            category=Scope2Category.PURCHASED_ELECTRICITY,
            subcategory="Contract Electricity",
            original_quantity=100000.0,
            original_unit="kWh",
            normalized_quantity=100.0,
            normalized_unit="MWh",
            emission_factor_version="2024.1",
            emission_factor_value=0.4,
            gwp_version="AR6",
            emissions_kg_co2e=40000.0,
            emissions_tco2e=40.0,
            calculation_method=CalculationMethod.MARKET_BASED_INSTRUMENT,
            reporting_period=f"{year}-Q3",
            activity_date=date(year, 8, 20),
            is_verified=True,
            is_official_inventory=True,
            is_superseded=False,
        ),
        # Scope 3 Business Travel: 30 tCO2e
        EmissionsLedgerEntry(
            organization_id=org_id,
            unit_id=unit_id,
            scope=GHGScope.SCOPE_3.value,
            category=Scope3Category.CAT_6_BUSINESS_TRAVEL,
            subcategory="Domestic Flights",
            original_quantity=30000.0,
            original_unit="pkm",
            normalized_quantity=30000.0,
            normalized_unit="pkm",
            emission_factor_version="2024.1",
            emission_factor_value=1.0,
            gwp_version="AR6",
            emissions_kg_co2e=30000.0,
            emissions_tco2e=30.0,
            calculation_method=CalculationMethod.AVERAGE_DATA,
            reporting_period=f"{year}-Q4",
            activity_date=date(year, 11, 10),
            is_verified=True,
            is_official_inventory=True,
            is_superseded=False,
        ),
    ]
    db.add_all(entries)
    db.commit()


# ── TEST SUITE ────────────────────────────────────────────────────────────────

def test_target_creation_validation_and_linear_milestones():
    """
    1 & 2. Verify target creation, validation rules, and automatic linear milestone generation.
    Baseline = 180.0 tCO2e (50 S1 + 100 S2_loc + 30 S3). 50% reduction over 2024->2030 (6 years).
    """
    ctx = create_strategy_context(prefix="t_lin")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit1"].id
    seed_baseline_ledger(db, org_id, unit_id, year=2024)

    # 1. Invalid target: target_year <= baseline_year
    bad_req = {
        "name": "Invalid Target",
        "baseline_year": 2024,
        "target_year": 2024,
        "target_reduction_percentage": 50.0,
    }
    resp_bad = client.post(
        f"/api/v1/organizations/{org_id}/strategy/targets",
        headers=ctx["headers"],
        json=bad_req,
    )
    assert resp_bad.status_code == 400

    # 2. Valid 50% target for 2030
    req = {
        "name": "2030 Climate Net-50 Goal",
        "description": "50% reduction across corporate footprint",
        "baseline_year": 2024,
        "target_year": 2030,
        "target_reduction_percentage": 50.0,
        "pathway_type": "LINEAR",
        "scope2_method": "LOCATION_BASED",
    }
    resp = client.post(
        f"/api/v1/organizations/{org_id}/strategy/targets",
        headers=ctx["headers"],
        json=req,
    )
    assert resp.status_code == 201, resp.json()
    data = resp.json()
    assert data["name"] == "2030 Climate Net-50 Goal"
    assert data["baseline_value"] == 180.0  # 50 + 100 + 30
    assert data["target_value"] == 90.0     # 180 * (1 - 0.50)
    assert len(data["milestones"]) == 6     # 2025, 2026, 2027, 2028, 2029, 2030

    # Check linear progression
    m_2025 = data["milestones"][0]
    assert m_2025["milestone_year"] == 2025
    # Step 1/6 = 8.33% reduction -> 180 * (1 - 0.0833) = 165.0 tCO2e
    assert m_2025["expected_reduction_percentage"] == 8.33
    assert m_2025["target_emissions_tco2e"] == 165.0

    m_2030 = data["milestones"][-1]
    assert m_2030["milestone_year"] == 2030
    assert m_2030["expected_reduction_percentage"] == 50.0
    assert m_2030["target_emissions_tco2e"] == 90.0


def test_custom_milestones_and_scope_specific_target():
    """
    2 & 3. Verify scope-specific target (Scope 1 only) and custom milestone pathway.
    Baseline Scope 1 = 50.0 tCO2e.
    """
    ctx = create_strategy_context(prefix="t_scope")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit1"].id
    seed_baseline_ledger(db, org_id, unit_id, year=2024)

    req = {
        "name": "Scope 1 Fleet & Thermal Abatement",
        "scope": GHGScope.SCOPE_1.value,
        "baseline_year": 2024,
        "target_year": 2028,
        "target_reduction_percentage": 40.0,
        "pathway_type": "CUSTOM_MILESTONES",
        "custom_milestones": [
            {"milestone_year": 2025, "expected_reduction_percentage": 10.0},
            {"milestone_year": 2026, "expected_reduction_percentage": 20.0},
            {"milestone_year": 2028, "expected_reduction_percentage": 40.0},
        ],
    }
    resp = client.post(
        f"/api/v1/organizations/{org_id}/strategy/targets",
        headers=ctx["headers"],
        json=req,
    )
    assert resp.status_code == 201, resp.json()
    d = resp.json()
    assert d["scope"] == GHGScope.SCOPE_1.value
    assert d["baseline_value"] == 50.0   # Only Scope 1
    assert d["target_value"] == 30.0     # 50 * (1 - 0.40)
    assert len(d["milestones"]) == 3
    assert d["milestones"][0]["target_emissions_tco2e"] == 45.0
    assert d["milestones"][1]["target_emissions_tco2e"] == 40.0
    assert d["milestones"][2]["target_emissions_tco2e"] == 30.0


def test_scope2_market_based_target_separation():
    """
    3. Verify that selecting MARKET_BASED targets resolves Market baseline (120 tCO2e)
    and strictly avoids location-based double counting.
    """
    ctx = create_strategy_context(prefix="t_mkt")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit1"].id
    seed_baseline_ledger(db, org_id, unit_id, year=2024)

    req = {
        "name": "Market-Based Procurement Target",
        "baseline_year": 2024,
        "target_year": 2030,
        "target_reduction_percentage": 60.0,
        "scope2_method": "MARKET_BASED",
    }
    resp = client.post(
        f"/api/v1/organizations/{org_id}/strategy/targets",
        headers=ctx["headers"],
        json=req,
    )
    assert resp.status_code == 201, resp.json()
    d = resp.json()
    # Baseline Market-Based: 50 (S1) + 40 (S2_mkt) + 30 (S3) = 120.0 tCO2e (NEVER 180 or 220)
    assert d["baseline_value"] == 120.0
    assert d["target_value"] == 48.0     # 120 * (1 - 0.60)


def test_intervention_eligibility_and_zero_baseline_handling():
    """
    4. Verify intervention eligibility: eligible when baseline emissions exist,
    ineligible when zero baseline emissions exist (zero fabricated reductions).
    """
    ctx = create_strategy_context(prefix="itv_elig")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit1"].id
    seed_baseline_ledger(db, org_id, unit_id, year=2024)

    # Create scenario
    sc_resp = client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios",
        headers=ctx["headers"],
        json={
            "name": "Industrial Transition Scenario",
            "baseline_year": 2024,
            "target_year": 2030,
            "scope2_method": "LOCATION_BASED",
        },
    )
    assert sc_resp.status_code == 201
    sc_id = sc_resp.json()["id"]

    # Add eligible intervention: Solar PV for Purchased Electricity (baseline = 100 tCO2e)
    itv1_resp = client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/{sc_id}/interventions",
        headers=ctx["headers"],
        json={
            "name": "Rooftop Solar PV 40%",
            "intervention_type": "SOLAR_PV",
            "scope": GHGScope.SCOPE_2_LOCATION.value,
            "category": Scope2Category.PURCHASED_ELECTRICITY,
            "start_year": 2025,
            "completion_year": 2026,
            "reduction_percentage": 40.0,
        },
    )
    assert itv1_resp.status_code == 201
    i1 = itv1_resp.json()
    assert i1["is_eligible"] is True
    assert i1["baseline_emissions_tco2e"] == 100.0
    assert i1["annual_reduction_tco2e"] == 40.0

    # Add ineligible intervention: Waste Reduction (Scope 3 Cat 5) where org has 0 records
    itv2_resp = client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/{sc_id}/interventions",
        headers=ctx["headers"],
        json={
            "name": "Zero Waste Landfill",
            "intervention_type": "WASTE_REDUCTION",
            "scope": GHGScope.SCOPE_3.value,
            "category": Scope3Category.CAT_5_WASTE_GENERATED,
            "start_year": 2025,
            "completion_year": 2026,
            "reduction_percentage": 50.0,
        },
    )
    assert itv2_resp.status_code == 201
    i2 = itv2_resp.json()
    assert i2["is_eligible"] is False
    assert i2["baseline_emissions_tco2e"] == 0.0
    assert i2["annual_reduction_tco2e"] == 0.0
    assert "No verified baseline emissions" in i2["eligibility_reason"]


def test_overlapping_interventions_double_counting_prevention():
    """
    6. CRITICAL INVARIANT: Double-Counting Prevention.
    Adding two interventions to the SAME category:
    Intervention 1: Solar PV (40% of electricity = 40 tCO2e).
    Intervention 2: Green PPA (70% of electricity).
    Nominal sum: 40% + 70% = 110% = 110 tCO2e (exceeds 100 tCO2e baseline!).
    Double counting prevention:
      Residual after Solar PV = 100 - 40 = 60 tCO2e.
      Green PPA reduction = 60 * 70% = 42 tCO2e.
      Total adjusted reduction = 40 + 42 = 82 tCO2e <= 100.0 tCO2e!
      Overlap difference = 110 - 82 = 28 tCO2e eliminated.
    """
    ctx = create_strategy_context(prefix="dbl_cnt")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit1"].id
    seed_baseline_ledger(db, org_id, unit_id, year=2024)

    # 1. Create scenario
    sc = client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios",
        headers=ctx["headers"],
        json={
            "name": "Renewable Aggressive Mix",
            "baseline_year": 2024,
            "target_year": 2030,
        },
    ).json()
    sc_id = sc["id"]

    # 2. Add Solar PV (40%)
    client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/{sc_id}/interventions",
        headers=ctx["headers"],
        json={
            "name": "Solar PV 40%",
            "intervention_type": "SOLAR_PV",
            "scope": GHGScope.SCOPE_2_LOCATION.value,
            "category": Scope2Category.PURCHASED_ELECTRICITY,
            "start_year": 2025,
            "completion_year": 2025,
            "reduction_percentage": 40.0,
        },
    )

    # 3. Add Green PPA (70%) on same electricity
    client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/{sc_id}/interventions",
        headers=ctx["headers"],
        json={
            "name": "Green PPA 70%",
            "intervention_type": "RENEWABLE_PPA",
            "scope": GHGScope.SCOPE_2_LOCATION.value,
            "category": Scope2Category.PURCHASED_ELECTRICITY,
            "start_year": 2026,
            "completion_year": 2026,
            "reduction_percentage": 70.0,
        },
    )

    # 4. Fetch scenario with simulation
    sim_resp = client.get(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/{sc_id}",
        headers=ctx["headers"],
    )
    assert sim_resp.status_code == 200
    res = sim_resp.json()["simulation_result"]

    assert len(res["overlaps_detected"]) == 1
    warn = res["overlaps_detected"][0]
    assert warn["nominal_reduction_tco2e"] == 110.0
    assert warn["adjusted_reduction_tco2e"] == 82.0
    assert warn["overlap_difference_tco2e"] == 28.0
    assert "double counting" in warn["explanation"].lower()

    # Verify total annual reduction never exceeds baseline
    # Total baseline = 180. Electricity reduced by 82 -> target year simulated = 180 - 82 = 98.0 tCO2e
    assert res["total_annual_reduction_tco2e"] == 82.0
    assert res["target_year_simulated_emissions_tco2e"] == 98.0


def test_financial_calculations_and_missing_inputs_handling():
    """
    8, 9 & 10. Verify financial calculations:
    - Complete assessment when CAPEX, OPEX savings, discount rate are provided.
    - Incomplete assessment with explicit missing_inputs when inputs are absent.
    - Currency verification (INR primary, USD configurable).
    """
    ctx = create_strategy_context(prefix="fin_eval")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit1"].id
    seed_baseline_ledger(db, org_id, unit_id, year=2024)

    # 1. Incomplete financial scenario (no capex/opex)
    sc_incomp = client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios",
        headers=ctx["headers"],
        json={
            "name": "Incomplete Financials Scenario",
            "baseline_year": 2024,
            "target_year": 2030,
            "currency": "INR",
        },
    ).json()
    client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/{sc_incomp['id']}/interventions",
        headers=ctx["headers"],
        json={
            "name": "Boiler Tuning",
            "intervention_type": "BOILER_EFFICIENCY",
            "scope": GHGScope.SCOPE_1.value,
            "category": Scope1Category.STATIONARY_COMBUSTION,
            "start_year": 2025,
            "completion_year": 2025,
            "reduction_percentage": 20.0,
            # Missing capex and annual_opex_savings
        },
    )
    resp1 = client.get(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/{sc_incomp['id']}",
        headers=ctx["headers"],
    ).json()["simulation_result"]["financial_assessment"]

    assert resp1["is_complete"] is False
    assert len(resp1["missing_inputs"]) > 0
    assert any("CAPEX" in s for s in resp1["missing_inputs"])
    assert resp1["payback_period_years"] is None

    # 2. Complete financial scenario in USD
    # Baseline Boiler = 30 tCO2e. Reduction = 20% = 6 tCO2e/yr.
    # Over 6 years (2025 to 2030) = 36 tCO2e avoided.
    # CAPEX = $30,000. Annual OPEX Savings = $10,000. Annual OPEX Cost = $2,000. Net Savings = $8,000/yr.
    # Payback = 30,000 / 8,000 = 3.75 years.
    # Discount rate = 10% (0.10).
    sc_comp = client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios",
        headers=ctx["headers"],
        json={
            "name": "Clean Energy CAPEX Scenario",
            "baseline_year": 2024,
            "target_year": 2030,
            "currency": "USD",
        },
    ).json()
    client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/{sc_comp['id']}/interventions",
        headers=ctx["headers"],
        json={
            "name": "Solar Array",
            "intervention_type": "SOLAR_PV",
            "scope": GHGScope.SCOPE_2_LOCATION.value,
            "category": Scope2Category.PURCHASED_ELECTRICITY,
            "start_year": 2025,
            "completion_year": 2025,
            "reduction_percentage": 20.0,
            "capex": 30000.0,
            "annual_opex_savings": 10000.0,
            "annual_opex_cost": 2000.0,
            "discount_rate": 0.10,
        },
    )
    resp2 = client.get(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/{sc_comp['id']}",
        headers=ctx["headers"],
    ).json()["simulation_result"]["financial_assessment"]

    assert resp2["is_complete"] is True
    assert resp2["currency"] == "USD"
    assert resp2["total_capex"] == 30000.0
    assert resp2["net_annual_savings"] == 8000.0
    assert resp2["payback_period_years"] == 3.75
    assert resp2["npv"] is not None
    assert resp2["npv"] > 0  # 8000 * 4.355 - 30000 ~ 4840 > 0
    assert len(resp2["carbon_price_sensitivity"]) == 3


def test_scenario_versioning_and_reproducibility():
    """
    7. Verify scenario version snapshotting: saves frozen calculation state,
    increments version number, and preserves audit trail.
    """
    ctx = create_strategy_context(prefix="sc_ver")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit1"].id
    seed_baseline_ledger(db, org_id, unit_id, year=2024)

    sc = client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios",
        headers=ctx["headers"],
        json={
            "name": "Board Baseline Plan",
            "baseline_year": 2024,
            "target_year": 2030,
        },
    ).json()
    sc_id = sc["id"]

    # Freeze version 1
    ver_resp = client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/{sc_id}/versions",
        headers=ctx["headers"],
        json={
            "name": "v1.0 Executive Approved Plan",
            "description": "Approved by board for Q3 review",
        },
    )
    assert ver_resp.status_code == 201
    v1 = ver_resp.json()
    assert v1["version_number"] == 1
    assert v1["name"] == "v1.0 Executive Approved Plan"
    assert "snapshot_data" in v1
    assert v1["snapshot_data"]["simulation_result"]["baseline_emissions_tco2e"] == 180.0

    # Verify active scenario incremented to version 2
    sc_after = client.get(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/{sc_id}",
        headers=ctx["headers"],
    ).json()
    assert sc_after["current_version"] == 2


def test_scenario_comparison_service():
    """
    Verify side-by-side scenario comparison across 2 distinct pathways.
    """
    ctx = create_strategy_context(prefix="sc_cmp")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit1"].id
    seed_baseline_ledger(db, org_id, unit_id, year=2024)

    # Scenario 1: Moderate (Solar 30% only)
    sc1 = client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios",
        headers=ctx["headers"],
        json={"name": "Moderate Pathway", "baseline_year": 2024, "target_year": 2030},
    ).json()
    client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/{sc1['id']}/interventions",
        headers=ctx["headers"],
        json={
            "name": "Solar 30%",
            "intervention_type": "SOLAR_PV",
            "scope": GHGScope.SCOPE_2_LOCATION.value,
            "category": Scope2Category.PURCHASED_ELECTRICITY,
            "start_year": 2025,
            "completion_year": 2025,
            "reduction_percentage": 30.0,
        },
    )

    # Scenario 2: Aggressive (Solar 30% + Fleet EV 50%)
    sc2 = client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios",
        headers=ctx["headers"],
        json={"name": "Aggressive Pathway", "baseline_year": 2024, "target_year": 2030},
    ).json()
    client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/{sc2['id']}/interventions",
        headers=ctx["headers"],
        json={
            "name": "Solar 30%",
            "intervention_type": "SOLAR_PV",
            "scope": GHGScope.SCOPE_2_LOCATION.value,
            "category": Scope2Category.PURCHASED_ELECTRICITY,
            "start_year": 2025,
            "completion_year": 2025,
            "reduction_percentage": 30.0,
        },
    )
    client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/{sc2['id']}/interventions",
        headers=ctx["headers"],
        json={
            "name": "Fleet EV 50%",
            "intervention_type": "FLEET_ELECTRIFICATION",
            "scope": GHGScope.SCOPE_1.value,
            "category": Scope1Category.MOBILE_COMBUSTION,
            "start_year": 2025,
            "completion_year": 2025,
            "reduction_percentage": 50.0,
        },
    )

    # Compare
    cmp_resp = client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/compare",
        headers=ctx["headers"],
        json={"scenario_ids": [sc1["id"], sc2["id"]]},
    )
    assert cmp_resp.status_code == 200
    data = cmp_resp.json()
    assert len(data["scenarios"]) == 2
    # Scenario 1 reduces 30 tCO2e (Solar on 100) -> 150 tCO2e target year
    assert data["scenarios"][0]["annual_reduction_tco2e"] == 30.0
    assert data["scenarios"][0]["target_year_simulated_emissions_tco2e"] == 150.0
    # Scenario 2 reduces 30 (Solar) + 10 (Fleet 50% on 20) = 40 tCO2e -> 140 tCO2e target year
    assert data["scenarios"][1]["annual_reduction_tco2e"] == 40.0
    assert data["scenarios"][1]["target_year_simulated_emissions_tco2e"] == 140.0


def test_target_progress_tracking_and_actual_separation():
    """
    11 & 12. Verify actual verified performance vs target:
    - Only Phase 3 verified ledger counts as actuals.
    - Evaluates ON_TRACK, AHEAD, BEHIND.
    - Simulated scenario savings are NEVER mixed into measured progress.
    """
    ctx = create_strategy_context(prefix="prog_trk")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit1"].id

    # Baseline 2024: 180 tCO2e
    seed_baseline_ledger(db, org_id, unit_id, year=2024)

    # Seed 2025 verified actuals: Scope 1 (45), Scope 2 (80), Scope 3 (25) = 150.0 tCO2e
    # Reduction achieved = 180 - 150 = 30 tCO2e (16.67% reduction)
    e_2025_s1 = EmissionsLedgerEntry(
        organization_id=org_id,
        unit_id=unit_id,
        scope=GHGScope.SCOPE_1.value,
        category=Scope1Category.STATIONARY_COMBUSTION,
        original_quantity=4500.0,
        original_unit="litres",
        normalized_quantity=4500.0,
        normalized_unit="litres",
        emission_factor_version="2025.1",
        emission_factor_value=1.0,
        gwp_version="AR6",
        emissions_kg_co2e=45000.0,
        emissions_tco2e=45.0,
        calculation_method=CalculationMethod.AVERAGE_DATA,
        reporting_period="2025-01",
        activity_date=date(2025, 1, 15),
        is_verified=True,
        is_official_inventory=True,
        is_superseded=False,
    )
    e_2025_s2 = EmissionsLedgerEntry(
        organization_id=org_id,
        unit_id=unit_id,
        scope=GHGScope.SCOPE_2_LOCATION.value,
        category=Scope2Category.PURCHASED_ELECTRICITY,
        original_quantity=80000.0,
        original_unit="kWh",
        normalized_quantity=80.0,
        normalized_unit="MWh",
        emission_factor_version="2025.1",
        emission_factor_value=1.0,
        gwp_version="AR6",
        emissions_kg_co2e=80000.0,
        emissions_tco2e=80.0,
        calculation_method=CalculationMethod.LOCATION_BASED,
        reporting_period="2025-02",
        activity_date=date(2025, 2, 15),
        is_verified=True,
        is_official_inventory=True,
        is_superseded=False,
    )
    e_2025_s3 = EmissionsLedgerEntry(
        organization_id=org_id,
        unit_id=unit_id,
        scope=GHGScope.SCOPE_3.value,
        category=Scope3Category.CAT_6_BUSINESS_TRAVEL,
        original_quantity=25000.0,
        original_unit="pkm",
        normalized_quantity=25000.0,
        normalized_unit="pkm",
        emission_factor_version="2025.1",
        emission_factor_value=1.0,
        gwp_version="AR6",
        emissions_kg_co2e=25000.0,
        emissions_tco2e=25.0,
        calculation_method=CalculationMethod.AVERAGE_DATA,
        reporting_period="2025-03",
        activity_date=date(2025, 3, 15),
        is_verified=True,
        is_official_inventory=True,
        is_superseded=False,
    )
    db.add_all([e_2025_s1, e_2025_s2, e_2025_s3])
    db.commit()

    # Create 50% target for 2030 (linear pathway expected 2025 emissions = 165.0 tCO2e)
    target = client.post(
        f"/api/v1/organizations/{org_id}/strategy/targets",
        headers=ctx["headers"],
        json={
            "name": "Progress Tracking Verification",
            "baseline_year": 2024,
            "target_year": 2030,
            "target_reduction_percentage": 50.0,
        },
    ).json()
    t_id = target["id"]

    # Evaluate progress for 2025
    prog_resp = client.get(
        f"/api/v1/organizations/{org_id}/strategy/targets/{t_id}/progress?eval_year=2025",
        headers=ctx["headers"],
    )
    assert prog_resp.status_code == 200
    prog = prog_resp.json()

    assert prog["current_year"] == 2025
    assert prog["baseline_emissions_tco2e"] == 180.0
    assert prog["current_actual_emissions_tco2e"] == 150.0   # Actual from Phase 3
    assert prog["expected_milestone_emissions_tco2e"] == 165.0
    assert prog["reduction_achieved_tco2e"] == 30.0
    assert prog["reduction_achieved_percentage"] == 16.67
    assert prog["data_source"] == "PHASE_3_VERIFIED_LEDGER_ONLY"
    # Actuals (150) < Milestone (165) by > 5% -> Status = AHEAD
    assert prog["status"] == "AHEAD"
    assert len(prog["scope_breakdown"]) >= 3


def test_tenant_isolation_on_targets_and_scenarios():
    """
    13. Verify strict multi-tenant isolation across all Phase 5 endpoints.
    User in Org A cannot view, mutate, or simulate targets/scenarios of Org B.
    """
    ctx_a = create_strategy_context(prefix="tenant_a")
    ctx_b = create_strategy_context(prefix="tenant_b")

    # Create target in Org A
    t_a = client.post(
        f"/api/v1/organizations/{ctx_a['org'].id}/strategy/targets",
        headers=ctx_a["headers"],
        json={
            "name": "Tenant A Secret Target",
            "baseline_year": 2024,
            "baseline_value": 100.0,
            "target_year": 2030,
            "target_reduction_percentage": 40.0,
        },
    ).json()

    # User B attempts to read Target A -> 403 Forbidden
    resp_cross_read = client.get(
        f"/api/v1/organizations/{ctx_a['org'].id}/strategy/targets/{t_a['id']}",
        headers=ctx_b["headers"],
    )
    assert resp_cross_read.status_code == 403

    # User B attempts to delete Target A -> 403 Forbidden
    resp_cross_del = client.delete(
        f"/api/v1/organizations/{ctx_a['org'].id}/strategy/targets/{t_a['id']}",
        headers=ctx_b["headers"],
    )
    assert resp_cross_del.status_code == 403


def test_official_phase3_emissions_ledger_immutability():
    """
    14. CRITICAL INVARIANT: Strategy, targets, scenarios, and simulations
    must NEVER insert, update, supersede, or delete rows in the official Phase 3 emissions ledger.
    """
    ctx = create_strategy_context(prefix="ledger_imm")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit1"].id

    seed_baseline_ledger(db, org_id, unit_id, year=2024)

    # Count initial ledger entries and hash their states
    init_entries = db.query(EmissionsLedgerEntry).filter(EmissionsLedgerEntry.organization_id == org_id).all()
    assert len(init_entries) == 5
    init_hashes = [(e.id, e.emissions_tco2e, e.is_official_inventory, e.is_superseded) for e in init_entries]

    # Create target
    client.post(
        f"/api/v1/organizations/{org_id}/strategy/targets",
        headers=ctx["headers"],
        json={"name": "Immutability Target", "baseline_year": 2024, "target_year": 2030, "target_reduction_percentage": 50.0},
    )

    # Create scenario with multiple interventions and simulations
    sc = client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios",
        headers=ctx["headers"],
        json={"name": "Immutability Scenario", "baseline_year": 2024, "target_year": 2030},
    ).json()
    client.post(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/{sc['id']}/interventions",
        headers=ctx["headers"],
        json={
            "name": "Solar Array",
            "intervention_type": "SOLAR_PV",
            "scope": GHGScope.SCOPE_2_LOCATION.value,
            "category": Scope2Category.PURCHASED_ELECTRICITY,
            "start_year": 2025,
            "completion_year": 2026,
            "reduction_percentage": 40.0,
        },
    )
    # Trigger simulation query
    client.get(
        f"/api/v1/organizations/{org_id}/strategy/scenarios/{sc['id']}",
        headers=ctx["headers"],
    )

    # Verify ledger entries are completely unaltered
    post_entries = db.query(EmissionsLedgerEntry).filter(EmissionsLedgerEntry.organization_id == org_id).all()
    assert len(post_entries) == 5
    post_hashes = [(e.id, e.emissions_tco2e, e.is_official_inventory, e.is_superseded) for e in post_entries]
    assert init_hashes == post_hashes
