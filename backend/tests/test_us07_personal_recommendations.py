import uuid
import pytest
from datetime import date, timedelta
from fastapi.testclient import TestClient
from app.core.database import Base, engine, SessionLocal
from app.models.personal_activity import PersonalActivity
from main import app

Base.metadata.create_all(bind=engine)
client = TestClient(app)


def _create_personal_user(prefix: str = "rec_user"):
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


def test_us07_insufficient_data_shows_general_recommendations():
    """
    AC-07-06:
    Given a new user who has not yet logged 1 week of data,
    When viewing recommendations,
    Then the system clearly indicates they are general (is_personalized=False)
    and does not falsely claim full personalization.
    """
    token, _ = _create_personal_user("sparse_rec")
    headers = {"Authorization": f"Bearer {token}"}

    res = client.get("/api/v1/ai/recommendations", headers=headers)
    assert res.status_code == 200
    data = res.json()

    assert len(data["recommendations"]) >= 2
    assert data["is_personalized"] is False
    assert data["data_days_analyzed"] < 7


def test_us07_personalized_recommendations_after_one_week():
    """
    AC-07-01, AC-07-03, FR-07-01, FR-07-02:
    Given a user with >= 7 days of tracked activity data,
    When viewing recommendations,
    Then the system presents >= 2 personalized recommendations targeting the user's data.
    """
    token, user_id = _create_personal_user("week_rec")
    headers = {"Authorization": f"Bearer {token}"}

    db = SessionLocal()
    try:
        today = date.today()
        for i in range(8):
            act_date = today - timedelta(days=i)
            # High car driving emissions
            act = PersonalActivity(
                user_id=user_id,
                activity_date=act_date,
                category="transportation",
                activity_type="car",
                amount=60.0,
                unit="km",
                calculated_emissions_kg=11.5,
            )
            db.add(act)
        db.commit()
    finally:
        db.close()

    res = client.get("/api/v1/ai/recommendations", headers=headers)
    assert res.status_code == 200
    data = res.json()

    assert data["is_personalized"] is True
    assert data["data_days_analyzed"] >= 7
    assert len(data["recommendations"]) >= 2

    # Top recommendation should target transportation given high car mileage
    top_rec = data["recommendations"][0]
    assert top_rec["category"] == "transportation"
    assert top_rec["estimated_saving_kg_co2e_per_year"] > 0


def test_us07_apply_recommendation_and_link_initiative():
    """
    AC-07-02, FR-07-04, FR-07-05, AC-10-05:
    Given a recommendation card,
    When clicking Apply,
    Then intent is persisted, tracking begins, and a reduction initiative is created.
    """
    token, _ = _create_personal_user("apply_rec")
    headers = {"Authorization": f"Bearer {token}"}

    res = client.get("/api/v1/ai/recommendations", headers=headers)
    rec_key = res.json()["recommendations"][0]["key"]

    apply_payload = {
        "notes": "Starting metro commute next Monday",
        "create_initiative": True,
    }
    apply_res = client.post(f"/api/v1/ai/recommendations/{rec_key}/apply", json=apply_payload, headers=headers)
    assert apply_res.status_code == 200
    applied_data = apply_res.json()

    assert applied_data["status"] == "applied"
    assert applied_data["recommendation_key"] == rec_key
    assert applied_data["linked_initiative_id"] is not None

    # Verify recommendation shows is_applied = True
    refreshed_res = client.get("/api/v1/ai/recommendations", headers=headers)
    matched = [r for r in refreshed_res.json()["recommendations"] if r["key"] == rec_key]
    assert len(matched) == 1
    assert matched[0]["is_applied"] is True


def test_us07_relevance_feedback_rating():
    """
    AC-07-05, FR-07-08:
    Given a recommendation received,
    When the user rates its relevance,
    Then feedback is recorded and overall relevance rate is updated.
    """
    token, _ = _create_personal_user("feedback_rec")
    headers = {"Authorization": f"Bearer {token}"}

    res = client.get("/api/v1/ai/recommendations", headers=headers)
    rec_key = res.json()["recommendations"][0]["key"]

    feedback_payload = {
        "is_relevant": True,
        "rating_score": 5,
        "feedback_text": "Very applicable to my daily commute!",
    }
    fb_res = client.post(f"/api/v1/ai/recommendations/{rec_key}/feedback", json=feedback_payload, headers=headers)
    assert fb_res.status_code == 200
    fb_data = fb_res.json()

    assert fb_data["success"] is True
    assert fb_data["is_relevant"] is True
    assert fb_data["relevance_rate_percentage"] >= 0.0

    # Verify recommendation item reflects user's feedback
    refreshed = client.get("/api/v1/ai/recommendations", headers=headers)
    matched = [r for r in refreshed.json()["recommendations"] if r["key"] == rec_key]
    assert matched[0]["user_feedback_is_relevant"] is True
    assert matched[0]["user_rating"] == 5
