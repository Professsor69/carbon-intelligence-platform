import time
import uuid
import pytest
from fastapi.testclient import TestClient
import app.models
from app.core.database import Base, engine
from main import app

Base.metadata.create_all(bind=engine)

client = TestClient(app)


def _create_enterprise_user(prefix: str = "cso", seed_data: bool = False):
    uid = str(uuid.uuid4())[:8]
    email = f"{prefix}_{uid}@greentech-corp.com"
    payload = {
        "full_name": "Sustainability Officer",
        "work_email": email,
        "password": "Password123!",
        "confirm_password": "Password123!",
        "organization_name": f"Acme Corp {uid}",
        "industry": "Manufacturing & Technology",
        "country": "Germany",
    }
    res = client.post("/api/v1/auth/register/enterprise", json=payload)
    assert res.status_code == 201
    data = res.json()
    token = data["access_token"]
    if seed_data and data["user"]["memberships"]:
        from app.core.database import SessionLocal
        from app.services.hotspot_service import seed_sample_enterprise_hotspots
        db = SessionLocal()
        try:
            seed_sample_enterprise_hotspots(db, organization_id=data["user"]["memberships"][0]["organization_id"])
        finally:
            db.close()
    return token, data["user"]["id"]


def test_us03_hotspot_analysis_default_benchmark():
    """
    US-03 Baseline Verification:
    Given a Sustainability Officer viewing the Enterprise Hotspot Analysis,
    When the analysis is executed,
    Then it returns ranked departments, highlights the Top 3 hotspots (AC-01),
    and executes well under the 5-second requirement.
    """
    token, _ = _create_enterprise_user("cso_baseline", seed_data=True)
    headers = {"Authorization": f"Bearer {token}"}

    start = time.perf_counter()
    res = client.get("/api/v1/enterprise/hotspots/analysis", headers=headers)
    elapsed = time.perf_counter() - start

    assert res.status_code == 200
    data = res.json()

    # Performance requirement: Must complete well within 5 seconds
    assert elapsed < 5.0
    assert data["analysis_execution_time_ms"] < 5000.0

    assert data["has_data"] is True
    assert data["total_departments_analyzed"] >= 3
    assert len(data["top_3_hotspots"]) == 3

    # AC-01: Highlights top 3 departments
    h1 = data["top_3_hotspots"][0]
    h2 = data["top_3_hotspots"][1]
    h3 = data["top_3_hotspots"][2]

    assert h1["rank"] == 1
    assert h1["is_top_3_hotspot"] is True
    assert "Top 1" in h1["hotspot_badge"]
    assert h1["total_emissions_tco2e"] >= h2["total_emissions_tco2e"]

    assert h2["rank"] == 2
    assert h2["is_top_3_hotspot"] is True
    assert "Top 2" in h2["hotspot_badge"]
    assert h2["total_emissions_tco2e"] >= h3["total_emissions_tco2e"]

    assert h3["rank"] == 3
    assert h3["is_top_3_hotspot"] is True
    assert "Top 3" in h3["hotspot_badge"]


def test_us03_ac02_activity_drilldown():
    """
    AC-02: Detailed Activity Drill-Down:
    Given that hotspot analysis is complete,
    When drilling down into a specific hotspot,
    Then the exact activities contributing to that high emission level are returned,
    including activity name, category, scope, and recommended reduction actions.
    """
    token, _ = _create_enterprise_user("cso_drilldown", seed_data=True)
    headers = {"Authorization": f"Bearer {token}"}

    res = client.get("/api/v1/enterprise/hotspots/analysis", headers=headers)
    assert res.status_code == 200
    top_hotspot = res.json()["top_3_hotspots"][0]

    breakdown = top_hotspot["activities_breakdown"]
    assert len(breakdown) > 0

    first_act = breakdown[0]
    assert "activity_name" in first_act
    assert "emissions_tco2e" in first_act
    assert "percentage_of_department" in first_act
    assert "recommended_action" in first_act
    assert first_act["emissions_tco2e"] > 0
    assert first_act["percentage_of_department"] > 0


def test_us03_csv_upload_and_ranking():
    """
    Functional Requirements:
    - Support CSV uploads of operational data across departments
    - Rank departments by emission volume
    - Highlight the top 3 emission hotspots
    """
    token, _ = _create_enterprise_user("cso_upload")
    headers = {"Authorization": f"Bearer {token}"}

    # CSV with 5 custom departments
    csv_payload = (
        "department,activity_name,category,scope,emissions_tco2e\n"
        "Foundry & Casting,Electric Arc Furnace,Heavy Metallurgy,Scope 1,8500.0\n"
        "Foundry & Casting,Scrap Metal Melting,Stationary Combustion,Scope 1,3200.0\n"
        "Cold Chain Warehousing,Ammonia Chillers,Refrigeration,Scope 2,4100.0\n"
        "Chemical Synthesis,Reaction Distillation,Chemicals,Scope 1,6300.0\n"
        "Administrative HQ,Office Lighting,Electricity,Scope 2,250.0\n"
        "Field Tech Service,Light Van Fleet,Transportation,Scope 1,1200.0\n"
    )

    upload_res = client.post(
        "/api/v1/enterprise/hotspots/upload-csv",
        data={"raw_csv": csv_payload, "period": "2026-Q3"},
        headers=headers,
    )
    assert upload_res.status_code == 200
    upload_data = upload_res.json()
    assert upload_data["records_uploaded"] == 6
    assert upload_data["departments_count"] == 5

    # Run analysis on uploaded data
    analysis_res = client.get("/api/v1/enterprise/hotspots/analysis", headers=headers)
    assert analysis_res.status_code == 200
    data = analysis_res.json()

    assert data["total_departments_analyzed"] == 5

    # Verify Ranking:
    # 1. Foundry & Casting: 8500 + 3200 = 11700
    # 2. Chemical Synthesis: 6300
    # 3. Cold Chain Warehousing: 4100
    # 4. Field Tech Service: 1200
    # 5. Administrative HQ: 250
    ranked = data["all_departments_ranked"]
    assert ranked[0]["department"] == "Foundry & Casting"
    assert ranked[0]["total_emissions_tco2e"] == 11700.0
    assert ranked[0]["rank"] == 1
    assert ranked[0]["is_top_3_hotspot"] is True

    assert ranked[1]["department"] == "Chemical Synthesis"
    assert ranked[1]["total_emissions_tco2e"] == 6300.0
    assert ranked[1]["rank"] == 2
    assert ranked[1]["is_top_3_hotspot"] is True

    assert ranked[2]["department"] == "Cold Chain Warehousing"
    assert ranked[2]["total_emissions_tco2e"] == 4100.0
    assert ranked[2]["rank"] == 3
    assert ranked[2]["is_top_3_hotspot"] is True

    assert ranked[3]["department"] == "Field Tech Service"
    assert ranked[3]["is_top_3_hotspot"] is False

    assert ranked[4]["department"] == "Administrative HQ"
    assert ranked[4]["is_top_3_hotspot"] is False


def test_us03_scale_50_departments_under_5_seconds():
    """
    Performance Requirement:
    Complete analysis within 5 seconds for up to 50 departments.
    """
    token, _ = _create_enterprise_user("cso_perf")
    headers = {"Authorization": f"Bearer {token}"}

    # Generate 50 departments with 2 activities each = 100 records
    lines = ["department,activity_name,category,scope,emissions_tco2e"]
    for i in range(1, 51):
        lines.append(f"Department {i:02d},Primary Operational Activity,Combustion,Scope 1,{5000 - (i * 80)}.0")
        lines.append(f"Department {i:02d},Facility Electricity,Power,Scope 2,{1000 - (i * 15)}.0")
    csv_50_depts = "\n".join(lines)

    # 1. Upload 50 departments
    upload_res = client.post(
        "/api/v1/enterprise/hotspots/upload-csv",
        data={"raw_csv": csv_50_depts, "period": "2026"},
        headers=headers,
    )
    assert upload_res.status_code == 200
    assert upload_res.json()["departments_count"] == 50

    # 2. Benchmark analysis run time
    t0 = time.perf_counter()
    analysis_res = client.get("/api/v1/enterprise/hotspots/analysis", headers=headers)
    t1 = time.perf_counter()

    duration = t1 - t0
    assert duration < 5.0  # Must be under 5 seconds (typically < 0.1s)
    assert analysis_res.status_code == 200

    data = analysis_res.json()
    assert data["total_departments_analyzed"] == 50
    assert len(data["top_3_hotspots"]) == 3
    assert data["top_3_hotspots"][0]["department"] == "Department 01"
    assert data["top_3_hotspots"][1]["department"] == "Department 02"
    assert data["top_3_hotspots"][2]["department"] == "Department 03"


def test_us03_csv_template_download():
    """Verify downloadable CSV template endpoint for sustainability officers."""
    res = client.get("/api/v1/enterprise/hotspots/template")
    assert res.status_code == 200
    assert "text/csv" in res.headers["content-type"]
    assert "department,facility,activity_name" in res.text
