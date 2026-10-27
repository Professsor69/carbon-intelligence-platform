import uuid
import pytest
from datetime import date, timedelta
from fastapi.testclient import TestClient
from app.core.database import Base, engine, SessionLocal
from app.models.personal_activity import PersonalActivity
from main import app

Base.metadata.create_all(bind=engine)
client = TestClient(app)


def _create_personal_user(prefix: str = "score_user"):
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


def test_us09_provisional_score_when_insufficient_data():
    """
    AC-09-05, FR-09-07:
    Given a user with insufficient activity data (< 7 days),
    When viewing the sustainability score,
    Then the system clearly marks it as provisional and does not assign an unjustifiably favorable score.
    """
    token, _ = _create_personal_user("sparse_score")
    headers = {"Authorization": f"Bearer {token}"}

    res = client.get("/api/v1/personal/sustainability-score", headers=headers)
    assert res.status_code == 200
    data = res.json()

    assert data["is_provisional"] is True
    assert 0 <= data["score"] <= 100
    assert "Provisional" in data["headline"] or "provisional" in data["explanation"].lower()
    assert len(data["factors"]) == 4


def test_us09_verified_score_and_factor_explanation():
    """
    AC-09-01, AC-09-04, FR-09-01, FR-09-02, FR-09-06:
    Given a user with logged activities over time,
    When opening the sustainability score,
    Then it displays normalized score (0-100), letter grade (A-F), and factor breakdown.
    """
    token, user_id = _create_personal_user("full_score")
    headers = {"Authorization": f"Bearer {token}"}

    db = SessionLocal()
    try:
        today = date.today()
        # Seed 14 days of low-carbon activities (bus + train + walking)
        for i in range(14):
            act_date = today - timedelta(days=i)
            act = PersonalActivity(
                user_id=user_id,
                activity_date=act_date,
                category="transportation",
                activity_type="bus" if i % 2 == 0 else "train",
                amount=15.0,
                unit="km",
                calculated_emissions_kg=1.3,
            )
            db.add(act)
        db.commit()
    finally:
        db.close()

    res = client.get("/api/v1/personal/sustainability-score", headers=headers)
    assert res.status_code == 200
    data = res.json()

    assert data["is_provisional"] is False
    assert 60 <= data["score"] <= 100
    assert data["grade"] in ["A+", "A", "B"]
    assert len(data["factors"]) == 4

    factor_names = [f["factor_name"] for f in data["factors"]]
    assert "Emissions Intensity" in factor_names
    assert "Reduction Velocity" in factor_names
    assert "Clean Mode Adoption" in factor_names
    assert "Tracking Coverage" in factor_names

    # AC-09-02: Historical trend points present
    assert len(data["historical_trend"]) >= 3


def test_us09_score_updates_when_activity_data_changes():
    """
    AC-09-03, FR-09-03:
    Given existing score,
    When new activity data is logged,
    Then recalculating returns an updated score.
    """
    token, user_id = _create_personal_user("update_score")
    headers = {"Authorization": f"Bearer {token}"}

    initial_res = client.get("/api/v1/personal/sustainability-score", headers=headers)
    initial_score = initial_res.json()["score"]

    # Log 10 high-efficiency days
    db = SessionLocal()
    try:
        today = date.today()
        for i in range(10):
            act = PersonalActivity(
                user_id=user_id,
                activity_date=today - timedelta(days=i),
                category="transportation",
                activity_type="bicycle",
                amount=10.0,
                unit="km",
                calculated_emissions_kg=0.0,
            )
            db.add(act)
        db.commit()
    finally:
        db.close()

    updated_res = client.get("/api/v1/personal/sustainability-score", headers=headers)
    updated_score = updated_res.json()["score"]

    assert updated_score > initial_score
