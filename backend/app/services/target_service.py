from typing import Optional, List, Dict, Any
from datetime import datetime, timezone
from sqlalchemy.orm import Session
from sqlalchemy import func

from app.models.emissions_ledger import EmissionsLedgerEntry, GHGScope
from app.models.organization_unit import OrganizationUnit
from app.models.strategy import (
    ReductionTarget,
    TargetMilestone,
    TargetType,
    TargetStatus,
    PathwayType,
)
from app.schemas.strategy import (
    TargetCreateRequest,
    TargetResponse,
    TargetListResponse,
    TargetProgressResponse,
    MilestoneItem,
    ScopeProgressItem,
    UnitProgressItem,
)


class TargetService:
    @staticmethod
    def _exclude_scope(scope2_method: str) -> str:
        return (
            GHGScope.SCOPE_2_MARKET.value
            if scope2_method == "LOCATION_BASED"
            else GHGScope.SCOPE_2_LOCATION.value
        )

    @classmethod
    def resolve_baseline_emissions(
        cls,
        db: Session,
        organization_id: str,
        baseline_year: int,
        scope2_method: str = "LOCATION_BASED",
        unit_id: Optional[str] = None,
        scope: Optional[str] = None,
        category: Optional[str] = None,
    ) -> float:
        """
        Deterministically resolve actual baseline emissions from verified Phase 3 ledger entries.
        Enforces strict Scope 2 accounting basis to prevent double counting.
        """
        exclude = cls._exclude_scope(scope2_method)
        query = db.query(func.sum(EmissionsLedgerEntry.emissions_tco2e)).filter(
            EmissionsLedgerEntry.organization_id == organization_id,
            EmissionsLedgerEntry.is_official_inventory == True,
            EmissionsLedgerEntry.is_verified == True,
            EmissionsLedgerEntry.is_superseded == False,
            EmissionsLedgerEntry.scope != exclude,
        )

        # Baseline year matching (period starts with YYYY or activity_date in year)
        query = query.filter(
            func.substr(EmissionsLedgerEntry.reporting_period, 1, 4) == str(baseline_year)
        )

        if unit_id:
            query = query.filter(EmissionsLedgerEntry.unit_id == unit_id)
        if scope and scope != "ALL":
            query = query.filter(EmissionsLedgerEntry.scope == scope)
        if category:
            query = query.filter(EmissionsLedgerEntry.category == category)

        total = query.scalar()
        return round(float(total or 0.0), 4)

    @classmethod
    def create_target(
        cls,
        db: Session,
        organization_id: str,
        user_id: Optional[str],
        req: TargetCreateRequest,
    ) -> ReductionTarget:
        """
        Create a new enterprise reduction target with linear or custom milestone pathways.
        """
        if req.target_year <= req.baseline_year:
            raise ValueError(
                f"Target year ({req.target_year}) must be strictly after baseline year ({req.baseline_year})."
            )

        # 1. Resolve baseline value
        if req.baseline_value is not None and req.baseline_value > 0.0:
            baseline_val = float(req.baseline_value)
        else:
            baseline_val = cls.resolve_baseline_emissions(
                db=db,
                organization_id=organization_id,
                baseline_year=req.baseline_year,
                scope2_method=req.scope2_method,
                unit_id=req.unit_id,
                scope=req.scope,
                category=req.category,
            )

        # For intensity targets, compute intensity per denominator if denominator metric provided
        if req.target_type == TargetType.INTENSITY.value:
            if not req.intensity_metric:
                raise ValueError("intensity_metric is required for INTENSITY reduction targets.")
            # Check unit metadata for denominator if available
            unit_meta: Dict[str, Any] = {}
            if req.unit_id:
                u = db.query(OrganizationUnit).filter(OrganizationUnit.id == req.unit_id).first()
                if u and u.metadata_json:
                    if isinstance(u.metadata_json, str):
                        import json
                        try:
                            unit_meta = json.loads(u.metadata_json)
                        except Exception:
                            unit_meta = {}
                    elif isinstance(u.metadata_json, dict):
                        unit_meta = u.metadata_json
            denominator_val = float(unit_meta.get(req.intensity_metric.lower(), 0.0))
            if denominator_val <= 0.0:
                raise ValueError(
                    f"Valid non-zero denominator '{req.intensity_metric}' not found for unit in baseline period."
                )
            baseline_val = baseline_val / denominator_val

        # 2. Compute target value
        target_val = baseline_val * (1.0 - req.target_reduction_percentage / 100.0)
        target_val = max(0.0, round(target_val, 4))

        # 3. Create target record
        target = ReductionTarget(
            organization_id=organization_id,
            unit_id=req.unit_id,
            name=req.name,
            description=req.description,
            scope=req.scope,
            category=req.category,
            target_type=req.target_type,
            intensity_metric=req.intensity_metric,
            intensity_unit=req.intensity_unit,
            baseline_year=req.baseline_year,
            baseline_period=req.baseline_period or str(req.baseline_year),
            baseline_value=round(baseline_val, 4),
            target_year=req.target_year,
            target_period=req.target_period or str(req.target_year),
            target_reduction_percentage=req.target_reduction_percentage,
            target_value=target_val,
            pathway_type=req.pathway_type,
            status=TargetStatus.ACTIVE.value,
            scope2_method=req.scope2_method,
            metadata_json=req.metadata_json or {},
            created_by_user_id=user_id,
        )
        db.add(target)
        db.flush()

        # 4. Generate milestones
        total_span = req.target_year - req.baseline_year
        if req.pathway_type == PathwayType.CUSTOM_MILESTONES.value and req.custom_milestones:
            for cm in req.custom_milestones:
                exp_pct = cm.expected_reduction_percentage
                exp_emiss = cm.target_emissions_tco2e or max(0.0, baseline_val * (1.0 - exp_pct / 100.0))
                db.add(
                    TargetMilestone(
                        target_id=target.id,
                        milestone_year=cm.milestone_year,
                        expected_reduction_percentage=round(exp_pct, 2),
                        target_emissions_tco2e=round(exp_emiss, 4),
                    )
                )
        else:
            # Linear annual pathway
            for step in range(1, total_span + 1):
                y = req.baseline_year + step
                ratio = step / float(total_span)
                step_pct = req.target_reduction_percentage * ratio
                step_emiss = max(0.0, baseline_val * (1.0 - step_pct / 100.0))
                db.add(
                    TargetMilestone(
                        target_id=target.id,
                        milestone_year=y,
                        expected_reduction_percentage=round(step_pct, 2),
                        target_emissions_tco2e=round(step_emiss, 4),
                    )
                )

        db.commit()
        db.refresh(target)
        return target

    @classmethod
    def get_targets(
        cls,
        db: Session,
        organization_id: str,
        unit_id: Optional[str] = None,
        status: Optional[str] = None,
    ) -> TargetListResponse:
        query = db.query(ReductionTarget).filter(ReductionTarget.organization_id == organization_id)
        if unit_id:
            query = query.filter(ReductionTarget.unit_id == unit_id)
        if status:
            query = query.filter(ReductionTarget.status == status)

        targets = query.order_by(ReductionTarget.target_year.asc()).all()

        # Lookup unit names
        unit_ids = [t.unit_id for t in targets if t.unit_id]
        units_cache = {
            u.id: u.name
            for u in db.query(OrganizationUnit).filter(OrganizationUnit.id.in_(unit_ids)).all()
        } if unit_ids else {}

        items: List[TargetResponse] = []
        for t in targets:
            items.append(
                TargetResponse(
                    id=t.id,
                    organization_id=t.organization_id,
                    unit_id=t.unit_id,
                    unit_name=units_cache.get(t.unit_id) if t.unit_id else "Organization-Wide",
                    name=t.name,
                    description=t.description,
                    scope=t.scope,
                    category=t.category,
                    target_type=t.target_type,
                    intensity_metric=t.intensity_metric,
                    intensity_unit=t.intensity_unit,
                    baseline_year=t.baseline_year,
                    baseline_period=t.baseline_period,
                    baseline_value=t.baseline_value,
                    target_year=t.target_year,
                    target_period=t.target_period,
                    target_reduction_percentage=t.target_reduction_percentage,
                    target_value=t.target_value,
                    pathway_type=t.pathway_type,
                    status=t.status,
                    scope2_method=t.scope2_method,
                    metadata_json=t.metadata_json,
                    created_at=t.created_at,
                    updated_at=t.updated_at,
                    milestones=[
                        MilestoneItem(
                            id=m.id,
                            target_id=m.target_id,
                            milestone_year=m.milestone_year,
                            expected_reduction_percentage=m.expected_reduction_percentage,
                            target_emissions_tco2e=m.target_emissions_tco2e,
                            actual_emissions_tco2e=m.actual_emissions_tco2e,
                            is_achieved=m.is_achieved,
                            metadata_json=m.metadata_json,
                        )
                        for m in t.milestones
                    ],
                )
            )

        return TargetListResponse(
            organization_id=organization_id,
            total_count=len(items),
            targets=items,
        )

    @classmethod
    def get_target_by_id(
        cls,
        db: Session,
        organization_id: str,
        target_id: str,
    ) -> TargetResponse:
        target = db.query(ReductionTarget).filter(
            ReductionTarget.organization_id == organization_id,
            ReductionTarget.id == target_id,
        ).first()
        if not target:
            raise ValueError(f"Target '{target_id}' not found.")

        unit_name = "Organization-Wide"
        if target.unit_id:
            u = db.query(OrganizationUnit).filter(OrganizationUnit.id == target.unit_id).first()
            if u:
                unit_name = u.name

        return TargetResponse(
            id=target.id,
            organization_id=target.organization_id,
            unit_id=target.unit_id,
            unit_name=unit_name,
            name=target.name,
            description=target.description,
            scope=target.scope,
            category=target.category,
            target_type=target.target_type,
            intensity_metric=target.intensity_metric,
            intensity_unit=target.intensity_unit,
            baseline_year=target.baseline_year,
            baseline_period=target.baseline_period,
            baseline_value=target.baseline_value,
            target_year=target.target_year,
            target_period=target.target_period,
            target_reduction_percentage=target.target_reduction_percentage,
            target_value=target.target_value,
            pathway_type=target.pathway_type,
            status=target.status,
            scope2_method=target.scope2_method,
            metadata_json=target.metadata_json,
            created_at=target.created_at,
            updated_at=target.updated_at,
            milestones=[
                MilestoneItem(
                    id=m.id,
                    target_id=m.target_id,
                    milestone_year=m.milestone_year,
                    expected_reduction_percentage=m.expected_reduction_percentage,
                    target_emissions_tco2e=m.target_emissions_tco2e,
                    actual_emissions_tco2e=m.actual_emissions_tco2e,
                    is_achieved=m.is_achieved,
                    metadata_json=m.metadata_json,
                )
                for m in target.milestones
            ],
        )

    @classmethod
    def get_target_progress(
        cls,
        db: Session,
        organization_id: str,
        target_id: str,
        eval_year: Optional[int] = None,
    ) -> TargetProgressResponse:
        """
        Track real performance against target milestones using strictly Phase 3 verified ledger records.
        """
        target = db.query(ReductionTarget).filter(
            ReductionTarget.organization_id == organization_id,
            ReductionTarget.id == target_id,
        ).first()
        if not target:
            raise ValueError(f"Target '{target_id}' not found.")

        # Determine evaluation year
        if not eval_year:
            # Find latest year present in verified ledger or default to baseline + 1
            latest_period = db.query(func.max(EmissionsLedgerEntry.reporting_period)).filter(
                EmissionsLedgerEntry.organization_id == organization_id,
                EmissionsLedgerEntry.is_official_inventory == True,
                EmissionsLedgerEntry.is_verified == True,
                EmissionsLedgerEntry.is_superseded == False,
            ).scalar()
            if latest_period and len(latest_period) >= 4 and latest_period[:4].isdigit():
                eval_year = int(latest_period[:4])
            else:
                eval_year = target.baseline_year + 1

        # Retrieve actual verified emissions for the target's scope in eval_year
        actual_val = cls.resolve_baseline_emissions(
            db=db,
            organization_id=organization_id,
            baseline_year=eval_year,
            scope2_method=target.scope2_method,
            unit_id=target.unit_id,
            scope=target.scope,
            category=target.category,
        )

        # Expected milestone emissions for eval_year
        milestone = next((m for m in target.milestones if m.milestone_year == eval_year), None)
        if milestone:
            expected_emiss = milestone.target_emissions_tco2e
            # Update milestone with actuals
            milestone.actual_emissions_tco2e = actual_val
            milestone.is_achieved = actual_val <= expected_emiss
            db.commit()
        else:
            # Interpolate or use target value if past target year
            if eval_year >= target.target_year:
                expected_emiss = target.target_value
            else:
                span = target.target_year - target.baseline_year
                step = max(0, eval_year - target.baseline_year)
                step_pct = target.target_reduction_percentage * (step / float(span))
                expected_emiss = max(0.0, target.baseline_value * (1.0 - step_pct / 100.0))

        # Metrics
        reduction_achieved = round(target.baseline_value - actual_val, 4)
        reduction_achieved_pct = round(
            (reduction_achieved / target.baseline_value * 100.0) if target.baseline_value > 0 else 0.0,
            2,
        )
        total_target_reduction = target.baseline_value - target.target_value
        target_achievement_pct = round(
            (reduction_achieved / total_target_reduction * 100.0) if total_target_reduction > 0 else 100.0,
            2,
        )
        reduction_remaining = max(0.0, round(actual_val - target.target_value, 4))

        # Status determination
        if actual_val <= target.target_value:
            status = TargetStatus.ACHIEVED.value
        elif actual_val <= expected_emiss * 0.95:
            status = "AHEAD"
        elif actual_val <= expected_emiss:
            status = TargetStatus.ON_TRACK.value
        elif actual_val <= expected_emiss * 1.15:
            status = TargetStatus.BEHIND.value
        else:
            status = TargetStatus.AT_RISK.value

        # Update target status in DB
        target.status = status
        db.commit()

        # Scope Breakdown
        exclude = cls._exclude_scope(target.scope2_method)
        scope_rows = db.query(
            EmissionsLedgerEntry.scope,
            func.sum(EmissionsLedgerEntry.emissions_tco2e).label("scope_total"),
        ).filter(
            EmissionsLedgerEntry.organization_id == organization_id,
            EmissionsLedgerEntry.is_official_inventory == True,
            EmissionsLedgerEntry.is_verified == True,
            EmissionsLedgerEntry.is_superseded == False,
            EmissionsLedgerEntry.scope != exclude,
            func.substr(EmissionsLedgerEntry.reporting_period, 1, 4) == str(eval_year),
        ).group_by(EmissionsLedgerEntry.scope).all()

        scope_items: List[ScopeProgressItem] = []
        for s_scope, s_total in scope_rows:
            # Baseline for that scope
            s_base = cls.resolve_baseline_emissions(
                db=db,
                organization_id=organization_id,
                baseline_year=target.baseline_year,
                scope2_method=target.scope2_method,
                unit_id=target.unit_id,
                scope=s_scope,
            )
            s_curr = round(float(s_total or 0.0), 4)
            s_red = round(s_base - s_curr, 4)
            s_red_pct = round((s_red / s_base * 100.0) if s_base > 0 else 0.0, 2)
            scope_items.append(
                ScopeProgressItem(
                    scope=s_scope,
                    baseline_emissions_tco2e=s_base,
                    current_emissions_tco2e=s_curr,
                    reduction_achieved_tco2e=s_red,
                    reduction_percentage=s_red_pct,
                )
            )

        # Unit Breakdown
        unit_rows = db.query(
            EmissionsLedgerEntry.unit_id,
            func.sum(EmissionsLedgerEntry.emissions_tco2e).label("unit_total"),
        ).filter(
            EmissionsLedgerEntry.organization_id == organization_id,
            EmissionsLedgerEntry.is_official_inventory == True,
            EmissionsLedgerEntry.is_verified == True,
            EmissionsLedgerEntry.is_superseded == False,
            EmissionsLedgerEntry.scope != exclude,
            func.substr(EmissionsLedgerEntry.reporting_period, 1, 4) == str(eval_year),
        ).group_by(EmissionsLedgerEntry.unit_id).all()

        all_units = {
            u.id: u.name
            for u in db.query(OrganizationUnit).filter(OrganizationUnit.organization_id == organization_id).all()
        }

        unit_items: List[UnitProgressItem] = []
        for u_id, u_total in unit_rows:
            u_base = cls.resolve_baseline_emissions(
                db=db,
                organization_id=organization_id,
                baseline_year=target.baseline_year,
                scope2_method=target.scope2_method,
                unit_id=u_id,
            )
            u_curr = round(float(u_total or 0.0), 4)
            unit_items.append(
                UnitProgressItem(
                    unit_id=u_id or "unassigned",
                    unit_name=all_units.get(u_id, "Corporate HQ / Unassigned"),
                    baseline_emissions_tco2e=u_base,
                    current_emissions_tco2e=u_curr,
                    reduction_achieved_tco2e=round(u_base - u_curr, 4),
                )
            )

        return TargetProgressResponse(
            target_id=target.id,
            target_name=target.name,
            organization_id=target.organization_id,
            unit_id=target.unit_id,
            baseline_year=target.baseline_year,
            baseline_emissions_tco2e=target.baseline_value,
            target_year=target.target_year,
            target_emissions_tco2e=target.target_value,
            current_year=eval_year,
            current_actual_emissions_tco2e=actual_val,
            expected_milestone_emissions_tco2e=round(expected_emiss, 4),
            reduction_achieved_tco2e=reduction_achieved,
            reduction_achieved_percentage=reduction_achieved_pct,
            reduction_remaining_tco2e=reduction_remaining,
            target_achievement_percentage=target_achievement_pct,
            status=status,
            scope2_method=target.scope2_method,
            scope_breakdown=scope_items,
            unit_breakdown=unit_items,
            data_source="PHASE_3_VERIFIED_LEDGER_ONLY",
            generated_at=datetime.now(timezone.utc),
        )

    @classmethod
    def delete_target(cls, db: Session, organization_id: str, target_id: str) -> None:
        target = db.query(ReductionTarget).filter(
            ReductionTarget.organization_id == organization_id,
            ReductionTarget.id == target_id,
        ).first()
        if not target:
            raise ValueError(f"Target '{target_id}' not found.")
        db.delete(target)
        db.commit()
