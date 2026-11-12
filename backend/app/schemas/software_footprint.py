from datetime import datetime
from typing import Optional, List, Dict, Any
from pydantic import BaseModel, Field


class SoftwareResourceCreate(BaseModel):
    name: str = Field(..., description="Name or identifier of the software resource", min_length=2, max_length=150)
    resource_type: str = Field("SERVER", description="Type: SERVER, DATABASE, or STORAGE")
    cloud_provider: str = Field("AWS", description="Cloud provider: AWS, GCP, AZURE, or ON_PREMISE")
    region: str = Field("us-east-1", description="Hosting region code, e.g., us-east-1, ap-south-1")
    cpu_cores: int = Field(4, ge=1, le=512, description="Number of allocated vCPU cores")
    cpu_utilization_pct: float = Field(40.0, ge=0.0, le=100.0, description="Average CPU utilization percentage (0-100)")
    memory_gb: float = Field(16.0, ge=0.5, le=4096.0, description="Allocated RAM in Gigabytes")
    memory_utilization_pct: float = Field(50.0, ge=0.0, le=100.0, description="Average memory utilization percentage (0-100)")
    storage_gb: float = Field(250.0, ge=1.0, le=1000000.0, description="Storage size in Gigabytes")
    storage_type: str = Field("SSD", description="Storage media type: SSD or HDD")
    notes: Optional[str] = None


class SoftwareResourceUpdate(BaseModel):
    name: Optional[str] = None
    resource_type: Optional[str] = None
    cloud_provider: Optional[str] = None
    region: Optional[str] = None
    cpu_cores: Optional[int] = Field(None, ge=1, le=512)
    cpu_utilization_pct: Optional[float] = Field(None, ge=0.0, le=100.0)
    memory_gb: Optional[float] = Field(None, ge=0.5, le=4096.0)
    memory_utilization_pct: Optional[float] = Field(None, ge=0.0, le=100.0)
    storage_gb: Optional[float] = Field(None, ge=1.0, le=1000000.0)
    storage_type: Optional[str] = None
    notes: Optional[str] = None


class SoftwareMeasurementSnapshot(BaseModel):
    id: str
    resource_id: str
    timestamp: datetime
    cpu_utilization_pct: float
    memory_utilization_pct: float
    storage_gb: float
    daily_compute_kwh: float
    daily_memory_kwh: float
    daily_storage_kwh: float
    daily_total_kwh: float
    pue_applied: float
    grid_emission_factor_kg_per_kwh: float
    daily_emissions_kg: float
    annual_emissions_tco2e: float
    calculation_method: str
    is_latest: bool


class SoftwareResourceResponse(BaseModel):
    id: str
    organization_id: str
    name: str
    resource_type: str
    cloud_provider: str
    region: str
    cpu_cores: int
    cpu_utilization_pct: float
    memory_gb: float
    memory_utilization_pct: float
    storage_gb: float
    storage_type: str
    is_active: bool
    notes: Optional[str]
    created_at: datetime
    updated_at: datetime
    latest_measurement: Optional[SoftwareMeasurementSnapshot] = None


class MeasurementComparisonResponse(BaseModel):
    resource_id: str
    resource_name: str
    before_daily_kwh: float
    after_daily_kwh: float
    delta_daily_kwh: float
    before_annual_tco2e: float
    after_annual_tco2e: float
    delta_annual_tco2e: float
    pct_change: float
    details: Dict[str, Any]


class SoftwareFootprintSummaryResponse(BaseModel):
    total_annual_tco2e: float
    total_daily_kwh: float
    compute_emissions_tco2e: float
    compute_share_pct: float
    memory_emissions_tco2e: float
    memory_share_pct: float
    storage_emissions_tco2e: float
    storage_share_pct: float
    active_resources_count: int
    last_sync_timestamp: Optional[datetime]
    sync_status: str
    methodology_note: str = (
        "Calculated using scientific benchmark models (SPECpower dynamic compute, DDR4/DDR5 memory wattage, "
        "cloud provider PUE, and regional electricity grid emissions). Manually entered utilization metrics are classified as operational estimates."
    )


class HistoricalPoint(BaseModel):
    date: str
    total_tco2e: float
    compute_tco2e: float
    memory_tco2e: float
    storage_tco2e: float


class HistoricalEmissionsResponse(BaseModel):
    history: List[HistoricalPoint]

