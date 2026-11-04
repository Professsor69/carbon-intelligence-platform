from datetime import datetime, timezone
from typing import Optional, List, Dict, Any
from sqlalchemy.orm import Session
from sqlalchemy import func

from app.models.emissions_ledger import EmissionsLedgerEntry, GHGScope
from app.models.organization_unit import OrganizationUnit
from app.models.activity_record import ActivityRecord
from app.schemas.intelligence import (
    HotspotsResponse,
    ScopeCategoryHotspot,
    UnitHotspot,
    SourceHotspot,
    PeriodVariance,
    ConcentrationMetric,
)


class HotspotEngine:
    @staticmethod
    def _get_previous_period(period: str) -> Optional[str]:
        """
        Computes the logically preceding period string (e.g. 2024-Q2 -> 2024-Q1, 2024-04 -> 2024-03, 2024 -> 2023).
        """
        if not period:
            return None
        # Quarterly format YYYY-QX
        if "-Q" in period:
            parts = period.split("-Q")
            if len(parts) == 2 and parts[0].isdigit() and parts[1].isdigit():
                year = int(parts[0])
                q = int(parts[1])
                if q == 1:
                    return f"{year - 1}-Q4"
                else:
                    return f"{year}-Q{q - 1}"
        # Monthly format YYYY-MM
        if len(period) == 7 and period[4] == "-":
            parts = period.split("-")
            if len(parts) == 2 and parts[0].isdigit() and parts[1].isdigit():
                year = int(parts[0])
                m = int(parts[1])
                if m == 1:
                    return f"{year - 1}-12"
                else:
                    return f"{year}-{m - 1:02d}"
        # Annual format YYYY
        if len(period) == 4 and period.isdigit():
            year = int(period)
            return str(year - 1)
        return None

    @classmethod
    def analyze_hotspots(
        cls,
        db: Session,
        organization_id: str,
        reporting_period: Optional[str] = None,
        unit_id: Optional[str] = None,
        scope2_method: str = "LOCATION_BASED",
    ) -> HotspotsResponse:
        now = datetime.now(timezone.utc)

        # Determine explicit Scope 2 accounting basis to prevent double-counting
        norm_method = (scope2_method or "LOCATION_BASED").strip().upper()
        if norm_method in ["MARKET", "MARKET_BASED", "SCOPE_2_MARKET"]:
            effective_scope2 = "MARKET_BASED"
            exclude_scope = GHGScope.SCOPE_2_LOCATION.value
        else:
            effective_scope2 = "LOCATION_BASED"
            exclude_scope = GHGScope.SCOPE_2_MARKET.value

        # Base query filtered by organization, official ledger status, and strictly one Scope 2 method
        query = db.query(EmissionsLedgerEntry).filter(
            EmissionsLedgerEntry.organization_id == organization_id,
            EmissionsLedgerEntry.is_official_inventory == True,
            EmissionsLedgerEntry.is_superseded == False,
            EmissionsLedgerEntry.scope != exclude_scope,
        )

        if reporting_period:
            query = query.filter(EmissionsLedgerEntry.reporting_period == reporting_period)
        if unit_id:
            query = query.filter(EmissionsLedgerEntry.unit_id == unit_id)

        all_entries = query.all()
        total_emissions = sum(e.emissions_tco2e for e in all_entries)

        if not all_entries or total_emissions <= 0.0:
            return HotspotsResponse(
                organization_id=organization_id,
                reporting_period=reporting_period,
                accounting_basis=effective_scope2,
                total_emissions_tco2e=0.0,
                has_sufficient_data=False,
                data_note="Insufficient official verified emissions ledger entries for hotspot analysis.",
                scope_hotspots=[],
                unit_hotspots=[],
                top_sources=[],
                period_variance=None,
                concentration=None,
                generated_at=now,
            )

        # 1. Scope and Category Aggregation
        cat_map: Dict[tuple, Dict[str, Any]] = {}
        for e in all_entries:
            key = (e.scope, e.category)
            if key not in cat_map:
                cat_map[key] = {"emissions": 0.0, "count": 0}
            cat_map[key]["emissions"] += e.emissions_tco2e
            cat_map[key]["count"] += 1

        sorted_cats = sorted(cat_map.items(), key=lambda x: x[1]["emissions"], reverse=True)
        scope_hotspots: List[ScopeCategoryHotspot] = []
        for rank, ((scope, category), data) in enumerate(sorted_cats, start=1):
            contrib = (data["emissions"] / total_emissions) * 100.0 if total_emissions > 0 else 0.0
            scope_hotspots.append(
                ScopeCategoryHotspot(
                    scope=scope,
                    category=category,
                    emissions_tco2e=round(data["emissions"], 4),
                    percentage_contribution=round(contrib, 2),
                    entries_count=data["count"],
                    rank=rank,
                )
            )

        # 2. Organizational Unit Aggregation
        unit_map: Dict[Optional[str], float] = {}
        for e in all_entries:
            unit_map[e.unit_id] = unit_map.get(e.unit_id, 0.0) + e.emissions_tco2e

        unit_ids = [u_id for u_id in unit_map.keys() if u_id is not None]
        units_db = {u.id: u for u in db.query(OrganizationUnit).filter(OrganizationUnit.id.in_(unit_ids)).all()} if unit_ids else {}

        sorted_units = sorted(unit_map.items(), key=lambda x: x[1], reverse=True)
        unit_hotspots: List[UnitHotspot] = []
        for rank, (u_id, ems) in enumerate(sorted_units, start=1):
            contrib = (ems / total_emissions) * 100.0 if total_emissions > 0 else 0.0
            if u_id and u_id in units_db:
                u_obj = units_db[u_id]
                u_name = u_obj.name
                u_type = u_obj.unit_type
            else:
                u_name = "Corporate HQ / Unassigned"
                u_type = "HEADQUARTERS"

            unit_hotspots.append(
                UnitHotspot(
                    unit_id=u_id,
                    unit_name=u_name,
                    unit_type=u_type,
                    emissions_tco2e=round(ems, 4),
                    percentage_contribution=round(contrib, 2),
                    rank=rank,
                )
            )

        # 3. Largest individual activities / emission sources (Top 10)
        sorted_entries = sorted(all_entries, key=lambda x: x.emissions_tco2e, reverse=True)
        act_ids = [e.activity_record_id for e in sorted_entries[:10] if e.activity_record_id]
        act_db = {a.id: a for a in db.query(ActivityRecord).filter(ActivityRecord.id.in_(act_ids)).all()} if act_ids else {}

        top_sources: List[SourceHotspot] = []
        for e in sorted_entries[:10]:
            act = act_db.get(e.activity_record_id) if e.activity_record_id else None
            source_name = (
                f"{act.facility_name or act.vendor_name or act.fuel_type or act.vehicle_type or act.activity_type}"
                if act
                else (f"{e.category} - {e.subcategory}" if e.subcategory else e.category)
            )
            contrib = (e.emissions_tco2e / total_emissions) * 100.0 if total_emissions > 0 else 0.0
            top_sources.append(
                SourceHotspot(
                    ledger_id=e.id,
                    activity_id=e.activity_record_id,
                    source_name=source_name,
                    scope=e.scope,
                    category=e.category,
                    emissions_tco2e=round(e.emissions_tco2e, 4),
                    percentage_contribution=round(contrib, 2),
                    activity_date=e.activity_date,
                )
            )

        # 4. Period-over-period comparison
        period_variance = None
        if reporting_period:
            prev_period = cls._get_previous_period(reporting_period)
            if prev_period:
                prev_query = db.query(func.coalesce(func.sum(EmissionsLedgerEntry.emissions_tco2e), 0.0)).filter(
                    EmissionsLedgerEntry.organization_id == organization_id,
                    EmissionsLedgerEntry.is_official_inventory == True,
                    EmissionsLedgerEntry.is_superseded == False,
                    EmissionsLedgerEntry.reporting_period == prev_period,
                    EmissionsLedgerEntry.scope != exclude_scope,
                )
                if unit_id:
                    prev_query = prev_query.filter(EmissionsLedgerEntry.unit_id == unit_id)
                prev_sum = float(prev_query.scalar() or 0.0)

                diff = total_emissions - prev_sum
                pct_change = ((diff / prev_sum) * 100.0) if prev_sum > 0 else (100.0 if total_emissions > 0 else 0.0)
                period_variance = PeriodVariance(
                    current_period=reporting_period,
                    previous_period=prev_period,
                    current_emissions_tco2e=round(total_emissions, 4),
                    previous_emissions_tco2e=round(prev_sum, 4),
                    absolute_change_tco2e=round(diff, 4),
                    percentage_change=round(pct_change, 2),
                )

        # 5. Pareto Concentration Ratio (Top 20% sources)
        total_count = len(sorted_entries)
        top_count = max(1, int(total_count * 0.20))
        top_slice = sorted_entries[:top_count]
        top_slice_sum = sum(e.emissions_tco2e for e in top_slice)
        top_20_ratio = (top_slice_sum / total_emissions) * 100.0 if total_emissions > 0 else 0.0

        concentration = ConcentrationMetric(
            top_20_percent_contribution=round(top_20_ratio, 2),
            total_sources_count=total_count,
            top_sources_count=top_count,
            is_concentrated=top_20_ratio >= 70.0,
        )

        return HotspotsResponse(
            organization_id=organization_id,
            reporting_period=reporting_period,
            accounting_basis=effective_scope2,
            total_emissions_tco2e=round(total_emissions, 4),
            has_sufficient_data=True,
            data_note=None,
            scope_hotspots=scope_hotspots,
            unit_hotspots=unit_hotspots,
            top_sources=top_sources,
            period_variance=period_variance,
            concentration=concentration,
            generated_at=now,
        )
