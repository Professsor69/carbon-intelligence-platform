"""
Personal Scenario Schemas (US-06-P: Personal What-If Scenario Simulation)
========================================================================
Satisfies:
- FR-06-01: Configurable personal variables (transport, electricity, etc.)
- FR-06-02: Combining at least 10 configurable variables in a single scenario
- FR-06-03: Real-time update within 1 second
- FR-06-04: Baseline, projected, absolute reduction in kg CO2e, and % reduction
- FR-06-05: Projected financial savings
- FR-06-06: Compare different scenarios against the same baseline
"""

from typing import Dict, List, Optional, Any
from pydantic import BaseModel, Field, ConfigDict


class PersonalScenarioVariables(BaseModel):
    """
    Configurable lifestyle levers combining >= 10 variables (FR-06-01 & FR-06-02).
    """
    # 1. Transportation Distance (km/day)
    car_km_daily: float = Field(25.0, ge=0.0, le=500.0, description="Daily passenger car travel in km")
    
    # 2. Vehicle Fuel Type
    car_fuel_type: str = Field("petrol", description="Fuel type: petrol, diesel, hybrid, electric")
    
    # 3. Vehicle Efficiency / Fuel Consumption
    car_efficiency_l_per_100km: float = Field(7.2, ge=0.0, le=25.0, description="Fuel consumption in L/100km or equivalent")
    
    # 4. Public Transit Weekly Usage (trips/week)
    public_transit_trips_weekly: int = Field(4, ge=0, le=50, description="Weekly bus, train, or metro trips replacing driving")
    
    # 5. Active Mobility (km/week walking or cycling)
    active_mobility_km_weekly: float = Field(12.0, ge=0.0, le=200.0, description="Active mobility walking or cycling km/week")
    
    # 6. Household Monthly Electricity (kWh/month)
    electricity_kwh_monthly: float = Field(260.0, ge=20.0, le=3000.0, description="Monthly grid electricity in kWh")
    
    # 7. Green Grid & Renewable Energy Mix (%)
    renewable_energy_percentage: float = Field(20.0, ge=0.0, le=100.0, description="Rooftop solar or green tariff renewable percentage")
    
    # 8. HVAC Thermostat Adjustment (offset in Celsius)
    thermostat_offset_celsius: float = Field(1.0, ge=0.0, le=5.0, description="Heating/cooling temperature setback in degrees Celsius")
    
    # 9. Dietary Lifestyle (plant-based days per week)
    plant_based_days_weekly: int = Field(2, ge=0, le=7, description="Number of plant-rich / meatless days per week")
    
    # 10. Annual Aviation Reduction (flights avoided per year)
    flights_reduced_annual: int = Field(1, ge=0, le=20, description="Number of short/medium haul flights avoided per year")
    
    # 11. Energy Efficient Appliances Adoption (%)
    appliance_efficiency_upgrade_percentage: float = Field(15.0, ge=0.0, le=100.0, description="Percentage upgrade to high-efficiency LED and appliances")


class SimulatePersonalScenarioRequest(BaseModel):
    variables: PersonalScenarioVariables
    baseline_emissions_override_kg_day: Optional[float] = Field(None, description="Optional baseline emissions override")
    target_region: Optional[str] = Field("GLOBAL", description="Geographic region for emission factors and energy costs")
    custom_carbon_price_usd: Optional[float] = Field(None, description="Optional custom carbon price override")


class CategoryScenarioBreakdown(BaseModel):
    baseline_kg_day: float
    projected_kg_day: float
    reduction_kg_day: float
    percentage_reduction: float
    annual_savings_usd: float


class SimulatePersonalScenarioResponse(BaseModel):
    variables: PersonalScenarioVariables
    baseline_emissions_kg_day: float
    projected_emissions_kg_day: float
    daily_reduction_kg: float
    percentage_reduction: float
    annual_baseline_tco2e: float
    annual_projected_tco2e: float
    annual_reduction_tco2e: float
    estimated_annual_financial_savings_usd: float
    projected_5yr_savings_usd: float
    category_breakdowns: Dict[str, CategoryScenarioBreakdown]
    variable_count: int
    calculation_latency_ms: float
    reused_financial_price_usd: float
    methodology_version: str = "US-06-P v1.0"


class SaveScenarioRequest(BaseModel):
    name: str = Field(..., min_length=2, max_length=100)
    description: Optional[str] = Field(None, max_length=300)
    variables: PersonalScenarioVariables
    is_favorite: bool = False


class PersonalScenarioResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    user_id: str
    name: str
    description: Optional[str]
    variables: Dict[str, Any]
    baseline_emissions_kg_day: float
    projected_emissions_kg_day: float
    daily_reduction_kg: float
    percentage_reduction: float
    annual_savings_usd: float
    five_year_savings_usd: float
    is_favorite: bool
    is_baseline: bool
