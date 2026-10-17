from datetime import date, datetime
from typing import Optional, List, Dict, Any
from pydantic import BaseModel, Field, ConfigDict


class EmissionFactorResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    category: str
    activity_type: str
    unit: str
    factor: float
    factor_unit: str
    source: str
    region: str


class PersonalActivityCreate(BaseModel):
    activity_date: date
    category: str = Field(..., description="Category: 'transportation' or 'electricity'")
    activity_type: str = Field(..., description="e.g. 'car', 'bus', 'train', 'grid_electricity', etc.")
    amount: float = Field(..., gt=0, description="Positive numeric quantity consumed or traveled")
    unit: str = Field(..., description="'km' or 'kWh'")
    region: Optional[str] = Field("GLOBAL", description="Region code: 'GLOBAL', 'US', 'UK', 'EU', 'IN'")
    activity_metadata: Optional[Dict[str, Any]] = None


class PersonalActivityUpdate(BaseModel):
    activity_date: Optional[date] = None
    activity_type: Optional[str] = None
    amount: Optional[float] = Field(None, gt=0)
    unit: Optional[str] = None
    region: Optional[str] = None
    activity_metadata: Optional[Dict[str, Any]] = None


class PersonalActivityResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    user_id: str
    activity_date: date
    category: str
    activity_type: str
    amount: float
    unit: str
    scope: Optional[str] = "Scope 1"
    region: Optional[str] = "GLOBAL"
    emission_factor_id: Optional[str] = None
    calculated_emissions_kg: float
    activity_metadata: Optional[Dict[str, Any]] = None
    created_at: datetime
    updated_at: datetime


class TodayCarbonResponse(BaseModel):
    date: date
    total_emissions_kg: float
    activity_count: int


class HistoryDataPoint(BaseModel):
    date: str
    emissions_kg: float


class HistoryCarbonResponse(BaseModel):
    data: List[HistoryDataPoint]
    total_emissions_kg: float
    days: int


class BreakdownCarbonResponse(BaseModel):
    transportation: float
    electricity: float
    total: float
    percentages: Dict[str, float]
