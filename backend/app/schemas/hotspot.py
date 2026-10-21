from typing import List, Optional, Dict
from pydantic import BaseModel, Field


class ActivityBreakdown(BaseModel):
    activity_name: str
    category: str
    scope: str
    emissions_tco2e: float
    percentage_of_department: float
    activity_count: int = 1
    recommended_action: Optional[str] = None


class DepartmentHotspotSummary(BaseModel):
    rank: int
    is_top_3_hotspot: bool
    hotspot_badge: Optional[str] = None  # e.g., "🔥 Top 1 Hotspot", "⚠️ Top 2 Hotspot", "⚡ Top 3 Hotspot"
    department: str
    facility: Optional[str] = None
    total_emissions_tco2e: float
    percentage_of_total: float
    scope1_tco2e: float
    scope2_tco2e: float
    scope3_tco2e: float
    activity_count: int
    intensity_level: str  # "critical", "high", "medium", "low"
    intensity_score: float  # 0.0 to 1.0 (relative to highest department)
    top_contributing_activity: str
    activities_breakdown: List[ActivityBreakdown] = []


class HotspotAnalysisResponse(BaseModel):
    total_enterprise_emissions_tco2e: float
    total_departments_analyzed: int
    top_3_hotspots: List[DepartmentHotspotSummary]
    all_departments_ranked: List[DepartmentHotspotSummary]
    analysis_execution_time_ms: float
    scope_breakdown: Dict[str, float]
    period: str = "2026"
    has_data: bool = True


class CsvUploadResponse(BaseModel):
    records_uploaded: int
    departments_count: int
    total_emissions_tco2e: float
    message: str


# Personal Hotspot Schemas (compatible with existing tests and personal dashboard)
class PersonalHotspotActivityBreakdown(BaseModel):
    activity_type: str
    total_emissions_kg: float
    percentage: float
    activity_count: int


class PersonalHotspotItem(BaseModel):
    category: str
    total_emissions_kg: float
    percentage: float
    activity_count: int
    trend_status: str  # "worsening", "improving", "stable"
    trend_percentage: float
    badge_text: str
    top_activity_type: Optional[str] = None
    activities_breakdown: List[PersonalHotspotActivityBreakdown] = []


class PersonalHotspotsResponse(BaseModel):
    total_emissions_kg: float
    period_days: int
    has_data: bool
    hotspots: List[PersonalHotspotItem]
