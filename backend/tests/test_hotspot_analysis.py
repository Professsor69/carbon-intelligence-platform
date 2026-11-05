import uuid
from datetime import date, timedelta
import pytest
from fastapi.testclient import TestClient
from main import app

client = TestClient(app)


def _create_user(prefix: str = "user"):
    uid = str(uuid.uuid4())[:8]
    email = f"{prefix}_{uid}@testpersonal.com"
    payload = {
        "first_name": "Hotspot",
        "last_name": "Tester",
        "email": email,
        "password": "Password123!",
        "confirm_password": "Password123!",
        "country": "Germany",
        "city": "Munich",
    }
    res = client.post("/api/v1/auth/register/personal", json=payload)
    assert res.status_code == 201
    data = res.json()
    return data["access_token"], data["user"]["id"]


def test_empty_hotspots_returns_safe_defaults():
    """An account with no activities receives an empty hotspot response without division errors."""
    token, _ = _create_user("empty_hotspot")
    headers = {"Authorization": f"Bearer {token}"}

    res = client.get("/api/v1/personal/carbon/hotspots", headers=headers)
    assert res.status_code == 200
    data = res.json()
    assert data["total_emissions_kg"] == 0.0
    assert data["has_data"] is False
    assert data["hotspots"] == []
    assert data["period_days"] == 30


def test_hotspot_ranking_and_percentages():
    """Hotspots must be ranked by emission contribution descending with accurate percentages."""
    token, _ = _create_user("rank_user")
    headers = {"Authorization": f"Bearer {token}"}
    today = date.today().isoformat()

    # 1. Car: 20 km * 0.170 = 3.4 kg
    client.post(
        "/api/v1/personal/activities",
        json={"activity_date": today, "category": "transportation", "activity_type": "car", "amount": 20.0, "unit": "km"},
        headers=headers,
    )
    # 2. Electricity: 100 kWh * 0.385 = 38.5 kg
    client.post(
        "/api/v1/personal/activities",
        json={"activity_date": today, "category": "electricity", "activity_type": "grid_electricity", "amount": 100.0, "unit": "kWh"},
        headers=headers,
    )
    # 3. Train: 100 km * 0.035 = 3.5 kg
    client.post(
        "/api/v1/personal/activities",
        json={"activity_date": today, "category": "transportation", "activity_type": "train", "amount": 100.0, "unit": "km"},
        headers=headers,
    )

    # Total = 38.5 (electricity) + 6.9 (transportation) = 45.4 kg
    res = client.get("/api/v1/personal/carbon/hotspots?days=30", headers=headers)
    assert res.status_code == 200
    data = res.json()

    assert data["has_data"] is True
    assert data["total_emissions_kg"] == 45.4
    assert len(data["hotspots"]) == 2

    # #1 Hotspot: Electricity (38.5 kg, ~84.8%)
    h1 = data["hotspots"][0]
    assert h1["category"] == "Electricity"
    assert h1["total_emissions_kg"] == 38.5
    assert h1["percentage"] == 84.8
    assert h1["activity_count"] == 1

    # #2 Hotspot: Transportation (6.9 kg, ~15.2%)
    h2 = data["hotspots"][1]
    assert h2["category"] == "Transportation"
    assert h2["total_emissions_kg"] == 6.9
    assert h2["percentage"] == 15.2
    assert h2["activity_count"] == 2

    # Verify activity breakdown inside Transportation
    breakdown = h2["activities_breakdown"]
    assert len(breakdown) == 2
    # Train is 3.5 kg (~50.7%), Car is 3.4 kg (~49.3%)
    assert breakdown[0]["activity_type"] == "train"
    assert breakdown[0]["total_emissions_kg"] == 3.5
    assert breakdown[1]["activity_type"] == "car"
    assert breakdown[1]["total_emissions_kg"] == 3.4


def test_hotspot_trend_classification():
    """Verify trend status calculation: worsening (> +5%), improving (< -5%), or stable."""
    token, _ = _create_user("trend_user")
    headers = {"Authorization": f"Bearer {token}"}

    today_val = date.today()
    prior_date = (today_val - timedelta(days=20)).isoformat()
    recent_date = (today_val - timedelta(days=5)).isoformat()

    # Prior half: 100 kWh = 38.5 kg
    client.post(
        "/api/v1/personal/activities",
        json={"activity_date": prior_date, "category": "electricity", "activity_type": "grid_electricity", "amount": 100.0, "unit": "kWh"},
        headers=headers,
    )
    # Recent half: 200 kWh = 77.0 kg (doubled -> worsening)
    client.post(
        "/api/v1/personal/activities",
        json={"activity_date": recent_date, "category": "electricity", "activity_type": "grid_electricity", "amount": 200.0, "unit": "kWh"},
        headers=headers,
    )

    res = client.get("/api/v1/personal/carbon/hotspots?days=30", headers=headers)
    assert res.status_code == 200
    hotspot = res.json()["hotspots"][0]

    assert hotspot["trend_status"] == "worsening"
    assert hotspot["trend_percentage"] == 100.0
    assert "Trending Up" in hotspot["badge_text"]


def test_hotspot_user_data_isolation():
    """User B cannot see User A's emissions hotspots."""
    token_a, _ = _create_user("user_a_hotspot")
    token_b, _ = _create_user("user_b_hotspot")

    headers_a = {"Authorization": f"Bearer {token_a}"}
    headers_b = {"Authorization": f"Bearer {token_b}"}

    # User A logs 100 km car = 17 kg
    client.post(
        "/api/v1/personal/activities",
        json={"activity_date": date.today().isoformat(), "category": "transportation", "activity_type": "car", "amount": 100.0, "unit": "km"},
        headers=headers_a,
    )

    # User A sees 17 kg hotspot
    res_a = client.get("/api/v1/personal/carbon/hotspots", headers=headers_a)
    assert res_a.status_code == 200
    assert res_a.json()["total_emissions_kg"] == 17.0
    assert res_a.json()["has_data"] is True

    # User B has no activities, sees 0.0 kg and empty hotspots
    res_b = client.get("/api/v1/personal/carbon/hotspots", headers=headers_b)
    assert res_b.status_code == 200
    assert res_b.json()["total_emissions_kg"] == 0.0
    assert res_b.json()["has_data"] is False
    assert res_b.json()["hotspots"] == []
