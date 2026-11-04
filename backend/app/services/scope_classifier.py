"""
GHG Protocol Scope Classification Engine.
Accurately maps activity categories and inputs into Scope 1, Scope 2, and all 15 Scope 3 categories.
"""

from typing import Tuple
from app.models.emissions_ledger import (
    GHGScope,
    Scope1Category,
    Scope2Category,
    Scope3Category,
    CalculationMethod,
)


def classify_activity_scope(category: str, activity_type: str = "") -> Tuple[str, str, str]:
    """
    Returns (ghg_scope, scope_category, default_method) for any raw activity category.
    """
    clean_cat = category.strip().upper().replace(" ", "_").replace("-", "_")

    # ── SCOPE 1: Direct GHG Emissions ─────────────────────────────────────────
    if clean_cat in [
        "STATIONARY_COMBUSTION",
        "STATIONARY_FUEL",
        "NATURAL_GAS",
        "DIESEL_GENERATOR",
        "BOILER_FUEL",
        "LPG",
        "FUEL_OIL",
        "COAL",
    ]:
        return GHGScope.SCOPE_1, Scope1Category.STATIONARY_COMBUSTION, CalculationMethod.AVERAGE_DATA

    if clean_cat in [
        "MOBILE_COMBUSTION",
        "COMPANY_VEHICLES",
        "FLEET",
        "CORPORATE_FLEET",
        "VEHICLES",
        "FLEET_DIESEL",
        "FLEET_PETROL",
    ]:
        return GHGScope.SCOPE_1, Scope1Category.MOBILE_COMBUSTION, CalculationMethod.AVERAGE_DATA

    if clean_cat in [
        "FUGITIVE_EMISSIONS",
        "REFRIGERANTS",
        "HVAC",
        "CHILLER",
        "COOLING_GAS",
        "SF6",
        "FUGITIVE",
    ]:
        return GHGScope.SCOPE_1, Scope1Category.FUGITIVE_EMISSIONS, CalculationMethod.AVERAGE_DATA

    if clean_cat in [
        "PROCESS_EMISSIONS",
        "INDUSTRIAL_PROCESS",
        "CEMENT_CALCINATION",
        "CHEMICAL_PROCESS",
    ]:
        return GHGScope.SCOPE_1, Scope1Category.PROCESS_EMISSIONS, CalculationMethod.AVERAGE_DATA

    # ── SCOPE 2: Indirect Emissions from Imported Energy ──────────────────────
    if clean_cat in ["ELECTRICITY", "PURCHASED_ELECTRICITY", "POWER", "GRID", "GRID_ELECTRICITY"]:
        # Scope 2 dual-reporting handles both location-based and market-based
        return GHGScope.SCOPE_2_LOCATION, Scope2Category.PURCHASED_ELECTRICITY, CalculationMethod.LOCATION_BASED

    if clean_cat in ["PURCHASED_STEAM", "STEAM"]:
        return GHGScope.SCOPE_2_LOCATION, Scope2Category.PURCHASED_STEAM, CalculationMethod.LOCATION_BASED

    if clean_cat in ["PURCHASED_HEATING", "DISTRICT_HEATING", "HEATING"]:
        return GHGScope.SCOPE_2_LOCATION, Scope2Category.PURCHASED_HEATING, CalculationMethod.LOCATION_BASED

    if clean_cat in ["PURCHASED_COOLING", "DISTRICT_COOLING", "COOLING"]:
        return GHGScope.SCOPE_2_LOCATION, Scope2Category.PURCHASED_COOLING, CalculationMethod.LOCATION_BASED

    # ── SCOPE 3: 15 Value Chain Categories ────────────────────────────────────
    # Category 1: Purchased Goods and Services
    if clean_cat in ["PURCHASED_GOODS", "CAT_1_PURCHASED_GOODS", "GOODS", "PROCUREMENT", "RAW_MATERIALS", "SUPPLIES"]:
        return GHGScope.SCOPE_3, Scope3Category.CAT_1_PURCHASED_GOODS, CalculationMethod.AVERAGE_DATA

    # Category 2: Capital Goods
    if clean_cat in ["CAPITAL_GOODS", "CAT_2_CAPITAL_GOODS", "MACHINERY", "EQUIPMENT", "FACILITIES_CAPEX"]:
        return GHGScope.SCOPE_3, Scope3Category.CAT_2_CAPITAL_GOODS, CalculationMethod.SPEND_BASED

    # Category 3: Fuel- and Energy-Related Activities (not in Scope 1 or 2)
    if clean_cat in ["FUEL_ENERGY_ACTIVITIES", "CAT_3_FUEL_ENERGY_ACTIVITIES", "WTT", "TRANSMISSION_LOSSES", "TD_LOSSES"]:
        return GHGScope.SCOPE_3, Scope3Category.CAT_3_FUEL_ENERGY_ACTIVITIES, CalculationMethod.AVERAGE_DATA

    # Category 4: Upstream Transportation and Distribution
    if clean_cat in ["UPSTREAM_TRANSPORTATION", "CAT_4_UPSTREAM_TRANSPORTATION", "FREIGHT_TRANSPORTATION", "FREIGHT", "INBOUND_LOGISTICS"]:
        return GHGScope.SCOPE_3, Scope3Category.CAT_4_UPSTREAM_TRANSPORTATION, CalculationMethod.AVERAGE_DATA

    # Category 5: Waste Generated in Operations
    if clean_cat in ["WASTE", "CAT_5_WASTE_GENERATED", "WASTE_GENERATED", "LANDFILL", "RECYCLING", "HAZARDOUS_WASTE"]:
        return GHGScope.SCOPE_3, Scope3Category.CAT_5_WASTE_GENERATED, CalculationMethod.AVERAGE_DATA

    # Category 6: Business Travel
    if clean_cat in ["BUSINESS_TRAVEL", "CAT_6_BUSINESS_TRAVEL", "FLIGHTS", "AIR_TRAVEL", "HOTEL_STAYS", "RAIL_TRAVEL"]:
        return GHGScope.SCOPE_3, Scope3Category.CAT_6_BUSINESS_TRAVEL, CalculationMethod.AVERAGE_DATA

    # Category 7: Employee Commuting
    if clean_cat in ["EMPLOYEE_COMMUTING", "CAT_7_EMPLOYEE_COMMUTING", "COMMUTE", "COMMUTING", "TELEWORKING"]:
        return GHGScope.SCOPE_3, Scope3Category.CAT_7_EMPLOYEE_COMMUTING, CalculationMethod.AVERAGE_DATA

    # Category 8: Upstream Leased Assets
    if clean_cat in ["UPSTREAM_LEASED_ASSETS", "CAT_8_UPSTREAM_LEASED_ASSETS", "LEASED_OFFICES", "LEASED_EQUIPMENT"]:
        return GHGScope.SCOPE_3, Scope3Category.CAT_8_UPSTREAM_LEASED_ASSETS, CalculationMethod.AVERAGE_DATA

    # Category 9: Downstream Transportation and Distribution
    if clean_cat in ["DOWNSTREAM_TRANSPORTATION", "CAT_9_DOWNSTREAM_TRANSPORTATION", "OUTBOUND_LOGISTICS", "CUSTOMER_DELIVERY"]:
        return GHGScope.SCOPE_3, Scope3Category.CAT_9_DOWNSTREAM_TRANSPORTATION, CalculationMethod.AVERAGE_DATA

    # Category 10: Processing of Sold Products
    if clean_cat in ["PROCESSING_SOLD_PRODUCTS", "CAT_10_PROCESSING_SOLD_PRODUCTS", "INTERMEDIATE_PROCESSING"]:
        return GHGScope.SCOPE_3, Scope3Category.CAT_10_PROCESSING_SOLD_PRODUCTS, CalculationMethod.AVERAGE_DATA

    # Category 11: Use of Sold Products
    if clean_cat in ["USE_SOLD_PRODUCTS", "CAT_11_USE_SOLD_PRODUCTS", "PRODUCT_USE_PHASE", "DIRECT_USE_PHASE"]:
        return GHGScope.SCOPE_3, Scope3Category.CAT_11_USE_SOLD_PRODUCTS, CalculationMethod.AVERAGE_DATA

    # Category 12: End-of-Life Treatment of Sold Products
    if clean_cat in ["END_OF_LIFE", "CAT_12_END_OF_LIFE", "END_OF_LIFE_DISPOSAL", "PRODUCT_RECYCLING"]:
        return GHGScope.SCOPE_3, Scope3Category.CAT_12_END_OF_LIFE, CalculationMethod.AVERAGE_DATA

    # Category 13: Downstream Leased Assets
    if clean_cat in ["DOWNSTREAM_LEASED_ASSETS", "CAT_13_DOWNSTREAM_LEASED_ASSETS", "LEASED_OUT_BUILDINGS"]:
        return GHGScope.SCOPE_3, Scope3Category.CAT_13_DOWNSTREAM_LEASED_ASSETS, CalculationMethod.AVERAGE_DATA

    # Category 14: Franchises
    if clean_cat in ["FRANCHISES", "CAT_14_FRANCHISES", "FRANCHISEE_EMISSIONS"]:
        return GHGScope.SCOPE_3, Scope3Category.CAT_14_FRANCHISES, CalculationMethod.AVERAGE_DATA

    # Category 15: Investments
    if clean_cat in ["INVESTMENTS", "CAT_15_INVESTMENTS", "FINANCED_EMISSIONS", "EQUITY_INVESTMENTS", "PROJECT_FINANCE"]:
        return GHGScope.SCOPE_3, Scope3Category.CAT_15_INVESTMENTS, CalculationMethod.AVERAGE_DATA

    # Fallback to Scope 3 Category 1 if unclassified general operational activity
    return GHGScope.SCOPE_3, Scope3Category.CAT_1_PURCHASED_GOODS, CalculationMethod.AVERAGE_DATA
