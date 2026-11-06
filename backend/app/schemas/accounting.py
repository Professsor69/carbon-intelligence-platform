from datetime import datetime, date
from typing import List, Dict, Any, Optional
from pydantic import BaseModel, ConfigDict, Field


class CalculationRequest(BaseModel):
    reporting_period: Optional[str] = Field("ALL", description="Reporting period e.g. '2026-03', '2026', or 'ALL'")
    gwp_version: str = Field("AR6", description="IPCC GWP version: AR6 or AR5")
    include_unverified: bool = Field(False, description="Whether to include draft/pending activities")
    execution_notes: Optional[str] = None


class RecalculationRequest(BaseModel):
    reporting_period: str = Field(..., description="Reporting period to recalculate")
    recalculation_reason: str = Field(..., min_length=3, description="Audit justification for recalculation")
    gwp_version: str = Field("AR6", description="IPCC GWP version: AR6 or AR5")


class EmissionsLedgerResponse(BaseModel):
    id: str
    organization_id: str
    unit_id: Optional[str] = None
    activity_record_id: Optional[str] = None
    scope: str
    category: str
    subcategory: Optional[str] = None
    original_quantity: float
    original_unit: str
    normalized_quantity: float
    normalized_unit: str
    emission_factor_id: Optional[str] = None
    emission_factor_version: str
    emission_factor_value: float
    factor_source: Optional[str] = None
    factor_geography: Optional[str] = None
    gwp_version: str
    co2_kg: Optional[float] = None
    ch4_kg: Optional[float] = None
    n2o_kg: Optional[float] = None
    gas_emissions: Optional[Dict[str, Any]] = None
    emissions_kg_co2e: float
    emissions_tco2e: float
    calculation_method: str
    market_based_instrument: Optional[str] = None
    reporting_period: str
    activity_date: date
    calculated_at: datetime
    is_verified: bool
    is_official_inventory: bool
    is_superseded: bool
    superseded_by_id: Optional[str] = None
    recalculation_reason: Optional[str] = None
    calculation_provenance: Optional[Dict[str, Any]] = None

    model_config = ConfigDict(from_attributes=True)


class EmissionsSummaryResponse(BaseModel):
    organization_id: str
    reporting_period: str
    consolidation_method: str
    total_emissions_location_based_tco2e: float
    total_emissions_market_based_tco2e: float
    total_emissions_location_tco2e: Optional[float] = None
    total_emissions_market_tco2e: Optional[float] = None
    scope1_tco2e: float
    scope2_location_tco2e: float
    scope2_market_tco2e: float
    scope3_tco2e: float
    scope1_direct_tco2e: Optional[float] = None
    scope2_location_based_tco2e: Optional[float] = None
    scope2_market_based_tco2e: Optional[float] = None
    scope3_value_chain_tco2e: Optional[float] = None
    scope1_breakdown: Dict[str, float]
    scope2_breakdown: Dict[str, float]
    scope2_location_breakdown: Optional[Dict[str, float]] = None
    scope3_breakdown: Dict[str, float]
    active_ledger_records_count: int


class Scope2ComparisonResponse(BaseModel):
    reporting_period: str
    location_based_tco2e: float
    market_based_tco2e: float
    variance_tco2e: float
    variance_percentage: float
    renewable_ppa_percentage: float
    active_market_instruments: List[str]
    instruments_used: Optional[List[str]] = None
    market_instruments_count: Optional[int] = 0
    methodology_notes: Optional[str] = None


class CalculationRunResponse(BaseModel):
    id: str
    organization_id: str
    reporting_period: str
    scope: str
    consolidation_method: str
    gwp_version: str
    total_activities_processed: int
    total_emissions_tco2e: float
    scope1_tco2e: float
    scope2_location_tco2e: float
    scope2_market_tco2e: float
    scope3_tco2e: float
    status: str
    warnings: Optional[List[Dict[str, Any]]] = None
    execution_notes: Optional[str] = None
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)
