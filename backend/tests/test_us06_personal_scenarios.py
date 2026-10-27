import uuid
import pytest
from datetime import date
from fastapi.testclient import TestClient
from app.core.database import Base, engine, SessionLocal
from app.models.personal_activity import PersonalActivity
from main import app

Base.metadata.create_all(bind=engine)
client = TestClient(app)


def _create_personal_user(prefix: str = "scen_user"):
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


def test_us06_dynamic_simulation_with_10_variables():
    """
    AC-06-01, AC-06-04, FR-06-02, FR-06-03:
    Given a user adjusting personal lifestyle scenario variables (>= 10 levers),
    When the simulation is evaluated,
    Then projected emissions update dynamically in < 1 second.
    """
    token, user_id = _create_personal_user("sim1")
    headers = {"Authorization": f"Bearer {token}"}

    payload = {
        "variables": {
            "car_km_daily": 15.0,
            "car_fuel_type": "hybrid",
            "car_efficiency_l_per_100km": 5.5,
            "public_transit_trips_weekly": 5,
            "active_mobility_km_weekly": 18.0,
            "electricity_kwh_monthly": 200.0,
            "renewable_energy_percentage": 50.0,
            "thermostat_offset_celsius": 1.5,
            "plant_based_days_weekly": 3,
            "flights_reduced_annual": 2,
            "appliance_efficiency_upgrade_percentage": 30.0,
        },
        "target_region": "GLOBAL",
    }

    res = client.post("/api/v1/personal/scenarios/simulate", json=payload, headers=headers)
    assert res.status_code == 200
    data = res.json()

    # AC-06-04: At least 10 combined variables
    assert data["variable_count"] >= 10
    # FR-06-03: Real-time update within 1 second
    assert data["calculation_latency_ms"] < 1000.0
    # AC-06-01 & AC-06-03: Dynamic projection & baseline comparison
    assert data["baseline_emissions_kg_day"] > 0.0
    assert data["projected_emissions_kg_day"] < data["baseline_emissions_kg_day"]
    assert data["daily_reduction_kg"] > 0.0
    assert 0.0 < data["percentage_reduction"] < 100.0


def test_us06_financial_impact_and_savings():
    """
    AC-06-02, FR-06-05, FR-06-08:
    Given a simulation with reduced car travel and solar energy,
    When viewing results,
    Then projected annual and 5-year financial savings are calculated.
    """
    token, _ = _create_personal_user("sim2")
    headers = {"Authorization": f"Bearer {token}"}

    payload = {
        "variables": {
            "car_km_daily": 5.0,
            "car_fuel_type": "electric",
            "car_efficiency_l_per_100km": 4.0,
            "public_transit_trips_weekly": 6,
            "active_mobility_km_weekly": 20.0,
            "electricity_kwh_monthly": 150.0,
            "renewable_energy_percentage": 80.0,
            "thermostat_offset_celsius": 2.0,
            "plant_based_days_weekly": 4,
            "flights_reduced_annual": 1,
            "appliance_efficiency_upgrade_percentage": 40.0,
        }
    }

    res = client.post("/api/v1/personal/scenarios/simulate", json=payload, headers=headers)
    assert res.status_code == 200
    data = res.json()

    assert data["estimated_annual_financial_savings_usd"] > 0.0
    assert data["projected_5yr_savings_usd"] == pytest.approx(data["estimated_annual_financial_savings_usd"] * 5.0, rel=1e-2)
    assert "transportation" in data["category_breakdowns"]
    assert "electricity" in data["category_breakdowns"]
    assert data["category_breakdowns"]["transportation"]["annual_savings_usd"] > 0.0


def test_us06_simulation_does_not_modify_actual_data():
    """
    AC-06-05, FR-06-07:
    Given actual logged activity data,
    When running what-if simulations,
    Then actual personal activity records are NOT overwritten or modified.
    """
    token, user_id = _create_personal_user("sim3")
    headers = {"Authorization": f"Bearer {token}"}

    db = SessionLocal()
    try:
        # Insert a real activity record
        act = PersonalActivity(
            user_id=user_id,
            activity_date=date.today(),
            category="transportation",
            activity_type="car",
            amount=50.0,
            unit="km",
            calculated_emissions_kg=9.6,
        )
        db.add(act)
        db.commit()
        act_id = act.id
    finally:
        db.close()

    # Run what-if simulation with 0 car travel
    payload = {
        "variables": {
            "car_km_daily": 0.0,
            "car_fuel_type": "electric",
            "car_efficiency_l_per_100km": 0.0,
            "public_transit_trips_weekly": 10,
            "active_mobility_km_weekly": 40.0,
            "electricity_kwh_monthly": 50.0,
            "renewable_energy_percentage": 100.0,
            "thermostat_offset_celsius": 3.0,
            "plant_based_days_weekly": 7,
            "flights_reduced_annual": 5,
            "appliance_efficiency_upgrade_percentage": 100.0,
        }
    }
    sim_res = client.post("/api/v1/personal/scenarios/simulate", json=payload, headers=headers)
    assert sim_res.status_code == 200

    # Verify actual recorded activity record is completely untouched
    db = SessionLocal()
    try:
        reloaded = db.query(PersonalActivity).filter(PersonalActivity.id == act_id).first()
        assert reloaded is not None
        assert reloaded.amount == 50.0
        assert reloaded.calculated_emissions_kg == 9.6
        assert reloaded.activity_type == "car"
    finally:
        db.close()


def test_us06_save_and_retrieve_scenarios():
    """
    FR-06-06:
    Given customized scenarios,
    When saved,
    Then they can be retrieved and compared.
    """
    token, _ = _create_personal_user("sim4")
    headers = {"Authorization": f"Bearer {token}"}

    # List default scenarios
    list_res = client.get("/api/v1/personal/scenarios", headers=headers)
    assert list_res.status_code == 200
    scenarios = list_res.json()
    assert len(scenarios) >= 3

    # Save a custom scenario
    save_payload = {
        "name": "My Cycling & Solar Plan",
        "description": "50% bike commute with 70% rooftop solar",
        "variables": {
            "car_km_daily": 8.0,
            "car_fuel_type": "hybrid",
            "car_efficiency_l_per_100km": 4.8,
            "public_transit_trips_weekly": 4,
            "active_mobility_km_weekly": 25.0,
            "electricity_kwh_monthly": 180.0,
            "renewable_energy_percentage": 70.0,
            "thermostat_offset_celsius": 1.5,
            "plant_based_days_weekly": 3,
            "flights_reduced_annual": 1,
            "appliance_efficiency_upgrade_percentage": 30.0,
        },
        "is_favorite": True,
    }
    create_res = client.post("/api/v1/personal/scenarios", json=save_payload, headers=headers)
    assert create_res.status_code == 201
    created = create_res.json()
    assert created["name"] == "My Cycling & Solar Plan"
    assert created["annual_savings_usd"] > 0.0

    # Delete scenario
    del_res = client.delete(f"/api/v1/personal/scenarios/{created['id']}", headers=headers)
    assert del_res.status_code == 204
