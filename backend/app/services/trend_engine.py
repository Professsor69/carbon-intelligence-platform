from datetime import datetime, timezone
from typing import Optional, List, Dict, Any
from sqlalchemy.orm import Session

from app.models.emissions_ledger import EmissionsLedgerEntry, GHGScope
from app.models.organization_unit import OrganizationUnit
from app.schemas.intelligence import (
    TrendsResponse,
    PeriodTrendPoint,
    IntensityMetric,
)


class TrendEngine:
    @staticmethod
    def _normalize_period(period_str: str, frequency: str) -> str:
        """
        Converts a period string into requested frequency bucket:
        - 'monthly': '2024-03' or falls back to input
        - 'quarterly': '2024-Q1'
        - 'annual': '2024'
        """
        if not period_str:
            return "UNKNOWN"
        p = period_str.strip()

        if frequency == "annual":
            return p[:4]

        if frequency == "quarterly":
            if "-Q" in p:
                return p[:7]
            if len(p) >= 7 and p[4] == "-":
                month = int(p[5:7])
                q = (month - 1) // 3 + 1
                return f"{p[:4]}-Q{q}"
            return p[:4] + "-Q1"

        # default monthly
        if len(p) >= 7 and p[4] == "-":
            return p[:7]
        return p

    @classmethod
    def analyze_trends(
        cls,
        db: Session,
        organization_id: str,
        frequency: str = "monthly",  # monthly, quarterly, annual
        scope: Optional[str] = None,
        unit_id: Optional[str] = None,
        scope2_method: str = "LOCATION_BASED",
        reporting_period: Optional[str] = None,
    ) -> TrendsResponse:
        now = datetime.now(timezone.utc)

        # Normalize Scope 2 accounting basis to prevent double counting
        norm_method = (scope2_method or "LOCATION_BASED").strip().upper()
        if norm_method in ["MARKET", "MARKET_BASED", "SCOPE_2_MARKET"]:
            effective_scope2 = "MARKET_BASED"
            exclude_scope = GHGScope.SCOPE_2_LOCATION.value
        else:
            effective_scope2 = "LOCATION_BASED"
            exclude_scope = GHGScope.SCOPE_2_MARKET.value

        # Query official ledger entries
        query = db.query(EmissionsLedgerEntry).filter(
            EmissionsLedgerEntry.organization_id == organization_id,
            EmissionsLedgerEntry.is_official_inventory == True,
            EmissionsLedgerEntry.is_superseded == False,
        )

        if scope:
            query = query.filter(EmissionsLedgerEntry.scope == scope)
        if unit_id:
            query = query.filter(EmissionsLedgerEntry.unit_id == unit_id)
        if reporting_period:
            query = query.filter(EmissionsLedgerEntry.reporting_period == reporting_period)

        entries = query.all()

        # Group by normalized period
        period_data: Dict[str, Dict[str, Any]] = {}
        unit_period_map: Dict[str, Dict[str, float]] = {}

        for e in entries:
            bucket = cls._normalize_period(e.reporting_period, frequency)
            if bucket not in period_data:
                period_data[bucket] = {
                    "total": 0.0,
                    "scope_1": 0.0,
                    "scope_2_loc": 0.0,
                    "scope_2_mkt": 0.0,
                    "scope_3": 0.0,
                    "categories": {},
                }

            # Track separate scope components
            if e.scope == GHGScope.SCOPE_1.value:
                period_data[bucket]["scope_1"] += e.emissions_tco2e
            elif e.scope == GHGScope.SCOPE_2_LOCATION.value:
                period_data[bucket]["scope_2_loc"] += e.emissions_tco2e
            elif e.scope == GHGScope.SCOPE_2_MARKET.value:
                period_data[bucket]["scope_2_mkt"] += e.emissions_tco2e
            elif e.scope == GHGScope.SCOPE_3.value:
                period_data[bucket]["scope_3"] += e.emissions_tco2e

            # When accumulating total, categories, and unit series, exclude unselected Scope 2 method
            if e.scope != exclude_scope:
                cat = e.category
                period_data[bucket]["categories"][cat] = (
                    period_data[bucket]["categories"].get(cat, 0.0) + e.emissions_tco2e
                )

                # Organizational unit breakdowns
                u_key = e.unit_id or "UNASSIGNED"
                if u_key not in unit_period_map:
                    unit_period_map[u_key] = {}
                unit_period_map[u_key][bucket] = unit_period_map[u_key].get(bucket, 0.0) + e.emissions_tco2e

        # Reconcile total strictly according to chosen accounting basis
        for bucket, d in period_data.items():
            s2_val = d["scope_2_mkt"] if effective_scope2 == "MARKET_BASED" else d["scope_2_loc"]
            d["total"] = d["scope_1"] + s2_val + d["scope_3"]

        # Sort chronologically by period
        sorted_periods = sorted(period_data.keys())
        trends: List[PeriodTrendPoint] = []
        for p in sorted_periods:
            d = period_data[p]
            trends.append(
                PeriodTrendPoint(
                    period=p,
                    total_tco2e=round(d["total"], 4),
                    scope_1_tco2e=round(d["scope_1"], 4),
                    scope_2_location_tco2e=round(d["scope_2_loc"], 4),
                    scope_2_market_tco2e=round(d["scope_2_mkt"], 4),
                    scope_3_tco2e=round(d["scope_3"], 4),
                    category_breakdown={k: round(v, 4) for k, v in d["categories"].items()},
                )
            )

        # Unit comparative series
        units_cache = {}
        if unit_period_map:
            u_ids = [k for k in unit_period_map.keys() if k != "UNASSIGNED"]
            if u_ids:
                units_cache = {u.id: u.name for u in db.query(OrganizationUnit).filter(OrganizationUnit.id.in_(u_ids)).all()}

        unit_breakdowns: Dict[str, List[Dict[str, Any]]] = {}
        for u_key, p_map in unit_period_map.items():
            name = units_cache.get(u_key, "Corporate HQ / Unassigned" if u_key == "UNASSIGNED" else u_key)
            series = [{"period": p, "emissions_tco2e": round(p_map.get(p, 0.0), 4)} for p in sorted_periods]
            unit_breakdowns[name] = series

        # Intensity metrics calculation: ensure denominators are reporting-period-specific
        intensity_metrics: List[IntensityMetric] = []
        total_org_emissions = sum(d["total"] for d in period_data.values()) if period_data else 0.0

        if total_org_emissions > 0 and sorted_periods:
            # Determine target reporting period / year for denominator matching
            sample_period = reporting_period or sorted_periods[-1]
            sample_year = sample_period[:4] if len(sample_period) >= 4 and sample_period[:4].isdigit() else None

            # Collect unit metadata and verify period applicability
            org_meta: Dict[str, Any] = {}
            units = db.query(OrganizationUnit).filter(OrganizationUnit.organization_id == organization_id).all()

            for u in units:
                if not u.metadata_json:
                    continue
                try:
                    if isinstance(u.metadata_json, dict):
                        u_meta = u.metadata_json
                    else:
                        import json
                        u_meta = json.loads(u.metadata_json)

                    # 1. Check for period-specific sub-dictionaries e.g. {"periods": {"2024-Q1": {...}}}
                    if "periods" in u_meta and isinstance(u_meta["periods"], dict):
                        if sample_period in u_meta["periods"]:
                            u_meta = u_meta["periods"][sample_period]
                        elif sample_year and sample_year in u_meta["periods"]:
                            u_meta = u_meta["periods"][sample_year]
                        else:
                            # Denominator not available for this period -> omit
                            continue

                    # 2. Check explicit period/year constraint in metadata
                    applicable_period = u_meta.get("reporting_period") or u_meta.get("applicable_period")
                    applicable_year = str(u_meta.get("applicable_year") or "")

                    if applicable_period and applicable_period != sample_period:
                        # Mismatched period -> do not use current metadata as historical data
                        continue
                    if applicable_year and sample_year and applicable_year != sample_year:
                        # Mismatched year -> omit
                        continue
                    if u_meta.get("is_current_only") is True and reporting_period and reporting_period != "CURRENT":
                        # Current metadata must not be misapplied to past periods without evidence
                        continue

                    for k, val in u_meta.items():
                        if k not in org_meta and val is not None:
                            org_meta[k] = val
                except Exception:
                    pass

            # Calculate intensities only when verified denominators exist
            if org_meta:
                period_label = sample_period if sample_period else None

                # 1. Revenue intensity
                if "revenue_inr" in org_meta and org_meta["revenue_inr"] and float(org_meta["revenue_inr"]) > 0:
                    rev = float(org_meta["revenue_inr"])
                    intensity_metrics.append(
                        IntensityMetric(
                            metric_name="Emissions Intensity by Revenue",
                            denominator_name="Annual Revenue",
                            denominator_unit="Million INR",
                            denominator_value=round(rev / 1_000_000.0, 2),
                            intensity_value=round(total_org_emissions / (rev / 1_000_000.0), 4),
                            intensity_unit="tCO2e / Million INR",
                            reporting_period=period_label,
                        )
                    )

                # 2. Employee Headcount intensity
                if "headcount" in org_meta and org_meta["headcount"] and int(org_meta["headcount"]) > 0:
                    hc = int(org_meta["headcount"])
                    intensity_metrics.append(
                        IntensityMetric(
                            metric_name="Emissions Intensity by Headcount",
                            denominator_name="Full-Time Employees",
                            denominator_unit="Employees",
                            denominator_value=float(hc),
                            intensity_value=round(total_org_emissions / hc, 4),
                            intensity_unit="tCO2e / Employee",
                            reporting_period=period_label,
                        )
                    )

                # 3. Floor Area intensity
                if "floor_area_sqm" in org_meta and org_meta["floor_area_sqm"] and float(org_meta["floor_area_sqm"]) > 0:
                    area = float(org_meta["floor_area_sqm"])
                    intensity_metrics.append(
                        IntensityMetric(
                            metric_name="Emissions Intensity by Facility Area",
                            denominator_name="Facility Floor Area",
                            denominator_unit="sqm",
                            denominator_value=round(area, 2),
                            intensity_value=round(total_org_emissions / area, 4),
                            intensity_unit="tCO2e / sqm",
                            reporting_period=period_label,
                        )
                    )

                # 4. Production Volume intensity
                if "production_units" in org_meta and org_meta["production_units"] and float(org_meta["production_units"]) > 0:
                    prod = float(org_meta["production_units"])
                    intensity_metrics.append(
                        IntensityMetric(
                            metric_name="Emissions Intensity by Production Output",
                            denominator_name="Production Volume",
                            denominator_unit="Metric Tonnes / Units",
                            denominator_value=round(prod, 2),
                            intensity_value=round(total_org_emissions / prod, 4),
                            intensity_unit="tCO2e / Output Unit",
                            reporting_period=period_label,
                        )
                    )

        return TrendsResponse(
            organization_id=organization_id,
            frequency=frequency,
            accounting_basis=effective_scope2,
            trends=trends,
            intensity_metrics=intensity_metrics,
            unit_breakdowns=unit_breakdowns,
            generated_at=now,
        )
