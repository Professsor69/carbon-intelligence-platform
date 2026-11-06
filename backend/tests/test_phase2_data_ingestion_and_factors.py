import io
import uuid
import zipfile
import pytest
from fastapi.testclient import TestClient

from main import app

client = TestClient(app)


def create_test_enterprise_context(prefix="corp"):
    """Creates a real registered enterprise user and organization via auth endpoints."""
    uid = str(uuid.uuid4())[:8]
    email = f"{prefix}_{uid}@enterprise.com"
    payload = {
        "full_name": f"Enterprise Admin {uid}",
        "work_email": email,
        "phone": "+14155550100",
        "password": "StrongPassword123!",
        "confirm_password": "StrongPassword123!",
        "organization_name": f"Enterprise Corp {uid}",
        "website": f"https://corp-{uid}.com",
        "industry": "Clean Tech",
        "country": "India",
        "organization_size": "250-500",
        "sustainability_objectives": "Net Zero 2030",
        "carbon_accounting_needs": "Scope 1, 2, 3",
        "reporting_frameworks": "GHG Protocol",
        "workspace_name": "Headquarters",
        "invite_emails": [],
    }
    res = client.post("/api/v1/auth/register/enterprise", json=payload)
    assert res.status_code == 201, res.text
    data = res.json()
    token = data["access_token"]
    org_id = data["user"]["memberships"][0]["organization_id"]
    headers = {"Authorization": f"Bearer {token}"}

    # Create an initial organization unit (Location / Facility)
    unit_res = client.post(
        f"/api/v1/organizations/{org_id}/units",
        json={"name": "Primary Production Site", "unit_type": "LOCATION"},
        headers=headers,
    )
    unit_id = unit_res.json()["id"] if unit_res.status_code == 201 else None

    return {
        "email": email,
        "token": token,
        "headers": headers,
        "org_id": org_id,
        "user_id": data["user"]["id"],
        "unit_id": unit_id,
    }


def generate_test_xlsx_bytes() -> bytes:
    """Creates a minimal in-memory .xlsx file using standard library zipfile and XML."""
    buffer = io.BytesIO()
    with zipfile.ZipFile(buffer, "w", zipfile.ZIP_DEFLATED) as zf:
        zf.writestr("[Content_Types].xml", """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
    <Default Extension="xml" ContentType="application/xml"/>
    <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
    <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
    <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
    <Override PartName="/xl/sharedStrings.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sharedStrings+xml"/>
</Types>""")

        zf.writestr("_rels/.rels", """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
    <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>""")

        zf.writestr("xl/_rels/workbook.xml.rels", """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
    <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
    <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/sharedStrings" Target="sharedStrings.xml"/>
</Relationships>""")

        zf.writestr("xl/workbook.xml", """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
    <sheets>
        <sheet name="Sheet1" sheetId="1" r:id="rId1"/>
    </sheets>
</workbook>""")

        strings = [
            "Activity Date", "Category", "Quantity", "Unit", "Supplier",
            "2026-03-01", "ELECTRICITY", "kWh", "Tata Power",
            "2026-03-02", "STATIONARY_FUEL", "liters", "Bharat Petroleum"
        ]
        si_elements = "".join([f"<si><t>{s}</t></si>" for s in strings])
        zf.writestr("xl/sharedStrings.xml", f"""<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<sst xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" count="{len(strings)}" uniqueCount="{len(strings)}">
    {si_elements}
</sst>""")

        zf.writestr("xl/worksheets/sheet1.xml", """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
    <sheetData>
        <row r="1">
            <c r="A1" t="s"><v>0</v></c>
            <c r="B1" t="s"><v>1</v></c>
            <c r="C1" t="s"><v>2</v></c>
            <c r="D1" t="s"><v>3</v></c>
            <c r="E1" t="s"><v>4</v></c>
        </row>
        <row r="2">
            <c r="A2" t="s"><v>5</v></c>
            <c r="B2" t="s"><v>6</v></c>
            <c r="C2"><v>1500</v></c>
            <c r="D2" t="s"><v>7</v></c>
            <c r="E2" t="s"><v>8</v></c>
        </row>
        <row r="3">
            <c r="A3" t="s"><v>9</v></c>
            <c r="B3" t="s"><v>10</v></c>
            <c r="C3"><v>200</v></c>
            <c r="D3" t="s"><v>11</v></c>
            <c r="E3" t="s"><v>12</v></c>
        </row>
    </sheetData>
</worksheet>""")

    buffer.seek(0)
    return buffer.getvalue()


def test_manual_activity_creation_and_normalization():
    ctx = create_test_enterprise_context("manual")
    org_id = ctx["org_id"]
    headers = ctx["headers"]

    payload = {
        "category": "ELECTRICITY",
        "activity_date": "2026-10-15",
        "quantity": 5.5,
        "unit": "MWh",
        "unit_id": ctx["unit_id"],
        "source_supplier": "National Grid",
        "notes": "Plant monthly consumption",
    }
    response = client.post(
        f"/api/v1/organizations/{org_id}/activities",
        json=payload,
        headers=headers,
    )
    assert response.status_code == 201, response.text
    data = response.json()
    assert data["category"] == "ELECTRICITY"
    assert data["quantity"] == 5.5
    assert data["unit"] == "MWh"
    # Unit converter should normalize 5.5 MWh into 5500.0 kWh
    assert data["normalized_quantity"] == 5500.0
    assert data["normalized_unit"] == "kWh"
    assert data["organization_id"] == org_id


def test_csv_upload_mapping_and_validation():
    ctx = create_test_enterprise_context("csv")
    org_id = ctx["org_id"]
    headers = ctx["headers"]

    csv_content = """Date,Type,Volume,Units,Vendor
2026-02-10,electricity,1200,kWh,Green Energy Ltd
2026-02-11,fuel,-50,gallons,City Gas
2026-02-12,invalid_cat,300,kg,Unknown Vendor
2026-02-13,diesel,100,liters,Shell
"""
    files = {"file": ("activity_data.csv", csv_content.encode("utf-8"), "text/csv")}
    upload_res = client.post(
        f"/api/v1/organizations/{org_id}/ingestion/upload",
        files=files,
        headers=headers,
    )
    assert upload_res.status_code == 201, upload_res.text
    upload_data = upload_res.json()
    batch_id = upload_data["batch_id"]
    assert upload_data["total_rows"] == 4
    assert "Date" in upload_data["headers"]

    # Validate with explicit column mappings
    mapping_payload = {
        "mapping": {
            "activity_date": "Date",
            "category": "Type",
            "quantity": "Volume",
            "unit": "Units",
            "source_supplier": "Vendor",
        },
        "unit_id": ctx["unit_id"],
    }
    val_res = client.post(
        f"/api/v1/organizations/{org_id}/ingestion/{batch_id}/validate",
        json=mapping_payload,
        headers=headers,
    )
    assert val_res.status_code == 200, val_res.text
    val_data = val_res.json()
    summary = val_data["summary"]
    assert summary["total_rows"] == 4
    assert summary["valid_rows_count"] == 2  # rows 1 and 4 are valid
    assert summary["error_rows_count"] == 2  # row 2 has negative qty, row 3 has invalid category
    assert len(val_data["errors"]) >= 2


def test_xlsx_upload_and_atomic_commit():
    ctx = create_test_enterprise_context("xlsx")
    org_id = ctx["org_id"]
    headers = ctx["headers"]

    xlsx_bytes = generate_test_xlsx_bytes()
    files = {"file": ("monthly_ops.xlsx", xlsx_bytes, "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")}
    upload_res = client.post(
        f"/api/v1/organizations/{org_id}/ingestion/upload",
        files=files,
        headers=headers,
    )
    assert upload_res.status_code == 201, upload_res.text
    batch_id = upload_res.json()["batch_id"]

    # Validate batch
    mapping_payload = {
        "mapping": {
            "activity_date": "Activity Date",
            "category": "Category",
            "quantity": "Quantity",
            "unit": "Unit",
            "source_supplier": "Supplier",
        }
    }
    val_res = client.post(
        f"/api/v1/organizations/{org_id}/ingestion/{batch_id}/validate",
        json=mapping_payload,
        headers=headers,
    )
    assert val_res.status_code == 200, val_res.text
    assert val_res.json()["summary"]["valid_rows_count"] == 2

    # Commit batch
    commit_res = client.post(
        f"/api/v1/organizations/{org_id}/ingestion/{batch_id}/commit",
        json={"unit_id": ctx["unit_id"]},
        headers=headers,
    )
    assert commit_res.status_code == 200, commit_res.text
    assert commit_res.json()["committed_records_count"] == 2

    # Verify records in database
    list_res = client.get(
        f"/api/v1/organizations/{org_id}/activities",
        headers=headers,
    )
    assert list_res.status_code == 200
    records = list_res.json()
    assert len(records) == 2
    categories = {r["category"] for r in records}
    assert "ELECTRICITY" in categories
    assert "STATIONARY_FUEL" in categories


def test_duplicate_detection():
    ctx = create_test_enterprise_context("dupe")
    org_id = ctx["org_id"]
    headers = ctx["headers"]

    # 1. Pre-insert an existing activity record via API
    seed_res = client.post(
        f"/api/v1/organizations/{org_id}/activities",
        json={
            "category": "ELECTRICITY",
            "activity_date": "2026-04-01",
            "quantity": 500.0,
            "unit": "kWh",
            "source_supplier": "State Grid",
        },
        headers=headers,
    )
    assert seed_res.status_code == 201

    # 2. Upload CSV with duplicate row against DB and intra-batch duplicates
    csv_content = """Date,Category,Quantity,Unit,Supplier
2026-04-01,ELECTRICITY,500,kWh,State Grid
2026-04-05,ELECTRICITY,300,kWh,Solar Array
2026-04-05,ELECTRICITY,300,kWh,Solar Array
"""
    files = {"file": ("dup_test.csv", csv_content.encode("utf-8"), "text/csv")}
    upload_res = client.post(
        f"/api/v1/organizations/{org_id}/ingestion/upload",
        files=files,
        headers=headers,
    )
    batch_id = upload_res.json()["batch_id"]

    val_res = client.post(
        f"/api/v1/organizations/{org_id}/ingestion/{batch_id}/validate",
        json={
            "mapping": {
                "activity_date": "Date",
                "category": "Category",
                "quantity": "Quantity",
                "unit": "Unit",
                "source_supplier": "Supplier",
            }
        },
        headers=headers,
    )
    assert val_res.status_code == 200, val_res.text
    val_data = val_res.json()
    assert val_data["summary"]["duplicate_rows_count"] == 2


def test_import_cancellation():
    ctx = create_test_enterprise_context("canc")
    org_id = ctx["org_id"]
    headers = ctx["headers"]

    csv_content = "Date,Category,Quantity,Unit\n2026-01-01,ELECTRICITY,100,kWh\n"
    files = {"file": ("to_cancel.csv", csv_content.encode("utf-8"), "text/csv")}
    upload_res = client.post(
        f"/api/v1/organizations/{org_id}/ingestion/upload",
        files=files,
        headers=headers,
    )
    assert upload_res.status_code == 201
    batch_id = upload_res.json()["batch_id"]

    cancel_res = client.post(
        f"/api/v1/organizations/{org_id}/ingestion/{batch_id}/cancel",
        headers=headers,
    )
    assert cancel_res.status_code == 200
    assert cancel_res.json()["status"] == "CANCELLED"


def test_tenant_isolation_on_activities_and_ingestion():
    ctx_a = create_test_enterprise_context("tenantA")
    ctx_b = create_test_enterprise_context("tenantB")

    # User A creates manual activity in Org A
    res = client.post(
        f"/api/v1/organizations/{ctx_a['org_id']}/activities",
        json={"category": "ELECTRICITY", "activity_date": "2026-05-01", "quantity": 100.0, "unit": "kWh"},
        headers=ctx_a["headers"],
    )
    assert res.status_code == 201
    act_a_id = res.json()["id"]

    # User B tries to view or delete User A's activity
    forbidden_view = client.get(
        f"/api/v1/organizations/{ctx_a['org_id']}/activities/{act_a_id}",
        headers=ctx_b["headers"],
    )
    assert forbidden_view.status_code == 403

    forbidden_delete = client.delete(
        f"/api/v1/organizations/{ctx_a['org_id']}/activities/{act_a_id}",
        headers=ctx_b["headers"],
    )
    assert forbidden_delete.status_code == 403


def test_emission_factor_registry_and_versioning():
    ctx = create_test_enterprise_context("factors")
    org_id = ctx["org_id"]
    headers = ctx["headers"]

    # 1. Official Factors Seeding & Geographic Selection
    list_all = client.get("/api/v1/factors", headers=headers)
    assert list_all.status_code == 200
    factors = list_all.json()
    assert len(factors) >= 10  # CEA, DEFRA, EPA factors seeded

    # Query India CEA factors
    cea_res = client.get("/api/v1/factors?geography=IN", headers=headers)
    assert cea_res.status_code == 200
    cea_factors = cea_res.json()
    assert len(cea_factors) >= 1
    assert any("CEA" in f["source_organization"] for f in cea_factors)
    assert cea_factors[0]["factor"] == pytest.approx(0.716, rel=1e-2)

    # Query UK DEFRA factors
    defra_res = client.get("/api/v1/factors?source_org=DEFRA", headers=headers)
    assert defra_res.status_code == 200
    assert len(defra_res.json()) >= 4

    # Query US EPA eGRID factors
    epa_res = client.get("/api/v1/factors?source_org=EPA", headers=headers)
    assert epa_res.status_code == 200
    assert len(epa_res.json()) >= 3

    # 2. Custom Factor Creation
    custom_payload = {
        "name": "Supplier-Specific Rooftop Solar PPA",
        "category": "ELECTRICITY",
        "activity_type": "solar_ppa",
        "geography": "IN",
        "factor": 0.045,
        "unit": "kWh",
        "source": "Independent Auditor Verification Report 2026",
        "version": "1.0",
    }
    create_res = client.post(
        f"/api/v1/factors?org_id={org_id}",
        json=custom_payload,
        headers=headers,
    )
    assert create_res.status_code == 201, create_res.text
    custom_factor = create_res.json()
    assert custom_factor["factor"] == 0.045
    assert custom_factor["version"] == "1.0"

    # 3. Versioning the Custom Factor
    version_res = client.post(
        f"/api/v1/factors/{custom_factor['id']}/version?org_id={org_id}",
        json={"version": "2.0", "factor": 0.041, "effective_from": "2027-01-01"},
        headers=headers,
    )
    assert version_res.status_code == 201, version_res.text
    v2_factor = version_res.json()
    assert v2_factor["version"] == "2.0"
    assert v2_factor["factor"] == 0.041
    assert v2_factor["is_current_version"] is True

    # Verify old version marked is_current_version=False
    old_v1_res = client.get(
        f"/api/v1/factors/{custom_factor['id']}?org_id={org_id}",
        headers=headers,
    )
    assert old_v1_res.json()["is_current_version"] is False


def test_activity_verification_and_approval_workflow():
    """Verify approval, rejection, and bulk verification endpoints for activity records."""
    ctx = create_test_enterprise_context("approv")
    org_id = ctx["org_id"]
    headers = ctx["headers"]

    # 1. Create two activities with PENDING_REVIEW
    act1_res = client.post(
        f"/api/v1/organizations/{org_id}/activities",
        json={
            "category": "ELECTRICITY",
            "activity_date": "2026-05-01",
            "quantity": 1000.0,
            "unit": "kWh",
            "review_status": "PENDING_REVIEW",
        },
        headers=headers,
    )
    assert act1_res.status_code == 201
    act1_id = act1_res.json()["id"]
    assert act1_res.json()["review_status"] == "PENDING_REVIEW"

    act2_res = client.post(
        f"/api/v1/organizations/{org_id}/activities",
        json={
            "category": "ELECTRICITY",
            "activity_date": "2026-05-02",
            "quantity": 2000.0,
            "unit": "kWh",
            "review_status": "PENDING_REVIEW",
        },
        headers=headers,
    )
    assert act2_res.status_code == 201
    act2_id = act2_res.json()["id"]

    # 2. Individually approve / verify act1
    verify_res = client.post(
        f"/api/v1/organizations/{org_id}/activities/{act1_id}/verify",
        headers=headers,
    )
    assert verify_res.status_code == 200
    assert verify_res.json()["review_status"] == "VERIFIED"

    # 3. Individually reject act2
    reject_res = client.post(
        f"/api/v1/organizations/{org_id}/activities/{act2_id}/reject",
        headers=headers,
    )
    assert reject_res.status_code == 200
    assert reject_res.json()["review_status"] == "REJECTED"

    # 4. Create another pending activity and test verify-all
    act3_res = client.post(
        f"/api/v1/organizations/{org_id}/activities",
        json={
            "category": "ELECTRICITY",
            "activity_date": "2026-05-03",
            "quantity": 500.0,
            "unit": "kWh",
            "review_status": "PENDING_REVIEW",
        },
        headers=headers,
    )
    assert act3_res.status_code == 201

    verify_all_res = client.post(
        f"/api/v1/organizations/{org_id}/activities/verify-all",
        headers=headers,
    )
    assert verify_all_res.status_code == 200
    assert verify_all_res.json()["verified_count"] >= 1
