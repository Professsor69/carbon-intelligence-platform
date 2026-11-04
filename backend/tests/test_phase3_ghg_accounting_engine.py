"""
Targeted Pytest Suite for Phase 3 — Core GHG Protocol Carbon Accounting Engine.
Verifies Scope 1, Scope 2 (Dual Method), Scope 3 (All 15 categories),
Decimal arithmetic, GWP conversions (AR6/AR5), recalculation provenance,
consolidation boundaries (Operational Control vs Equity Share), and tenant isolation.
"""

from decimal import Decimal
from datetime import date
import uuid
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
from app.models.activity_record import ActivityRecord, ActivityCategory, ActivityReviewStatus
from app.models.emissions_ledger import (
    GHGScope,
    Scope1Category,
    Scope2Category,
    Scope3Category,
)
from app.services.accounting_engine import CarbonAccountingEngine, FactorResolutionError
from app.services.gwp_registry import get_gwp, convert_gases_to_co2e
from app.services.scope_classifier import classify_activity_scope
from app.services.factor_service import FactorRegistryService

client = TestClient(app)


def get_test_db() -> Session:
    db = next(get_db())
    return db


def create_enterprise_accounting_context(prefix: str = "acct"):
    """Helper to set up organization, units, and auth headers for accounting tests."""
    db = get_test_db()
    # Ensure official factors are seeded
    FactorRegistryService.ensure_official_factors_seeded(db)

    uid = uuid.uuid4().hex[:8]
    # User
    user = User(
        email=f"{prefix}_{uid}_manager@enterprise.com",
        hashed_password=hash_password("EnterpriseSecPass123!"),
        full_name="Carbon Accounting Officer",
        account_type=AccountType.ENTERPRISE,
        is_active=True,
    )
    db.add(user)
    db.commit()

    # Organization
    org = Organization(
        name=f"{prefix.upper()} Global Corp {uid}",
        slug=f"{prefix}-corp-{uid}",
        country="IN",
        consolidation_method=ConsolidationMethod.OPERATIONAL_CONTROL,
    )
    db.add(org)
    db.commit()

    # Subsidiary Unit with 70% Equity Share
    sub_unit = OrganizationUnit(
        organization_id=org.id,
        name="Maharashtra Manufacturing Plant",
        unit_type=OrganizationUnitType.SUBSIDIARY,
        hierarchy_level=1,
        country="India",
        city="Pune",
        metadata_json='{"equity_percentage": 70.0}',
    )
    db.add(sub_unit)
    db.commit()

    # Member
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
        "unit": sub_unit,
        "token": token,
        "headers": headers,
    }


def test_scope_classification_all_categories():
    """Verify that Scope 1, Scope 2, and all 15 Scope 3 categories classify accurately."""
    # Scope 1
    s, cat, _ = classify_activity_scope("STATIONARY_FUEL", "Diesel Generator")
    assert s == GHGScope.SCOPE_1
    assert cat == Scope1Category.STATIONARY_COMBUSTION

    s, cat, _ = classify_activity_scope("COMPANY_VEHICLES", "Fleet Trucks")
    assert s == GHGScope.SCOPE_1
    assert cat == Scope1Category.MOBILE_COMBUSTION

    s, cat, _ = classify_activity_scope("REFRIGERANTS", "HVAC R-134a")
    assert s == GHGScope.SCOPE_1
    assert cat == Scope1Category.FUGITIVE_EMISSIONS

    s, cat, _ = classify_activity_scope("PROCESS_EMISSIONS", "Cement Calcination")
    assert s == GHGScope.SCOPE_1
    assert cat == Scope1Category.PROCESS_EMISSIONS

    # Scope 2
    s, cat, _ = classify_activity_scope("ELECTRICITY", "Grid Power")
    assert s == GHGScope.SCOPE_2_LOCATION
    assert cat == Scope2Category.PURCHASED_ELECTRICITY

    s, cat, _ = classify_activity_scope("PURCHASED_STEAM", "Industrial Steam")
    assert s == GHGScope.SCOPE_2_LOCATION
    assert cat == Scope2Category.PURCHASED_STEAM

    # Scope 3 (All 15 categories)
    scope3_test_cases = [
        ("PURCHASED_GOODS", Scope3Category.CAT_1_PURCHASED_GOODS),
        ("CAPITAL_GOODS", Scope3Category.CAT_2_CAPITAL_GOODS),
        ("FUEL_ENERGY_ACTIVITIES", Scope3Category.CAT_3_FUEL_ENERGY_ACTIVITIES),
        ("UPSTREAM_TRANSPORTATION", Scope3Category.CAT_4_UPSTREAM_TRANSPORTATION),
        ("WASTE", Scope3Category.CAT_5_WASTE_GENERATED),
        ("BUSINESS_TRAVEL", Scope3Category.CAT_6_BUSINESS_TRAVEL),
        ("EMPLOYEE_COMMUTING", Scope3Category.CAT_7_EMPLOYEE_COMMUTING),
        ("UPSTREAM_LEASED_ASSETS", Scope3Category.CAT_8_UPSTREAM_LEASED_ASSETS),
        ("DOWNSTREAM_TRANSPORTATION", Scope3Category.CAT_9_DOWNSTREAM_TRANSPORTATION),
        ("PROCESSING_SOLD_PRODUCTS", Scope3Category.CAT_10_PROCESSING_SOLD_PRODUCTS),
        ("USE_SOLD_PRODUCTS", Scope3Category.CAT_11_USE_SOLD_PRODUCTS),
        ("END_OF_LIFE", Scope3Category.CAT_12_END_OF_LIFE),
        ("DOWNSTREAM_LEASED_ASSETS", Scope3Category.CAT_13_DOWNSTREAM_LEASED_ASSETS),
        ("FRANCHISES", Scope3Category.CAT_14_FRANCHISES),
        ("INVESTMENTS", Scope3Category.CAT_15_INVESTMENTS),
    ]

    for raw_cat, expected_cat in scope3_test_cases:
        s, c, _ = classify_activity_scope(raw_cat)
        assert s == GHGScope.SCOPE_3
        assert c == expected_cat


def test_gwp_registry_and_decimal_arithmetic():
    """Verify IPCC AR6 vs AR5 GWP conversion and exact Decimal numerical results."""
    # AR6 GWPs
    assert get_gwp("CO2", "AR6") == Decimal("1.0")
    assert get_gwp("CH4", "AR6") == Decimal("27.9")
    assert get_gwp("N2O", "AR6") == Decimal("273.0")
    assert get_gwp("SF6", "AR6") == Decimal("25200.0")

    # AR5 GWPs
    assert get_gwp("CH4", "AR5") == Decimal("28.0")
    assert get_gwp("N2O", "AR5") == Decimal("265.0")

    # Known-value gas conversion: 100 kg CO2 + 2 kg CH4 + 0.5 kg N2O in AR6
    # 100 * 1 + 2 * 27.9 + 0.5 * 273 = 100 + 55.8 + 136.5 = 292.3 kg CO2e
    gas_mix = {"CO2": Decimal("100.0"), "CH4": Decimal("2.0"), "N2O": Decimal("0.5")}
    total_co2e, breakdown = convert_gases_to_co2e(gas_mix, version="AR6")
    assert total_co2e == Decimal("292.3")
    assert breakdown["CO2"] == Decimal("100.0")
    assert breakdown["CH4"] == Decimal("55.8")
    assert breakdown["N2O"] == Decimal("136.5")


def test_scope1_known_value_calculation_and_ledger():
    """Test Scope 1 direct fuel calculation with verified DEFRA diesel factor."""
    ctx = create_enterprise_accounting_context("s1")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit"].id

    # Create verified activity: 1000 Liters of Stationary Diesel
    act = ActivityRecord(
        organization_id=org_id,
        unit_id=unit_id,
        category=ActivityCategory.STATIONARY_FUEL,
        activity_type="diesel",
        activity_date=date(2026, 3, 10),
        reporting_period="2026-03",
        quantity=1000.0,
        unit="liters",
        normalized_quantity=1000.0,
        normalized_unit="liters",
        source_supplier="National Petroleum",
        review_status=ActivityReviewStatus.VERIFIED,
    )
    db.add(act)
    db.commit()

    # Trigger calculation via API
    res = client.post(
        f"/api/v1/organizations/{org_id}/accounting/calculate",
        json={"reporting_period": "2026-03", "gwp_version": "AR6"},
        headers=ctx["headers"],
    )
    assert res.status_code == 201, res.text
    run_data = res.json()
    assert run_data["total_activities_processed"] == 1
    # 1000 L * ~2.68697 kg/L = ~2686.97 kg CO2e = ~2.68697 tCO2e
    assert run_data["scope1_tco2e"] > 2.68 and run_data["scope1_tco2e"] < 2.69

    # Query Ledger
    ledger_res = client.get(
        f"/api/v1/organizations/{org_id}/accounting/ledger?period=2026-03",
        headers=ctx["headers"],
    )
    assert ledger_res.status_code == 200
    entries = ledger_res.json()
    assert len(entries) == 1
    e = entries[0]
    assert e["scope"] == "SCOPE_1"
    assert e["category"] == "STATIONARY_COMBUSTION"
    assert e["original_quantity"] == 1000.0
    assert e["is_official_inventory"] is True
    assert "DEFRA" in e["factor_source"]


def test_scope2_dual_method_independent_calculations():
    """
    Test Scope 2 dual reporting:
    Location-Based uses grid factor (India CEA 0.716 kg/kWh).
    Market-Based uses Contractual Instrument (100% Solar PPA = 0.0 kg/kWh).
    Verifies both are stored independently and NEVER summed together.
    """
    ctx = create_enterprise_accounting_context("s2")
    db = get_test_db()
    org_id = ctx["org"].id

    # Create 10,000 kWh Electricity consumption with PPA contract instrument (0.0 factor)
    act = ActivityRecord(
        organization_id=org_id,
        category=ActivityCategory.ELECTRICITY,
        activity_type="grid_electricity",
        activity_date=date(2026, 3, 15),
        reporting_period="2026-03",
        quantity=10000.0,
        unit="kWh",
        normalized_quantity=10000.0,
        normalized_unit="kWh",
        market_based_instrument="PPA_SOLAR",
        contract_emission_factor=0.0,
        review_status=ActivityReviewStatus.VERIFIED,
    )
    db.add(act)
    db.commit()

    # Trigger calculation
    res = client.post(
        f"/api/v1/organizations/{org_id}/accounting/calculate",
        json={"reporting_period": "2026-03", "gwp_version": "AR6"},
        headers=ctx["headers"],
    )
    assert res.status_code == 201
    run = res.json()

    # 10,000 kWh * 0.716 kg/kWh = 7,160 kg CO2e = 7.16 tCO2e Location-Based
    assert run["scope2_location_tco2e"] >= 7.1 and run["scope2_location_tco2e"] <= 7.2
    # Market-Based backed by PPA has factor 0.0 -> 0.0 tCO2e
    assert run["scope2_market_tco2e"] == 0.0

    # Verify Scope 2 Comparison API
    comp_res = client.get(
        f"/api/v1/organizations/{org_id}/accounting/scope2-comparison?period=2026-03",
        headers=ctx["headers"],
    )
    assert comp_res.status_code == 200
    comp = comp_res.json()
    assert comp["location_based_tco2e"] >= 7.1
    assert comp["market_based_tco2e"] == 0.0
    assert comp["variance_tco2e"] == comp["location_based_tco2e"]
    assert "PPA_SOLAR" in comp["active_market_instruments"]


def test_missing_incompatible_factor_rejection():
    """Verify that calculations strictly reject missing or incompatible factors without silent fallbacks."""
    db = get_test_db()
    act = ActivityRecord(
        organization_id="org-dummy",
        category="NON_EXISTENT_UNMAPPED_CATEGORY",
        activity_date=date(2026, 3, 1),
        quantity=500.0,
        unit="exotic_unit",
        normalized_quantity=500.0,
        normalized_unit="exotic_unit",
        review_status=ActivityReviewStatus.VERIFIED,
    )

    with pytest.raises(FactorResolutionError) as exc_info:
        CarbonAccountingEngine.resolve_emission_factor(
            db=db,
            category=act.category,
            unit=act.normalized_unit,
        )
    assert "No approved emission factor found" in str(exc_info.value)


def test_recalculation_historical_preservation():
    """Verify that recalculations supersede active records and preserve complete audit lineage."""
    ctx = create_enterprise_accounting_context("recalc")
    db = get_test_db()
    org_id = ctx["org"].id

    # 1. Add activity and calculate first run
    act = ActivityRecord(
        organization_id=org_id,
        category=ActivityCategory.STATIONARY_FUEL,
        activity_type="diesel",
        activity_date=date(2026, 2, 1),
        reporting_period="2026-02",
        quantity=500.0,
        unit="liters",
        normalized_quantity=500.0,
        normalized_unit="liters",
        review_status=ActivityReviewStatus.VERIFIED,
    )
    db.add(act)
    db.commit()

    run1 = client.post(
        f"/api/v1/organizations/{org_id}/accounting/calculate",
        json={"reporting_period": "2026-02"},
        headers=ctx["headers"],
    )
    assert run1.status_code == 201

    # Check 1 active ledger entry
    entries1 = client.get(
        f"/api/v1/organizations/{org_id}/accounting/ledger?period=2026-02&active_only=true",
        headers=ctx["headers"],
    ).json()
    assert len(entries1) == 1
    assert entries1[0]["is_superseded"] is False

    # 2. Trigger recalculation
    recalc_res = client.post(
        f"/api/v1/organizations/{org_id}/accounting/recalculate",
        json={
            "reporting_period": "2026-02",
            "recalculation_reason": "Updated audit factor baseline per ISO 14064-1 review",
        },
        headers=ctx["headers"],
    )
    assert recalc_res.status_code == 200

    # Active ledger still returns 1 entry
    active_entries = client.get(
        f"/api/v1/organizations/{org_id}/accounting/ledger?period=2026-02&active_only=true",
        headers=ctx["headers"],
    ).json()
    assert len(active_entries) == 1
    assert active_entries[0]["is_superseded"] is False

    # Total ledger (active_only=false) returns 2 entries: historical is preserved with is_superseded=true
    all_entries = client.get(
        f"/api/v1/organizations/{org_id}/accounting/ledger?period=2026-02&active_only=false",
        headers=ctx["headers"],
    ).json()
    assert len(all_entries) == 2
    superseded = [e for e in all_entries if e["is_superseded"]]
    assert len(superseded) == 1
    assert "ISO 14064-1" in superseded[0]["recalculation_reason"]


def test_organization_consolidation_and_zero_double_counting():
    """Verify that Equity Share consolidation scales unit emissions by equity % and double-counting is prevented."""
    ctx = create_enterprise_accounting_context("con")
    db = get_test_db()
    org_id = ctx["org"].id
    unit_id = ctx["unit"].id  # Unit has 70% equity share configured in metadata_json

    # Add 1000 liters diesel activity assigned to Pune subsidiary unit (70% equity share)
    act = ActivityRecord(
        organization_id=org_id,
        unit_id=unit_id,
        category=ActivityCategory.STATIONARY_FUEL,
        activity_type="diesel",
        activity_date=date(2026, 3, 20),
        reporting_period="2026-03",
        quantity=1000.0,
        unit="liters",
        normalized_quantity=1000.0,
        normalized_unit="liters",
        review_status=ActivityReviewStatus.VERIFIED,
    )
    db.add(act)
    db.commit()

    # Calculate
    client.post(
        f"/api/v1/organizations/{org_id}/accounting/calculate",
        json={"reporting_period": "2026-03"},
        headers=ctx["headers"],
    )

    # Summary with OPERATIONAL_CONTROL (100% inclusion)
    op_summary = client.get(
        f"/api/v1/organizations/{org_id}/accounting/summary?period=2026-03&consolidation=OPERATIONAL_CONTROL",
        headers=ctx["headers"],
    ).json()
    op_s1 = op_summary["scope1_tco2e"]
    assert op_s1 > 2.68 and op_s1 < 2.69

    # Summary with EQUITY_SHARE (70% inclusion)
    eq_summary = client.get(
        f"/api/v1/organizations/{org_id}/accounting/summary?period=2026-03&consolidation=EQUITY_SHARE",
        headers=ctx["headers"],
    ).json()
    eq_s1 = eq_summary["scope1_tco2e"]
    # 2.68697 * 0.70 = ~1.88 tCO2e
    assert eq_s1 > 1.87 and eq_s1 < 1.89
    assert eq_s1 < op_s1


def test_tenant_isolation_on_accounting():
    """Verify cross-tenant isolation: Tenant B cannot query or trigger Tenant A's carbon accounting."""
    ctx_a = create_enterprise_accounting_context("org_a")
    ctx_b = create_enterprise_accounting_context("org_b")
    org_a_id = ctx_a["org"].id

    # User B attempting to calculate emissions for Org A
    res = client.post(
        f"/api/v1/organizations/{org_a_id}/accounting/calculate",
        json={"reporting_period": "2026-03"},
        headers=ctx_b["headers"],
    )
    assert res.status_code == 403

    # User B attempting to read Org A's ledger
    res_ledger = client.get(
        f"/api/v1/organizations/{org_a_id}/accounting/ledger",
        headers=ctx_b["headers"],
    )
    assert res_ledger.status_code == 403
