import uuid
from datetime import date
import pytest
from fastapi.testclient import TestClient
from main import app

client = TestClient(app)


def _create_test_user(prefix: str = "user"):
    uid = str(uuid.uuid4())[:8]
    email = f"{prefix}_{uid}@testpersonal.com"
    payload = {
        "first_name": "Test",
        "last_name": "User",
        "email": email,
        "password": "Password123!",
        "confirm_password": "Password123!",
        "country": "Germany",
        "city": "Berlin",
    }
    res = client.post("/api/v1/auth/register/personal", json=payload)
    assert res.status_code == 201
    data = res.json()
    return data["access_token"], data["user"]["id"]


def test_emission_factors_list():
    token, _ = _create_test_user("ef_user")
    headers = {"Authorization": f"Bearer {token}"}
    res = client.get("/api/v1/personal/emission-factors", headers=headers)
    assert res.status_code == 200
    factors = res.json()
    assert len(factors) >= 8
    car_factor = next((f for f in factors if f["activity_type"] == "car"), None)
    assert car_factor is not None
    assert car_factor["factor"] == 0.170
    assert car_factor["unit"] == "km"


def test_create_activities_and_calculation():
    token, user_id = _create_test_user("calc_user")
    headers = {"Authorization": f"Bearer {token}"}

    today_str = date.today().isoformat()

    # 1. Add Transportation: Car, 20 km -> 20 * 0.170 = 3.4 kg
    car_payload = {
        "activity_date": today_str,
        "category": "transportation",
        "activity_type": "car",
        "amount": 20.0,
        "unit": "km",
    }
    res = client.post("/api/v1/personal/activities", json=car_payload, headers=headers)
    assert res.status_code == 201
    car_act = res.json()
    assert car_act["calculated_emissions_kg"] == 3.4
    assert car_act["amount"] == 20.0
    car_id = car_act["id"]

    # 2. Add Electricity: 100 kWh -> 100 * 0.385 = 38.5 kg
    elec_payload = {
        "activity_date": today_str,
        "category": "electricity",
        "activity_type": "grid_electricity",
        "amount": 100.0,
        "unit": "kWh",
    }
    res = client.post("/api/v1/personal/activities", json=elec_payload, headers=headers)
    assert res.status_code == 201
    elec_act = res.json()
    assert elec_act["calculated_emissions_kg"] == 38.5

    # 3. Test Today's Carbon endpoint
    today_res = client.get("/api/v1/personal/carbon/today", headers=headers)
    assert today_res.status_code == 200
    today_data = today_res.json()
    assert today_data["total_emissions_kg"] == 41.9  # 3.4 + 38.5
    assert today_data["activity_count"] == 2

    # 4. Test Breakdown endpoint
    breakdown_res = client.get("/api/v1/personal/carbon/breakdown", headers=headers)
    assert breakdown_res.status_code == 200
    bd = breakdown_res.json()
    assert bd["transportation"] == 3.4
    assert bd["electricity"] == 38.5
    assert bd["total"] == 41.9
    assert bd["percentages"]["transportation"] > 0
    assert bd["percentages"]["electricity"] > 0

    # 5. Test History 7 days & 30 days
    hist_res = client.get("/api/v1/personal/carbon/history?days=7", headers=headers)
    assert hist_res.status_code == 200
    hist = hist_res.json()
    assert len(hist["data"]) == 7
    assert hist["total_emissions_kg"] == 41.9

    hist30_res = client.get("/api/v1/personal/carbon/history?days=30", headers=headers)
    assert hist30_res.status_code == 200
    assert len(hist30_res.json()["data"]) == 30

    # 6. Test Edit Activity (Change Car distance from 20 km to 50 km -> 50 * 0.170 = 8.5 kg)
    patch_res = client.patch(
        f"/api/v1/personal/activities/{car_id}",
        json={"amount": 50.0},
        headers=headers
    )
    assert patch_res.status_code == 200
    assert patch_res.json()["calculated_emissions_kg"] == 8.5

    # 7. Test Delete Activity
    del_res = client.delete(f"/api/v1/personal/activities/{car_id}", headers=headers)
    assert del_res.status_code == 204

    # Confirm deletion
    get_del = client.get(f"/api/v1/personal/activities/{car_id}", headers=headers)
    assert get_del.status_code == 404


def test_user_ownership_isolation():
    token_a, _ = _create_test_user("user_a")
    token_b, _ = _create_test_user("user_b")

    headers_a = {"Authorization": f"Bearer {token_a}"}
    headers_b = {"Authorization": f"Bearer {token_b}"}

    # User A creates activity
    res = client.post(
        "/api/v1/personal/activities",
        json={
            "activity_date": date.today().isoformat(),
            "category": "transportation",
            "activity_type": "train",
            "amount": 50.0,
            "unit": "km",
        },
        headers=headers_a,
    )
    act_a_id = res.json()["id"]

    # User B attempts to access User A's activity -> 404 / Unauthorized
    res_b_get = client.get(f"/api/v1/personal/activities/{act_a_id}", headers=headers_b)
    assert res_b_get.status_code == 404

    # User B attempts to edit User A's activity
    res_b_patch = client.patch(
        f"/api/v1/personal/activities/{act_a_id}",
        json={"amount": 100.0},
        headers=headers_b,
    )
    assert res_b_patch.status_code == 404

    # User B attempts to delete User A's activity
    res_b_del = client.delete(f"/api/v1/personal/activities/{act_a_id}", headers=headers_b)
    assert res_b_del.status_code == 404


def test_regional_emission_factors_and_scope_classification():
    token, _ = _create_test_user("region_user")
    headers = {"Authorization": f"Bearer {token}"}
    today_str = date.today().isoformat()

    # 1. Car in US: 100 km * 0.192 = 19.2 kg, classified as Scope 1
    res_us = client.post(
        "/api/v1/personal/activities",
        json={
            "activity_date": today_str,
            "category": "transportation",
            "activity_type": "car",
            "amount": 100.0,
            "unit": "km",
            "region": "US",
        },
        headers=headers,
    )
    assert res_us.status_code == 201
    data_us = res_us.json()
    assert data_us["calculated_emissions_kg"] == 19.2
    assert data_us["scope"] == "Scope 1"
    assert data_us["region"] == "US"

    # 2. Electricity in UK: 100 kWh * 0.207 = 20.7 kg, classified as Scope 2
    res_uk = client.post(
        "/api/v1/personal/activities",
        json={
            "activity_date": today_str,
            "category": "electricity",
            "activity_type": "grid_electricity",
            "amount": 100.0,
            "unit": "kWh",
            "region": "UK",
        },
        headers=headers,
    )
    assert res_uk.status_code == 201
    data_uk = res_uk.json()
    assert data_uk["calculated_emissions_kg"] == 20.7
    assert data_uk["scope"] == "Scope 2"
    assert data_uk["region"] == "UK"

    # 3. Public Bus in EU: 100 km * 0.078 = 7.8 kg, classified as Scope 3
    res_eu = client.post(
        "/api/v1/personal/activities",
        json={
            "activity_date": today_str,
            "category": "transportation",
            "activity_type": "bus",
            "amount": 100.0,
            "unit": "km",
            "region": "EU",
        },
        headers=headers,
    )
    assert res_eu.status_code == 201
    data_eu = res_eu.json()
    assert data_eu["calculated_emissions_kg"] == 7.8
    assert data_eu["scope"] == "Scope 3"
    assert data_eu["region"] == "EU"

    # 4. Electricity in IN (India): 100 kWh * 0.713 = 71.3 kg, classified as Scope 2
    res_in = client.post(
        "/api/v1/personal/activities",
        json={
            "activity_date": today_str,
            "category": "electricity",
            "activity_type": "grid_electricity",
            "amount": 100.0,
            "unit": "kWh",
            "region": "IN",
        },
        headers=headers,
    )
    assert res_in.status_code == 201
    data_in = res_in.json()
    assert data_in["calculated_emissions_kg"] == 71.3
    assert data_in["scope"] == "Scope 2"


def test_12_month_historical_trend():
    token, _ = _create_test_user("trend_user")
    headers = {"Authorization": f"Bearer {token}"}
    today_str = date.today().isoformat()

    # Log activity
    client.post(
        "/api/v1/personal/activities",
        json={
            "activity_date": today_str,
            "category": "transportation",
            "activity_type": "car",
            "amount": 50.0,
            "unit": "km",
        },
        headers=headers,
    )

    # Request 365 days / 12 months history
    hist12_res = client.get("/api/v1/personal/carbon/history?days=365", headers=headers)
    assert hist12_res.status_code == 200
    data = hist12_res.json()
    assert data["days"] == 365
    assert len(data["data"]) == 12
    assert data["total_emissions_kg"] == 8.5

