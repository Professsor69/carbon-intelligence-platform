import uuid
import pytest
from fastapi.testclient import TestClient
import app.models  # ensure models registered
from app.core.database import Base, engine
from main import app

Base.metadata.create_all(bind=engine)

client = TestClient(app)


def _get_auth_header():
    uid = str(uuid.uuid4())[:8]
    email = f"fin_admin_{uid}@testenterprise.com"
    payload = {
        "first_name": "Finance",
        "last_name": "Admin",
        "email": email,
        "password": "Password123!",
        "confirm_password": "Password123!",
        "country": "United States",
        "city": "New York",
    }
    res = client.post("/api/v1/auth/register/personal", json=payload)
    assert res.status_code == 201
    token = res.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}


def test_carbon_prices_seeded_and_retrieved():
    """Verify regional carbon price data is retrieved with source & 24h freshness."""
    headers = _get_auth_header()
    res = client.get("/api/v1/enterprise/financial/carbon-prices", headers=headers)
    assert res.status_code == 200
    prices = res.json()
    assert len(prices) >= 6

    regions = {p["region"] for p in prices}
    assert {"EU", "UK", "US", "IN", "CA", "GLOBAL"}.issubset(regions)

    eu_price = next(p for p in prices if p["region"] == "EU")
    assert eu_price["price_per_tco2e"] == 72.40
    assert eu_price["currency"] == "EUR"
    assert eu_price["price_usd"] == 78.20
    assert "EEX" in eu_price["data_source"]
    assert eu_price["is_stale"] is False


def test_24h_price_refresh_endpoint():
    """Verify refresh endpoint updates 24h price metrics."""
    headers = _get_auth_header()
    res = client.post("/api/v1/enterprise/financial/carbon-prices/refresh", headers=headers)
    assert res.status_code == 200
    refreshed = res.json()
    assert len(refreshed) >= 6
    for item in refreshed:
        assert item["is_stale"] is False


def test_financial_correlation_calculation():
    """Verify monthly emissions correlate with financial cost across 12 months."""
    headers = _get_auth_header()
    res = client.get("/api/v1/enterprise/financial/correlation?region=GLOBAL&months=12", headers=headers)
    assert res.status_code == 200
    data = res.json()

    assert data["region"] == "GLOBAL"
    assert len(data["time_series"]) == 12

    # Check monthly data point structure
    first_month = data["time_series"][0]
    assert first_month["total_emissions_tco2e"] > 0
    assert first_month["total_financial_cost_usd"] > 0
    assert first_month["direct_tax_liability_usd"] > 0
    assert first_month["energy_surcharge_cost_usd"] > 0

    # Check summary metrics
    summary = data["summary"]
    assert summary["total_emissions_12m_tco2e"] > 5000
    assert summary["total_financial_liability_12m_usd"] > 100000
    assert summary["potential_savings_20pct_reduction"] > 0
    assert summary["potential_savings_30pct_reduction"] > summary["potential_savings_20pct_reduction"]


def test_regional_price_fluctuation_recalculation():
    """Verify changing region recalculates financial cost according to that region's pricing."""
    headers = _get_auth_header()
    # Compare EU ETS ($78.20) vs India CCTS ($15.00)
    res_eu = client.get("/api/v1/enterprise/financial/correlation?region=EU&months=12", headers=headers)
    res_in = client.get("/api/v1/enterprise/financial/correlation?region=IN&months=12", headers=headers)

    assert res_eu.status_code == 200
    assert res_in.status_code == 200

    eu_cost = res_eu.json()["summary"]["total_financial_liability_12m_usd"]
    in_cost = res_in.json()["summary"]["total_financial_liability_12m_usd"]

    # Since EU price is ~$78/t and IN is ~$15/t, EU liability must be significantly higher
    assert eu_cost > in_cost * 3.5


def test_us06_scenario_cost_savings_reuse():
    """Verify What-If Scenario simulation cost and savings contract for US-06 reuse."""
    headers = _get_auth_header()
    payload = {
        "reduction_percentage": 25.0,
        "target_region": "EU",
        "custom_carbon_price": 85.0,
        "baseline_emissions_override": 10000.0,
    }
    res = client.post("/api/v1/enterprise/financial/simulate-cost", json=payload, headers=headers)
    assert res.status_code == 200
    sim = res.json()

    assert sim["reduction_percentage"] == 25.0
    assert sim["baseline_emissions_tco2e"] == 10000.0
    assert sim["simulated_emissions_tco2e"] == 7500.0
    assert sim["estimated_annual_savings_usd"] > 0
    assert sim["projected_5yr_savings_usd"] == sim["estimated_annual_savings_usd"] * 5.0
    assert sim["us06_simulation_contract_version"] == "1.0"
