"""
IPCC Global Warming Potential (GWP) 100-Year Factor Registry.
Adheres strictly to IPCC Assessment Reports (AR6 & AR5) using Decimal arithmetic.
"""

from decimal import Decimal
from typing import Dict, Any, Tuple


# IPCC 100-Year Global Warming Potential values
IPCC_GWPS: Dict[str, Dict[str, Decimal]] = {
    "AR6": {
        "CO2": Decimal("1.0"),
        "CH4": Decimal("27.9"),  # AR6 fossil methane
        "CH4_NON_FOSSIL": Decimal("27.2"),
        "N2O": Decimal("273.0"),
        "SF6": Decimal("25200.0"),
        "NF3": Decimal("17400.0"),
        "HFC-134A": Decimal("1530.0"),
        "R-134A": Decimal("1530.0"),
        "HFC-32": Decimal("771.0"),
        "R-32": Decimal("771.0"),
        "R-410A": Decimal("2256.0"),
        "R-404A": Decimal("4728.0"),
        "R-407C": Decimal("1908.0"),
        "CF4": Decimal("7380.0"),
        "C2F6": Decimal("12400.0"),
    },
    "AR5": {
        "CO2": Decimal("1.0"),
        "CH4": Decimal("28.0"),
        "CH4_NON_FOSSIL": Decimal("28.0"),
        "N2O": Decimal("265.0"),
        "SF6": Decimal("23500.0"),
        "NF3": Decimal("16100.0"),
        "HFC-134A": Decimal("1300.0"),
        "R-134A": Decimal("1300.0"),
        "HFC-32": Decimal("677.0"),
        "R-32": Decimal("677.0"),
        "R-410A": Decimal("1924.0"),
        "R-404A": Decimal("3943.0"),
        "R-407C": Decimal("1774.0"),
        "CF4": Decimal("6630.0"),
        "C2F6": Decimal("11100.0"),
    },
}

SUPPORTED_GWP_VERSIONS = ["AR6", "AR5"]
DEFAULT_GWP_VERSION = "AR6"


def get_gwp(gas: str, version: str = DEFAULT_GWP_VERSION) -> Decimal:
    """Returns the 100-year GWP for a given gas and IPCC assessment version."""
    v = version.upper() if version else DEFAULT_GWP_VERSION
    if v not in IPCC_GWPS:
        raise ValueError(f"Unsupported GWP version '{version}'. Supported: {', '.join(SUPPORTED_GWP_VERSIONS)}.")

    normalized_gas = gas.strip().upper().replace(" ", "_")
    gwp_table = IPCC_GWPS[v]

    if normalized_gas in gwp_table:
        return gwp_table[normalized_gas]

    # Handle standard methane variants
    if "CH4" in normalized_gas or "METHANE" in normalized_gas:
        return gwp_table["CH4"]
    if "N2O" in normalized_gas or "NITROUS" in normalized_gas:
        return gwp_table["N2O"]
    if "CO2" in normalized_gas or "CARBON_DIOXIDE" in normalized_gas:
        return gwp_table["CO2"]

    raise ValueError(f"Unknown greenhouse gas '{gas}' for GWP version '{version}'.")


def convert_gases_to_co2e(
    gas_quantities_kg: Dict[str, Any],
    version: str = DEFAULT_GWP_VERSION,
) -> Tuple[Decimal, Dict[str, Decimal]]:
    """
    Computes total kg CO2e and individual gas CO2e contributions using Decimal arithmetic.
    gas_quantities_kg: Dict mapping gas name (e.g. 'CO2', 'CH4', 'N2O') to mass in kg.
    """
    total_co2e = Decimal("0.0")
    gas_co2e_breakdown: Dict[str, Decimal] = {}

    for gas_name, raw_qty in gas_quantities_kg.items():
        if raw_qty is None:
            continue
        qty_dec = Decimal(str(raw_qty))
        gwp = get_gwp(gas_name, version=version)
        co2e_contrib = qty_dec * gwp
        gas_co2e_breakdown[gas_name.upper()] = co2e_contrib
        total_co2e += co2e_contrib

    return total_co2e, gas_co2e_breakdown
