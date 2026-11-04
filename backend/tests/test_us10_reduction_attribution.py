import time
import uuid
import pytest
from datetime import date, timedelta
from fastapi.testclient import TestClient
from app.core.database import Base, engine, SessionLocal
from app.models.personal_activity import PersonalActivity
from main import app

Base.metadata.create_all(bind=engine)
client = TestClient(app)


def _create_personal_user(prefix: str = "attr_user"):
    uid = str(uuid.uuid4())[:8]
    email = f"{prefix}_{uid}@testpersonal.com"
    payload = {
        "first_name": "Test",
        "last_name": "User",
        "email": email,
        "password": "Password123!",
        "confirm_password": "Password123!",
    }
    res = client.post("/api/v1/auth/register/personal", json=payload)
    assert res.status_code == 201
    data = res.json()
    return data["access_token"], data["user"]["id"]


def test_us10_record_initiative_and_track_multiple():
    """
    AC-10-01, AC-10-04, FR-10-01, FR-10-02:
    Given a user making lifestyle changes,
    When creating multiple reduction initiatives,
    Then they are persistently stored and tracked independently.
    """
    token, _ = _create_personal_user("init_multi")
    headers = {"Authorization": f"Bearer {token}"}

    today = date.today()
    init1_payload = {
        "title": "Subway Commuting Weekdays",
        "description": "Replaced driving to work with subway lines 2 & 5",
        "start_date": (today - timedelta(days=20)).isoformat(),
        "category": "transportation",
        "target_reduction_percentage": 30.0,
    }
    res1 = client.post("/api/v1/personal/initiatives", json=init1_payload, headers=headers)
    assert res1.status_code == 201
    assert "id" in res1.json()

    init2_payload = {
        "title": "LED Retrofit & Smart Power Strips",
        "description": "Replaced all incandescent fixtures with LED",
        "start_date": (today - timedelta(days=10)).isoformat(),
        "category": "electricity",
        "target_reduction_percentage": 25.0,
    }
    res2 = client.post("/api/v1/personal/initiatives", json=init2_payload, headers=headers)
    assert res2.status_code == 201
    assert "id" in res2.json()

    # AC-10-04: Retrieve all initiatives
    list_res = client.get("/api/v1/personal/initiatives", headers=headers)
    assert list_res.status_code == 200
    all_inits = list_res.json()
    titles = [i["title"] for i in all_inits]
    assert "Subway Commuting Weekdays" in titles
    assert "LED Retrofit & Smart Power Strips" in titles


def test_us10_attribution_report_and_trend_chart():
    """
    AC-10-02, AC-10-03, FR-10-04, FR-10-05, FR-10-07, FR-10-09:
    Given an initiative with pre and post activity data,
    When generating the attribution report,
    Then it generates in < 5 seconds, displays before-and-after trend series,
    quantifies baseline vs post emissions, and clearly labels reductions as estimates.
    """
    token, user_id = _create_personal_user("attr_report")
    headers = {"Authorization": f"Bearer {token}"}

    today = date.today()
    start_date = today - timedelta(days=15)

    # Pre-implementation data (high emissions: 10 kg/day)
    # Post-implementation data (low emissions: 4 kg/day)
    db = SessionLocal()
    try:
        for i in range(25):
            act_date = today - timedelta(days=i)
            is_post = act_date >= start_date
            act = PersonalActivity(
                user_id=user_id,
                activity_date=act_date,
                category="transportation",
                activity_type="metro" if is_post else "car",
                amount=30.0,
                unit="km",
                calculated_emissions_kg=2.7 if is_post else 8.5,
            )
            db.add(act)
        db.commit()
    finally:
        db.close()

    # Create initiative
    init_res = client.post(
        "/api/v1/personal/initiatives",
        json={
            "title": "Metro Migration",
            "start_date": start_date.isoformat(),
            "category": "transportation",
            "target_reduction_percentage": 40.0,
        },
        headers=headers,
    )
    init_id = init_res.json()["id"]

    # Generate Attribution Report (FR-10-04 must complete in < 5 seconds)
    t0 = time.perf_counter()
    report_res = client.get(f"/api/v1/personal/initiatives/{init_id}/attribution", headers=headers)
    elapsed = time.perf_counter() - t0

    assert elapsed < 5.0
    assert report_res.status_code == 200
    report = report_res.json()

    assert report["has_sufficient_data"] is True
    assert report["baseline_daily_emissions_kg"] > report["post_daily_emissions_kg"]
    assert report["estimated_daily_reduction_kg"] > 0
    assert report["actual_percentage_reduction"] > 0
    assert report["estimated_annual_reduction_kg"] > 0

    # AC-10-03: Before-and-after trend chart data
    assert len(report["trend_series"]) >= 20
    pre_pts = [p for p in report["trend_series"] if not p["is_post_implementation"]]
    post_pts = [p for p in report["trend_series"] if p["is_post_implementation"]]
    assert len(pre_pts) > 0
    assert len(post_pts) > 0

    # FR-10-09: Explicit methodology statement labelling as estimate
    assert "estimate" in report["methodology_statement"].lower()


def test_us10_insufficient_post_data_handling():
    """
    AC-10-06:
    Given an initiative started today (< 7 days post data),
    When viewing attribution report,
    Then system clearly indicates data sufficiency message rather than fabricating definitive results.
    """
    token, _ = _create_personal_user("attr_sparse")
    headers = {"Authorization": f"Bearer {token}"}

    today = date.today()
    init_res = client.post(
        "/api/v1/personal/initiatives",
        json={
            "title": "Started Today Action",
            "start_date": today.isoformat(),
            "category": "electricity",
            "target_reduction_percentage": 20.0,
        },
        headers=headers,
    )
    init_id = init_res.json()["id"]

    report_res = client.get(f"/api/v1/personal/initiatives/{init_id}/attribution", headers=headers)
    assert report_res.status_code == 200
    report = report_res.json()

    assert report["has_sufficient_data"] is False
    assert "Requires at least 7 days" in report["data_sufficiency_message"] or "Preliminary" in report["data_sufficiency_message"]
