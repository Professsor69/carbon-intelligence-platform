"""Unit Normalization Service for Standardizing Activity Data."""

from typing import Tuple


UNIT_CONVERSIONS = {
    # Energy -> kWh
    "kwh": ("kWh", 1.0),
    "kilowatt_hour": ("kWh", 1.0),
    "kilowatt_hours": ("kWh", 1.0),
    "mwh": ("kWh", 1000.0),
    "megawatt_hour": ("kWh", 1000.0),
    "megawatt_hours": ("kWh", 1000.0),
    "gwh": ("kWh", 1000000.0),
    "gj": ("kWh", 277.778),
    "gigajoule": ("kWh", 277.778),
    "gigajoules": ("kWh", 277.778),
    "mj": ("kWh", 0.277778),
    "megajoule": ("kWh", 0.277778),
    "megajoules": ("kWh", 0.277778),
    "therm": ("kWh", 29.3001),
    "therms": ("kWh", 29.3001),

    # Volume / Liquids -> liters
    "l": ("liters", 1.0),
    "liter": ("liters", 1.0),
    "liters": ("liters", 1.0),
    "litre": ("liters", 1.0),
    "litres": ("liters", 1.0),
    "gal": ("liters", 3.78541),
    "gallon": ("liters", 3.78541),
    "gallons": ("liters", 3.78541),
    "us_gal": ("liters", 3.78541),
    "m3": ("liters", 1000.0),
    "cubic_meter": ("liters", 1000.0),
    "cubic_meters": ("liters", 1000.0),

    # Mass -> kg
    "kg": ("kg", 1.0),
    "kilogram": ("kg", 1.0),
    "kilograms": ("kg", 1.0),
    "g": ("kg", 0.001),
    "gram": ("kg", 0.001),
    "grams": ("kg", 0.001),
    "t": ("kg", 1000.0),
    "tonne": ("kg", 1000.0),
    "tonnes": ("kg", 1000.0),
    "metric_ton": ("kg", 1000.0),
    "metric_tons": ("kg", 1000.0),
    "mt": ("kg", 1000.0),
    "lb": ("kg", 0.453592),
    "lbs": ("kg", 0.453592),
    "pound": ("kg", 0.453592),
    "pounds": ("kg", 0.453592),

    # Distance -> km
    "km": ("km", 1.0),
    "kilometer": ("km", 1.0),
    "kilometers": ("km", 1.0),
    "mi": ("km", 1.60934),
    "mile": ("km", 1.60934),
    "miles": ("km", 1.60934),

    # Freight -> tonne-km
    "tonne-km": ("tonne-km", 1.0),
    "tonne_km": ("tonne-km", 1.0),
    "tkm": ("tonne-km", 1.0),
    "ton-mile": ("tonne-km", 1.45997),
    "ton-miles": ("tonne-km", 1.45997),
    "ton_miles": ("tonne-km", 1.45997),
    "kg-km": ("tonne-km", 0.001),
    "kg_km": ("tonne-km", 0.001),
}


def normalize_activity_quantity(quantity: float, unit: str) -> Tuple[float, str]:
    """
    Normalizes a numerical quantity and arbitrary unit into standard canonical unit & quantity.
    Returns (normalized_quantity, canonical_unit).
    """
    cleaned_unit = unit.strip().lower().replace(" ", "_")
    if cleaned_unit in UNIT_CONVERSIONS:
        canonical_unit, multiplier = UNIT_CONVERSIONS[cleaned_unit]
        normalized_qty = round(quantity * multiplier, 6)
        return normalized_qty, canonical_unit

    # Fallback to original unit if not in dictionary
    return round(quantity, 6), unit.strip()
