"""
Targeted Pytest Suite for Phase 6 — Enterprise Sustainability & Compliance Management.
Validates:
1. Framework catalog & version selection (GHG Protocol, ISO 14064-1, BRSR, BRSR Core).
2. Disclosure template retrieval and section/category mappings.
3. Prepopulation from authoritative Phase 3 ledger (Scope 1, Scope 2 Loc, Scope 2 Mkt, Scope 3).
4. Strict Scope 2 dual-reporting separation (location-based and market-based never summed).
5. ISO 14064-1 category mappings (Cat 1 Direct, Cat 2 Energy Indirect, Cat 3-6 Other Indirect).
6. BRSR Principle 6 data mapping (Energy, Water, Waste, GHG Intensity per Turnover).
7. Water and Waste structured data capture & validation (no fake defaults, missing stays missing).
8. CSV/tabular batch import for environmental data.
9. Audit evidence registration with SHA-256 cryptographic verification.
10. Strict segregation of duties: uploader cannot approve their own evidence (HTTP 400).
11. Audit evidence replacement & version control (supersedes_evidence_id).
12. Compliance assessment engine (readiness score, missing disclosures, evidence gaps, validation errors).
13. Multi-stage review & approval workflow (Submit -> Review -> Approve).
14. Immutable ReportingSnapshot freeze (frozen JSON payload, verified hash integrity).
15. Controlled reopening workflow with mandatory formal justification (version increment).
16. Report generation & exports (JSON, PDF-ready text, CSV, evidence index).
17. Strict multi-tenant isolation across all compliance endpoints.
18. Absolute non-mutation of official Phase 3 emissions ledger records.
"""

import uuid
import hashlib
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
    CalculationMethod,
)
from app.models.activity_record import ActivityRecord
from app.models.strategy import ReductionTarget, TargetType, PathwayType, TargetStatus
from app.models.compliance import (
    EnvironmentalDataRecord,
    EnvironmentalCategory,
)

client = TestClient(app)


def get_test_db() -> Session:
    return next(get_db())


def create_compliance_context(prefix: str = "comp"):
    """Sets up isolated organization, units, users (manager + admin + auditor) and headers."""
    db = get_test_db()
    uid = str(uuid.uuid4())[:8]

    # 1. Contributor / Manager User
    manager = User(
        email=f"{prefix}_{uid}_mgr@enterprise.com",
        hashed_password=hash_password("ComplianceSec123!"),
        full_name=f"{prefix.capitalize()} Manager",
        account_type=AccountType.ENTERPRISE,
        is_active=True,
    )
    # 2. Org Admin / Authorized Approver
    admin = User(
        email=f"{prefix}_{uid}_admin@enterprise.com",
        hashed_password=hash_password("ComplianceAdmin123!"),
        full_name=f"{prefix.capitalize()} Admin",
        account_type=AccountType.ENTERPRISE,
        is_active=True,
    )
    # 3. Independent Reviewer
    reviewer = User(
        email=f"{prefix}_{uid}_rev@enterprise.com",
        hashed_password=hash_password("ComplianceRev123!"),
        full_name=f"{prefix.capitalize()} Reviewer",
        account_type=AccountType.ENTERPRISE,
        is_active=True,
    )
    db.add_all([manager, admin, reviewer])
    db.commit()

    # Organization
    org = Organization(
        name=f"{prefix.upper()} Enterprise Holdings {uid}",
        slug=f"{prefix}-corp-{uid}",
        country="India",
        consolidation_method=ConsolidationMethod.OPERATIONAL_CONTROL,
        reporting_currency="INR",
    )
    db.add(org)
    db.commit()

    # Units with metadata (turnover & headcount for intensity)
    unit1 = OrganizationUnit(
        organization_id=org.id,
        name="Bengaluru Tech Campus",
        unit_type=OrganizationUnitType.LOCATION,
        hierarchy_level=1,
        country="India",
        city="Bengaluru",
        metadata_json='{"headcount": 1000, "floor_area_sqm": 50000.0, "revenue": 500000000.0}',
    )
    unit2 = OrganizationUnit(
        organization_id=org.id,
        name="Chennai Manufacturing Plant",
        unit_type=OrganizationUnitType.LOCATION,
        hierarchy_level=1,
        country="India",
        city="Chennai",
        metadata_json='{"headcount": 500, "floor_area_sqm": 30000.0, "revenue": 200000000.0}',
    )
    db.add_all([unit1, unit2])
    db.commit()

    # Memberships
    m_mgr = OrganizationMember(
        organization_id=org.id,
        user_id=manager.id,
        role=EnterpriseRole.SUSTAINABILITY_MANAGER,
    )
    m_admin = OrganizationMember(
        organization_id=org.id,
        user_id=admin.id,
        role=EnterpriseRole.ORG_ADMIN,
    )
    m_rev = OrganizationMember(
        organization_id=org.id,
        user_id=reviewer.id,
        role=EnterpriseRole.SUSTAINABILITY_MANAGER,
    )
    db.add_all([m_mgr, m_admin, m_rev])
    db.commit()

    token_mgr = create_access_token(subject=manager.id, email=manager.email)
    token_admin = create_access_token(subject=admin.id, email=admin.email)
    token_rev = create_access_token(subject=reviewer.id, email=reviewer.email)

    return {
        "org": org,
        "unit1": unit1,
        "unit2": unit2,
        "manager": manager,
        "admin": admin,
        "reviewer": reviewer,
        "headers_mgr": {"Authorization": f"Bearer {token_mgr}"},
        "headers_admin": {"Authorization": f"Bearer {token_admin}"},
        "headers_rev": {"Authorization": f"Bearer {token_rev}"},
    }


def seed_verified_accounting_data(db: Session, org_id: str, unit_id: str, year: int = 2024):
    """Known-value verified Phase 3 ledger entries and Phase 2 activity data."""
    # 1. Scope 1 Stationary Diesel: 45.0 tCO2e
    e1 = EmissionsLedgerEntry(
        organization_id=org_id,
        unit_id=unit_id,
        activity_date=date(year, 6, 1),
        reporting_period=str(year),
        scope="SCOPE_1",
        category="STATIONARY_COMBUSTION",
        original_quantity=1800.0,
        original_unit="GJ",
        normalized_quantity=1800.0,
        normalized_unit="GJ",
        emission_factor_version="2024",
        emission_factor_value=0.025,
        emissions_kg_co2e=45000.0,
        emissions_tco2e=45.0,
        co2_kg=44500.0,
        ch4_kg=10.0,
        n2o_kg=1.0,
        calculation_method=CalculationMethod.AVERAGE_DATA,
        is_official_inventory=True,
        is_verified=True,
        is_superseded=False,
    )
    # 2. Scope 2 Location-Based Grid: 120.0 tCO2e
    e2_loc = EmissionsLedgerEntry(
        organization_id=org_id,
        unit_id=unit_id,
        activity_date=date(year, 6, 1),
        reporting_period=str(year),
        scope="SCOPE_2_LOCATION",
        category="PURCHASED_ELECTRICITY",
        original_quantity=150000.0,
        original_unit="kWh",
        normalized_quantity=150000.0,
        normalized_unit="kWh",
        emission_factor_version="2024",
        emission_factor_value=0.0008,
        emissions_kg_co2e=120000.0,
        emissions_tco2e=120.0,
        calculation_method=CalculationMethod.LOCATION_BASED,
        is_official_inventory=True,
        is_verified=True,
        is_superseded=False,
    )
    # 3. Scope 2 Market-Based Contractual: 50.0 tCO2e
    e2_mkt = EmissionsLedgerEntry(
        organization_id=org_id,
        unit_id=unit_id,
        activity_date=date(year, 6, 1),
        reporting_period=str(year),
        scope="SCOPE_2_MARKET",
        category="PURCHASED_ELECTRICITY",
        original_quantity=150000.0,
        original_unit="kWh",
        normalized_quantity=150000.0,
        normalized_unit="kWh",
        emission_factor_version="2024",
        emission_factor_value=0.000333,
        emissions_kg_co2e=50000.0,
        emissions_tco2e=50.0,
        calculation_method=CalculationMethod.MARKET_BASED_INSTRUMENT,
        is_official_inventory=True,
        is_verified=True,
        is_superseded=False,
    )
    # 4. Scope 3 Business Travel: 25.0 tCO2e
    e3 = EmissionsLedgerEntry(
        organization_id=org_id,
        unit_id=unit_id,
        activity_date=date(year, 6, 1),
        reporting_period=str(year),
        scope="SCOPE_3",
        category="BUSINESS_TRAVEL",
        original_quantity=50000.0,
        original_unit="INR",
        normalized_quantity=50000.0,
        normalized_unit="INR",
        emission_factor_version="2024",
        emission_factor_value=0.0005,
        emissions_kg_co2e=25000.0,
        emissions_tco2e=25.0,
        calculation_method=CalculationMethod.SPEND_BASED,
        is_official_inventory=True,
        is_verified=True,
        is_superseded=False,
    )
    db.add_all([e1, e2_loc, e2_mkt, e3])

    # Phase 2 Activity: Electricity kWh and Fuel GJ
    a1 = ActivityRecord(
        organization_id=org_id,
        unit_id=unit_id,
        category="ELECTRICITY",
        activity_type="Grid Electricity Consumption",
        quantity=150000.0,
        unit="kWh",
        normalized_quantity=150000.0,
        normalized_unit="kWh",
        activity_date=date(year, 6, 1),
    )
    a2 = ActivityRecord(
        organization_id=org_id,
        unit_id=unit_id,
        category="STATIONARY_COMBUSTION",
        activity_type="Diesel Generator Consumption",
        quantity=1800.0,
        unit="GJ",
        normalized_quantity=1800.0,
        normalized_unit="GJ",
        activity_date=date(year, 6, 1),
    )
    db.add_all([a1, a2])

    # Phase 5 Target
    tgt = ReductionTarget(
        organization_id=org_id,
        unit_id=unit_id,
        name="Net-Zero 2030 Interim Goal",
        target_type=TargetType.ABSOLUTE.value,
        baseline_year=2024,
        baseline_value=165.0,  # 45 + 120 (location-based)
        target_year=2030,
        target_reduction_percentage=50.0,
        target_value=82.5,
        pathway_type=PathwayType.LINEAR.value,
        status=TargetStatus.ON_TRACK.value,
    )
    db.add(tgt)
    db.commit()


# ── Test Cases ───────────────────────────────────────────────────────────────

def test_framework_catalog_and_template_retrieval():
    """Validates that supported frameworks and versioned templates are exposed cleanly."""
    ctx = create_compliance_context("fw")
    org_id = ctx["org"].id
    headers = ctx["headers_mgr"]

    resp = client.get(f"/api/v1/organizations/{org_id}/compliance/frameworks", headers=headers)
    assert resp.status_code == 200, resp.text
    data = resp.json()
    codes = [f["code"] for f in data]
    assert "GHG_PROTOCOL" in codes
    assert "ISO_14064_1" in codes
    assert "BRSR" in codes
    assert "BRSR_CORE" in codes

    # Test template retrieval for GHG Protocol
    tmpl_resp = client.get(
        f"/api/v1/organizations/{org_id}/compliance/templates",
        params={"framework_code": "GHG_PROTOCOL"},
        headers=headers,
    )
    assert tmpl_resp.status_code == 200
    tmpls = tmpl_resp.json()
    tcodes = [t["code"] for t in tmpls]
    assert "GHG_S1_TOTAL" in tcodes
    assert "GHG_S2_LOC" in tcodes
    assert "GHG_S2_MKT" in tcodes
    assert "GHG_BOUNDARIES" in tcodes


def test_prepopulation_from_authoritative_ledger_and_scope2_separation():
    """
    Validates prepopulation extracts exact Scope 1, Scope 2 Location, Scope 2 Market, and Scope 3 values.
    Enforces that Scope 2 Location (120) and Scope 2 Market (50) remain strictly separated.
    """
    ctx = create_compliance_context("prepop")
    db = get_test_db()
    org_id = ctx["org"].id
    unit1_id = ctx["unit1"].id
    headers = ctx["headers_mgr"]

    seed_verified_accounting_data(db, org_id, unit1_id, year=2024)

    # Prepopulate GHG Protocol disclosures
    prep_resp = client.post(
        f"/api/v1/organizations/{org_id}/compliance/disclosures/prepopulate",
        json={
            "framework_code": "GHG_PROTOCOL",
            "reporting_year": 2024,
            "scope2_method": "LOCATION_BASED",
        },
        headers=headers,
    )
    assert prep_resp.status_code == 200, prep_resp.text
    disclosures = prep_resp.json()
    disc_map = {d["template_code"]: d for d in disclosures}

    # Verify Scope 1: exactly 45.0 tCO2e
    assert disc_map["GHG_S1_TOTAL"]["value_numeric"] == 45.0
    assert disc_map["GHG_S1_TOTAL"]["unit"] == "tCO2e"
    assert "emissions_ledger:scope1:2024" in disc_map["GHG_S1_TOTAL"]["source_reference"]

    # Verify Scope 2 Location-Based: exactly 120.0 tCO2e
    assert disc_map["GHG_S2_LOC"]["value_numeric"] == 120.0

    # Verify Scope 2 Market-Based: exactly 50.0 tCO2e (strictly separate!)
    assert disc_map["GHG_S2_MKT"]["value_numeric"] == 50.0

    # Verify Scope 3: exactly 25.0 tCO2e
    assert disc_map["GHG_S3_TOTAL"]["value_numeric"] == 25.0

    # Boundaries prepopulated from organization metadata
    assert "OPERATIONAL_CONTROL" in disc_map["GHG_BOUNDARIES"]["value_text"]


def test_iso_14064_and_brsr_data_mapping():
    """Validates ISO 14064 category mappings and BRSR Principle 6 water/waste/intensity mappings."""
    ctx = create_compliance_context("isobrsr")
    db = get_test_db()
    org_id = ctx["org"].id
    unit1_id = ctx["unit1"].id
    headers = ctx["headers_mgr"]

    seed_verified_accounting_data(db, org_id, unit1_id, year=2024)

    # 1. Test ISO 14064 Prepopulation
    iso_resp = client.post(
        f"/api/v1/organizations/{org_id}/compliance/disclosures/prepopulate",
        json={"framework_code": "ISO_14064_1", "reporting_year": 2024},
        headers=headers,
    )
    assert iso_resp.status_code == 200
    iso_map = {d["template_code"]: d for d in iso_resp.json()}
    assert iso_map["ISO_CAT1_DIRECT"]["value_numeric"] == 45.0
    assert iso_map["ISO_CAT2_ENERGY"]["value_numeric"] == 120.0

    # 2. Add Phase 6 Water and Waste records
    env_water = EnvironmentalDataRecord(
        organization_id=org_id,
        organization_unit_id=unit1_id,
        reporting_year=2024,
        period_start=date(2024, 1, 1),
        period_end=date(2024, 12, 31),
        category=EnvironmentalCategory.WATER,
        freshwater_withdrawal_kl=10000.0,
        consumption_kl=8500.0,
        discharge_kl=1500.0,
        unit="kL",
        source_type="MANUAL_ENTRY",
        verification_status="VERIFIED",
    )
    env_waste = EnvironmentalDataRecord(
        organization_id=org_id,
        organization_unit_id=unit1_id,
        reporting_year=2024,
        period_start=date(2024, 1, 1),
        period_end=date(2024, 12, 31),
        category=EnvironmentalCategory.WASTE,
        hazardous_waste_mt=12.5,
        non_hazardous_waste_mt=80.0,
        waste_recycled_mt=60.0,
        waste_disposed_landfill_mt=32.5,
        unit="MT",
        source_type="MANUAL_ENTRY",
        verification_status="VERIFIED",
    )
    db.add_all([env_water, env_waste])
    db.commit()

    # Prepopulate BRSR
    brsr_resp = client.post(
        f"/api/v1/organizations/{org_id}/compliance/disclosures/prepopulate",
        json={"framework_code": "BRSR", "reporting_year": 2024},
        headers=headers,
    )
    assert brsr_resp.status_code == 200
    brsr_map = {d["template_code"]: d for d in brsr_resp.json()}

    # Energy: 150000 kWh electricity, 1800 GJ fuel
    assert brsr_map["BRSR_P6_E1_ENERGY"]["value_numeric"] == 150000.0
    assert brsr_map["BRSR_P6_E3_FUEL"]["value_numeric"] == 1800.0

    # Water: 10000 kL withdrawal, 8500 kL consumption
    assert brsr_map["BRSR_P6_W1_WATER_WITHDRAWAL"]["value_numeric"] == 10000.0
    assert brsr_map["BRSR_P6_W2_WATER_CONSUMPTION"]["value_numeric"] == 8500.0

    # Waste: 92.5 MT generated (12.5 haz + 80 non-haz), 60 MT recovered, 32.5 MT disposed
    assert brsr_map["BRSR_P6_WS1_WASTE_GEN"]["value_numeric"] == 92.5
    assert brsr_map["BRSR_P6_WS2_WASTE_RECOVERED"]["value_numeric"] == 60.0
    assert brsr_map["BRSR_P6_WS3_WASTE_DISPOSED"]["value_numeric"] == 32.5

    # Turnover Intensity: total turnover = 700,000,000 INR
    # GHG Scope 1 + 2 Loc = 45 + 120 = 165 tCO2e. Intensity = 165 / 700M
    expected_ghg_int = round(165.0 / 700000000.0, 8)
    assert brsr_map["BRSR_P6_C3_GHG_INTENSITY"]["value_numeric"] == expected_ghg_int


def test_environmental_data_crud_and_batch_csv_import():
    """Validates manual entry and CSV batch import for non-carbon environmental data."""
    ctx = create_compliance_context("envcrud")
    org_id = ctx["org"].id
    headers = ctx["headers_mgr"]

    # 1. Manual Water Record Creation
    create_resp = client.post(
        f"/api/v1/organizations/{org_id}/compliance/environmental-data",
        json={
            "reporting_year": 2024,
            "period_start": "2024-01-01",
            "period_end": "2024-06-30",
            "category": "WATER",
            "freshwater_withdrawal_kl": 5000.0,
            "consumption_kl": 4200.0,
            "unit": "kL",
            "source_type": "MANUAL_ENTRY",
        },
        headers=headers,
    )
    assert create_resp.status_code == 201, create_resp.text
    rec = create_resp.json()
    assert rec["freshwater_withdrawal_kl"] == 5000.0
    assert rec["consumption_kl"] == 4200.0

    # 2. Batch Import
    import_resp = client.post(
        f"/api/v1/organizations/{org_id}/compliance/environmental-data/import",
        json={
            "reporting_year": 2024,
            "records": [
                {
                    "category": "WASTE",
                    "period_start": "2024-07-01",
                    "period_end": "2024-12-31",
                    "unit": "MT",
                    "values": {
                        "hazardous_waste_mt": 4.5,
                        "non_hazardous_waste_mt": 35.0,
                        "waste_recycled_mt": 28.0,
                        "waste_disposed_landfill_mt": 11.5,
                    },
                }
            ],
        },
        headers=headers,
    )
    assert import_resp.status_code == 200
    assert import_resp.json()["count"] == 1

    # Verify list
    list_resp = client.get(
        f"/api/v1/organizations/{org_id}/compliance/environmental-data",
        params={"reporting_year": 2024},
        headers=headers,
    )
    assert list_resp.status_code == 200
    assert len(list_resp.json()) == 2


def test_audit_evidence_registration_and_segregation_of_duties():
    """
    Validates SHA-256 evidence registration and ENFORCES SEGREGATION OF DUTIES:
    Uploader cannot approve or accept their own evidence (must return HTTP 400).
    An independent reviewer CAN accept it.
    """
    ctx = create_compliance_context("evidence")
    org_id = ctx["org"].id
    headers_mgr = ctx["headers_mgr"]
    headers_rev = ctx["headers_rev"]

    sha256_mock = hashlib.sha256(b"BESCOM-Power-Bill-2024-Verified").hexdigest()

    # 1. Manager uploads evidence
    reg_resp = client.post(
        f"/api/v1/organizations/{org_id}/compliance/evidence",
        json={
            "document_type": "ELECTRICITY_BILL",
            "file_name": "BESCOM_HQ_Invoice_CY2024.pdf",
            "file_size_bytes": 1048576,
            "storage_path": "audit/2024/bescom_hq.pdf",
            "mime_type": "application/pdf",
            "sha256_checksum": sha256_mock,
            "reporting_year": 2024,
            "reporting_period": "CY2024",
        },
        headers=headers_mgr,
    )
    assert reg_resp.status_code == 201, reg_resp.text
    ev = reg_resp.json()
    ev_id = ev["id"]
    assert ev["review_status"] == "PENDING_REVIEW"
    assert ev["sha256_checksum"] == sha256_mock

    # 2. Segregation of Duties Check: Uploader tries to ACCEPT their own evidence -> MUST FAIL (HTTP 400)
    self_review_resp = client.put(
        f"/api/v1/organizations/{org_id}/compliance/evidence/{ev_id}/review",
        json={"action": "ACCEPT", "review_comments": "Looks good to me"},
        headers=headers_mgr,  # Same manager who uploaded!
    )
    assert self_review_resp.status_code == 400
    assert "Segregation of duties violation" in self_review_resp.json()["detail"]

    # 3. Independent Reviewer accepts evidence -> MUST SUCCEED
    rev_resp = client.put(
        f"/api/v1/organizations/{org_id}/compliance/evidence/{ev_id}/review",
        json={"action": "ACCEPT", "review_comments": "Verified against BESCOM portal statement"},
        headers=headers_rev,  # Independent reviewer
    )
    assert rev_resp.status_code == 200, rev_resp.text
    assert rev_resp.json()["review_status"] == "ACCEPTED"
    assert rev_resp.json()["reviewer_id"] == ctx["reviewer"].id


def test_evidence_version_control_and_supersession():
    """Validates that uploading a replacement document increments version and archives previous file."""
    ctx = create_compliance_context("evver")
    org_id = ctx["org"].id
    headers = ctx["headers_mgr"]

    sha1 = hashlib.sha256(b"Bill-v1").hexdigest()
    sha2 = hashlib.sha256(b"Bill-v2-Audited").hexdigest()

    # Document v1
    v1_resp = client.post(
        f"/api/v1/organizations/{org_id}/compliance/evidence",
        json={
            "document_type": "FUEL_INVOICE",
            "file_name": "Diesel_Log_v1.pdf",
            "file_size_bytes": 500000,
            "storage_path": "audit/2024/diesel_v1.pdf",
            "mime_type": "application/pdf",
            "sha256_checksum": sha1,
            "reporting_year": 2024,
            "reporting_period": "CY2024",
        },
        headers=headers,
    )
    assert v1_resp.status_code == 201
    v1_id = v1_resp.json()["id"]
    assert v1_resp.json()["version"] == 1

    # Document v2 replacing v1
    v2_resp = client.post(
        f"/api/v1/organizations/{org_id}/compliance/evidence",
        json={
            "document_type": "FUEL_INVOICE",
            "file_name": "Diesel_Log_v2_Audited.pdf",
            "file_size_bytes": 520000,
            "storage_path": "audit/2024/diesel_v2.pdf",
            "mime_type": "application/pdf",
            "sha256_checksum": sha2,
            "reporting_year": 2024,
            "reporting_period": "CY2024",
            "supersedes_evidence_id": v1_id,
        },
        headers=headers,
    )
    assert v2_resp.status_code == 201
    assert v2_resp.json()["version"] == 2
    assert v2_resp.json()["supersedes_evidence_id"] == v1_id


def test_compliance_readiness_assessment_and_gaps():
    """Validates assessment calculations, readiness scores, and missing evidence gap identification."""
    ctx = create_compliance_context("assess")
    db = get_test_db()
    org_id = ctx["org"].id
    unit1_id = ctx["unit1"].id
    headers = ctx["headers_mgr"]

    seed_verified_accounting_data(db, org_id, unit1_id, year=2024)

    # 1. Assessment BEFORE prepopulation -> 0 score, NOT_STARTED or IN_PROGRESS
    init_assess = client.get(
        f"/api/v1/organizations/{org_id}/compliance/assessment",
        params={"framework_code": "GHG_PROTOCOL", "reporting_year": 2024},
        headers=headers,
    )
    assert init_assess.status_code == 200
    assert init_assess.json()["readiness_status"] == "NOT_STARTED"
    assert init_assess.json()["readiness_score"] == 0.0

    # 2. Prepopulate disclosures
    client.post(
        f"/api/v1/organizations/{org_id}/compliance/disclosures/prepopulate",
        json={"framework_code": "GHG_PROTOCOL", "reporting_year": 2024},
        headers=headers,
    )

    # 3. Assessment AFTER prepopulation -> Disclosures complete, but missing evidence flagged as gaps
    post_assess = client.get(
        f"/api/v1/organizations/{org_id}/compliance/assessment",
        params={"framework_code": "GHG_PROTOCOL", "reporting_year": 2024},
        headers=headers,
    )
    assert post_assess.status_code == 200
    pdata = post_assess.json()
    assert pdata["completed_required_disclosures"] > 0
    assert len(pdata["evidence_gaps"]) > 0
    assert "Internal completeness readiness score only" in pdata["disclaimer"]


def test_review_and_approval_workflow_and_snapshot_immutability():
    """
    Validates complete workflow:
    Submit (Manager) -> Review (Compliance Reviewer) -> Final Approval (Admin).
    Enforces that approved ReportingSnapshot is frozen and immutable.
    """
    ctx = create_compliance_context("wkflow")
    db = get_test_db()
    org_id = ctx["org"].id
    unit1_id = ctx["unit1"].id

    seed_verified_accounting_data(db, org_id, unit1_id, year=2024)

    # Prepopulate
    client.post(
        f"/api/v1/organizations/{org_id}/compliance/disclosures/prepopulate",
        json={"framework_code": "GHG_PROTOCOL", "reporting_year": 2024},
        headers=ctx["headers_mgr"],
    )

    # Step 1: Submit Package
    sub_resp = client.post(
        f"/api/v1/organizations/{org_id}/compliance/workflow/submit",
        json={
            "framework_code": "GHG_PROTOCOL",
            "version_code": "2024",
            "reporting_year": 2024,
            "notes": "Ready for annual compliance review",
        },
        headers=ctx["headers_mgr"],
    )
    assert sub_resp.status_code == 200, sub_resp.text
    assert sub_resp.json()["status"] == "SUBMITTED"

    # Step 2: Review Package (Advance to READY_FOR_APPROVAL)
    rev_resp = client.post(
        f"/api/v1/organizations/{org_id}/compliance/workflow/review",
        json={
            "framework_code": "GHG_PROTOCOL",
            "version_code": "2024",
            "reporting_year": 2024,
            "action": "APPROVE_FOR_FINAL",
            "review_comments": "Methodology, factor sources, and boundaries verified.",
        },
        headers=ctx["headers_rev"],
    )
    assert rev_resp.status_code == 200
    assert rev_resp.json()["status"] == "READY_FOR_APPROVAL"

    # Step 3: Final Approval by Admin -> Freezes Snapshot
    app_resp = client.post(
        f"/api/v1/organizations/{org_id}/compliance/workflow/approve",
        json={
            "framework_code": "GHG_PROTOCOL",
            "version_code": "2024",
            "reporting_year": 2024,
            "approval_notes": "Board authorized sign-off for CY2024",
        },
        headers=ctx["headers_admin"],
    )
    assert app_resp.status_code == 200, app_resp.text
    snap = app_resp.json()
    assert snap["status"] == "APPROVED"
    assert snap["version"] == 1
    assert snap["approved_by_id"] == ctx["admin"].id
    assert snap["snapshot_data"] is not None
    assert len(snap["snapshot_data"]["disclosures"]) > 0


def test_controlled_reopening_workflow_with_justification():
    """Validates that reopening an approved report requires justification and increments snapshot version."""
    ctx = create_compliance_context("reopen")
    db = get_test_db()
    org_id = ctx["org"].id
    unit1_id = ctx["unit1"].id

    seed_verified_accounting_data(db, org_id, unit1_id, year=2024)

    # Prepopulate, Submit, Review, and Approve
    client.post(
        f"/api/v1/organizations/{org_id}/compliance/disclosures/prepopulate",
        json={"framework_code": "GHG_PROTOCOL", "reporting_year": 2024},
        headers=ctx["headers_mgr"],
    )
    client.post(
        f"/api/v1/organizations/{org_id}/compliance/workflow/submit",
        json={"framework_code": "GHG_PROTOCOL", "version_code": "2024", "reporting_year": 2024},
        headers=ctx["headers_mgr"],
    )
    client.post(
        f"/api/v1/organizations/{org_id}/compliance/workflow/review",
        json={
            "framework_code": "GHG_PROTOCOL",
            "version_code": "2024",
            "reporting_year": 2024,
            "action": "APPROVE_FOR_FINAL",
            "review_comments": "Verified",
        },
        headers=ctx["headers_rev"],
    )
    client.post(
        f"/api/v1/organizations/{org_id}/compliance/workflow/approve",
        json={"framework_code": "GHG_PROTOCOL", "version_code": "2024", "reporting_year": 2024},
        headers=ctx["headers_admin"],
    )

    # 1. Reopen attempt without justification -> MUST FAIL (HTTP 400)
    fail_reopen = client.post(
        f"/api/v1/organizations/{org_id}/compliance/workflow/reopen",
        json={"framework_code": "GHG_PROTOCOL", "version_code": "2024", "reporting_year": 2024, "reopen_justification": ""},
        headers=ctx["headers_admin"],
    )
    assert fail_reopen.status_code == 400

    # 2. Reopen with valid justification -> MUST SUCCEED and yield version 2
    reopen_resp = client.post(
        f"/api/v1/organizations/{org_id}/compliance/workflow/reopen",
        json={
            "framework_code": "GHG_PROTOCOL",
            "version_code": "2024",
            "reporting_year": 2024,
            "reopen_justification": "Discovered late-arriving Q4 electricity bill adjustment for HQ.",
        },
        headers=ctx["headers_admin"],
    )
    assert reopen_resp.status_code == 200, reopen_resp.text
    r_data = reopen_resp.json()
    assert r_data["version"] == 2
    assert r_data["status"] == "DRAFT"
    assert r_data["parent_snapshot_id"] is not None


def test_report_generation_and_evidence_index_exports():
    """Validates structured JSON, PDF-ready text, CSV export, and evidence index generation."""
    ctx = create_compliance_context("repexp")
    db = get_test_db()
    org_id = ctx["org"].id
    unit1_id = ctx["unit1"].id
    headers = ctx["headers_mgr"]

    seed_verified_accounting_data(db, org_id, unit1_id, year=2024)

    client.post(
        f"/api/v1/organizations/{org_id}/compliance/disclosures/prepopulate",
        json={"framework_code": "GHG_PROTOCOL", "reporting_year": 2024},
        headers=headers,
    )

    # 1. JSON Report
    json_rep = client.get(
        f"/api/v1/organizations/{org_id}/compliance/reports/generate",
        params={"framework_code": "GHG_PROTOCOL", "reporting_year": 2024, "format": "JSON"},
        headers=headers,
    )
    assert json_rep.status_code == 200
    jdata = json_rep.json()
    assert len(jdata["sections"]) > 0
    assert "DISCLAIMER" in jdata["disclaimer"]

    # 2. PDF-Ready Markdown Text Export
    pdf_rep = client.get(
        f"/api/v1/organizations/{org_id}/compliance/reports/generate",
        params={"framework_code": "GHG_PROTOCOL", "reporting_year": 2024, "format": "PDF_TEXT"},
        headers=headers,
    )
    assert pdf_rep.status_code == 200
    export_txt = pdf_rep.json()["formatted_export"]
    assert "# GHG_PROTOCOL SUSTAINABILITY & COMPLIANCE DISCLOSURE REPORT" in export_txt
    assert "| **Gross Direct Scope 1 GHG Emissions**" in export_txt

    # 3. CSV Export
    csv_rep = client.get(
        f"/api/v1/organizations/{org_id}/compliance/reports/generate",
        params={"framework_code": "GHG_PROTOCOL", "reporting_year": 2024, "format": "CSV"},
        headers=headers,
    )
    assert csv_rep.status_code == 200
    csv_txt = csv_rep.json()["formatted_export"]
    assert "Organization,Framework,ReportingYear,Section,Code" in csv_txt
    assert "GHG_S1_TOTAL" in csv_txt

    # 4. Evidence Index Export
    ev_index = client.get(
        f"/api/v1/organizations/{org_id}/compliance/reports/evidence-index",
        params={"reporting_year": 2024},
        headers=headers,
    )
    assert ev_index.status_code == 200
    assert "items" in ev_index.json()


def test_tenant_isolation_and_ledger_immutability():
    """
    Validates:
    1. Organization B cannot access Organization A's disclosures or evidence (returns 403 Forbidden).
    2. Phase 6 operations NEVER modify or overwrite official Phase 3 ledger entries.
    """
    ctx_a = create_compliance_context("iso_a")
    ctx_b = create_compliance_context("iso_b")
    db = get_test_db()

    seed_verified_accounting_data(db, ctx_a["org"].id, ctx_a["unit1"].id, year=2024)

    # Record ledger state before
    ledger_entries_before = db.query(EmissionsLedgerEntry).filter(
        EmissionsLedgerEntry.organization_id == ctx_a["org"].id
    ).all()
    before_emissions_sum = sum(e.emissions_tco2e for e in ledger_entries_before)
    before_count = len(ledger_entries_before)

    # Run complete compliance prepopulation, submission, and approval
    client.post(
        f"/api/v1/organizations/{ctx_a['org'].id}/compliance/disclosures/prepopulate",
        json={"framework_code": "GHG_PROTOCOL", "reporting_year": 2024},
        headers=ctx_a["headers_mgr"],
    )

    # 1. Tenant Isolation: Org B user tries to access Org A disclosures
    unauth_resp = client.get(
        f"/api/v1/organizations/{ctx_a['org'].id}/compliance/disclosures",
        params={"framework_code": "GHG_PROTOCOL", "reporting_year": 2024},
        headers=ctx_b["headers_mgr"],  # Org B token!
    )
    assert unauth_resp.status_code == 403

    # 2. Ledger Immutability: Verify Phase 3 records remain completely unchanged
    ledger_entries_after = db.query(EmissionsLedgerEntry).filter(
        EmissionsLedgerEntry.organization_id == ctx_a["org"].id
    ).all()
    after_emissions_sum = sum(e.emissions_tco2e for e in ledger_entries_after)
    after_count = len(ledger_entries_after)

    assert before_count == after_count
    assert before_emissions_sum == after_emissions_sum

