from typing import Optional, List, Dict, Any, Tuple
from datetime import datetime, timezone
from sqlalchemy.orm import Session
from sqlalchemy import func

from app.models.emissions_ledger import EmissionsLedgerEntry, GHGScope
from app.models.organization_unit import OrganizationUnit
from app.models.strategy import (
    DecarbonizationScenario,
    ScenarioIntervention,
    ScenarioVersion,
    ScenarioStatus,
    InterventionType,
)
from app.schemas.strategy import (
    ScenarioCreateRequest,
    InterventionCreateRequest,
    ScenarioResponse,
    ScenarioListResponse,
    InterventionResponse,
    SimulationResult,
    AnnualPathwayPoint,
    ScopeReductionBreakdown,
    OverlapWarning,
    FinancialAssessment,
    ScenarioComparisonItem,
    ScenarioCompareResponse,
    InterventionTemplateItem,
)
from app.services.target_service import TargetService


class SimulationEngine:
    @staticmethod
    def get_intervention_templates() -> List[InterventionTemplateItem]:
        """
        Authoritative library of vetted decarbonization intervention templates.
        """
        return [
            InterventionTemplateItem(
                intervention_type=InterventionType.SOLAR_PV.value,
                title="Rooftop & Ground-Mounted Solar PV",
                description="On-site photovoltaic generation substituting grid electricity purchases.",
                default_scope=GHGScope.SCOPE_2_LOCATION.value,
                default_category="PURCHASED_ELECTRICITY",
                typical_reduction_range="20% - 45% of electricity",
                typical_payback_years="3.5 - 6.0 years",
                required_inputs=["Target organizational unit", "Solar capacity / % electricity offset", "Estimated CAPEX"],
                assumptions_summary="Displaces local grid average emission factor per unit of solar kWh generated.",
            ),
            InterventionTemplateItem(
                intervention_type=InterventionType.RENEWABLE_PPA.value,
                title="Renewable Power Purchase Agreement (PPA)",
                description="Long-term off-site corporate PPA or Green Tariff procurement.",
                default_scope=GHGScope.SCOPE_2_MARKET.value,
                default_category="PURCHASED_ELECTRICITY",
                typical_reduction_range="50% - 100% of electricity",
                typical_payback_years="0.5 - 2.0 years (OPEX structured)",
                required_inputs=["Contracted MWh / % electricity contracted", "PPA tariff vs grid tariff"],
                assumptions_summary="Reduces Scope 2 Market-Based emissions using contractual zero-emission instruments.",
            ),
            InterventionTemplateItem(
                intervention_type=InterventionType.FLEET_ELECTRIFICATION.value,
                title="Commercial Fleet Electrification",
                description="Transition from internal combustion engine (ICE) vehicles to commercial EVs.",
                default_scope=GHGScope.SCOPE_1.value,
                default_category="MOBILE_COMBUSTION",
                typical_reduction_range="30% - 60% of fleet fuel",
                typical_payback_years="4.0 - 7.0 years",
                required_inputs=["Number of vehicles / % fleet electrified", "Charging infrastructure CAPEX"],
                assumptions_summary="Eliminates Scope 1 mobile fuel; shifts energy demand to grid electricity (Scope 2).",
            ),
            InterventionTemplateItem(
                intervention_type=InterventionType.FUEL_SWITCHING.value,
                title="Industrial Fuel Switching",
                description="Replace coal/diesel boilers with biomass, natural gas, or industrial heat pumps.",
                default_scope=GHGScope.SCOPE_1.value,
                default_category="STATIONARY_COMBUSTION",
                typical_reduction_range="25% - 50% of thermal emissions",
                typical_payback_years="2.5 - 5.5 years",
                required_inputs=["Current fuel type", "Target substitute fuel", "Boiler retrofit CAPEX"],
                assumptions_summary="Calculated using stoichiometric factor differentials between legacy and new fuel.",
            ),
            InterventionTemplateItem(
                intervention_type=InterventionType.BOILER_EFFICIENCY.value,
                title="Boiler Tuning & Waste Heat Recovery",
                description="Install economizers, preheaters, and oxygen-trim control systems on boilers.",
                default_scope=GHGScope.SCOPE_1.value,
                default_category="STATIONARY_COMBUSTION",
                typical_reduction_range="10% - 25% of boiler fuel",
                typical_payback_years="1.2 - 3.0 years",
                required_inputs=["Boiler capacity", "Waste heat economizer CAPEX"],
                assumptions_summary="Reduces required fuel input by capturing exhaust thermal energy.",
            ),
            InterventionTemplateItem(
                intervention_type=InterventionType.ENERGY_EFFICIENCY.value,
                title="HVAC & Facility Energy Efficiency",
                description="VFD installations, chiller optimization, LED retrofits, and building envelope sealing.",
                default_scope=GHGScope.SCOPE_2_LOCATION.value,
                default_category="PURCHASED_ELECTRICITY",
                typical_reduction_range="15% - 30% of building load",
                typical_payback_years="2.0 - 4.5 years",
                required_inputs=["Facility floor area", "Equipment retrofit schedule", "CAPEX"],
                assumptions_summary="Reduces base electricity consumption across operational operating hours.",
            ),
            InterventionTemplateItem(
                intervention_type=InterventionType.BUSINESS_TRAVEL_REDUCTION.value,
                title="Corporate Travel Virtual Policy & Rail Shift",
                description="Virtual collaboration mandates and shifting domestic flights < 500km to rail.",
                default_scope=GHGScope.SCOPE_3.value,
                default_category="CAT_6_BUSINESS_TRAVEL",
                typical_reduction_range="20% - 40% of travel emissions",
                typical_payback_years="Immediate (OPEX reduction)",
                required_inputs=["Target % travel avoided", "Travel policy compliance target"],
                assumptions_summary="Directly scales down Scope 3 Category 6 passenger-km and spend.",
            ),
            InterventionTemplateItem(
                intervention_type=InterventionType.EMPLOYEE_COMMUTING.value,
                title="Hybrid Work & EV Commuting Incentive",
                description="Work-from-home policy and corporate workplace EV charging subsidies.",
                default_scope=GHGScope.SCOPE_3.value,
                default_category="CAT_7_EMPLOYEE_COMMUTING",
                typical_reduction_range="15% - 35% of commuting",
                typical_payback_years="Immediate (OPEX savings)",
                required_inputs=["Remote work days per week", "Workplace charging subsidies"],
                assumptions_summary="Reduces passenger vehicle commuting trips and mileage.",
            ),
            InterventionTemplateItem(
                intervention_type=InterventionType.SUPPLIER_DECARBONIZATION.value,
                title="Top Tier-1 Supplier Clean Energy Engagement",
                description="Engage high-emission suppliers to adopt renewable electricity and report primary factors.",
                default_scope=GHGScope.SCOPE_3.value,
                default_category="CAT_1_PURCHASED_GOODS",
                typical_reduction_range="10% - 25% of purchased goods",
                typical_payback_years="2.0 - 5.0 years",
                required_inputs=["Top 20 supplier spend coverage", "Supplier engagement timeline"],
                assumptions_summary="Substitutes industry-average factors with verified supplier primary factors.",
            ),
            InterventionTemplateItem(
                intervention_type=InterventionType.WASTE_REDUCTION.value,
                title="Zero-Waste-to-Landfill & Composting",
                description="Divert organic and recyclable waste from municipal landfills to circular recycling.",
                default_scope=GHGScope.SCOPE_3.value,
                default_category="CAT_5_WASTE_GENERATED",
                typical_reduction_range="25% - 50% of waste emissions",
                typical_payback_years="1.0 - 3.0 years",
                required_inputs=["Waste diversion target %", "Segregation audit frequency"],
                assumptions_summary="Avoids landfill anaerobic methane generation emission factors.",
            ),
            InterventionTemplateItem(
                intervention_type=InterventionType.CUSTOM.value,
                title="Custom Decarbonization Intervention",
                description="User-defined technology, efficiency, or operational abatement intervention.",
                default_scope=GHGScope.SCOPE_1.value,
                default_category="STATIONARY_COMBUSTION",
                typical_reduction_range="Configurable",
                typical_payback_years="Configurable",
                required_inputs=["Scope", "Category", "Reduction %", "Timeline", "Financials"],
                assumptions_summary="User-documented technical assumptions and boundary parameters.",
            ),
        ]

    @classmethod
    def resolve_intervention_baseline(
        cls,
        db: Session,
        organization_id: str,
        baseline_year: int,
        scope2_method: str,
        scope: str,
        category: str,
        unit_id: Optional[str] = None,
    ) -> Tuple[float, bool, Optional[str]]:
        """
        Resolve eligible baseline emissions from Phase 3 verified ledger.
        Never fabricates baseline; returns eligibility flag and reason if baseline is zero.
        """
        baseline = TargetService.resolve_baseline_emissions(
            db=db,
            organization_id=organization_id,
            baseline_year=baseline_year,
            scope2_method=scope2_method,
            unit_id=unit_id,
            scope=scope,
            category=category,
        )

        if baseline <= 0.0001:
            return (
                0.0,
                False,
                f"No verified baseline emissions recorded for {scope} - {category} in baseline year {baseline_year}.",
            )

        return (baseline, True, None)

    @classmethod
    def calculate_non_overlapping_reductions(
        cls,
        interventions: List[ScenarioIntervention],
    ) -> Tuple[Dict[str, float], List[OverlapWarning]]:
        """
        CRITICAL INVARIANT: Double-Counting Prevention.
        Identifies overlapping interventions targeting the exact same (unit_id, scope, category) pool.
        Applies sequential residual baseline abatement:
        Reduction_1 = Baseline * r1
        Reduction_2 = (Baseline - Reduction_1) * r2
        Guarantees combined reductions never exceed 100% of baseline emissions.
        """
        # Group by pool: (unit_id or "ALL", scope, category)
        pools: Dict[Tuple[str, str, str], List[ScenarioIntervention]] = {}
        for itv in interventions:
            if not itv.is_eligible:
                continue
            key = (itv.unit_id or "ALL", itv.scope, itv.category)
            pools.setdefault(key, []).append(itv)

        adjusted_reductions: Dict[str, float] = {}
        warnings: List[OverlapWarning] = []

        for (u_key, scope, category), itv_list in pools.items():
            baseline = itv_list[0].baseline_emissions_tco2e
            if len(itv_list) == 1:
                itv = itv_list[0]
                red = round(baseline * (itv.reduction_percentage / 100.0), 4)
                adjusted_reductions[itv.id] = red
                continue

            # Sort interventions by start_year, then created_at
            itv_list.sort(key=lambda x: (x.start_year, x.created_at or datetime.min))

            residual_baseline = baseline
            nominal_total = 0.0
            adjusted_total = 0.0

            for itv in itv_list:
                nom_red = round(baseline * (itv.reduction_percentage / 100.0), 4)
                nominal_total += nom_red

                # Sequential residual application
                adj_red = round(residual_baseline * (itv.reduction_percentage / 100.0), 4)
                adj_red = min(adj_red, residual_baseline)
                adjusted_reductions[itv.id] = adj_red
                adjusted_total += adj_red
                residual_baseline = max(0.0, residual_baseline - adj_red)

            diff = round(nominal_total - adjusted_total, 4)
            if diff > 0.0001:
                warnings.append(
                    OverlapWarning(
                        scope=scope,
                        category=category,
                        unit_id=None if u_key == "ALL" else u_key,
                        interventions_involved=[itv.name for itv in itv_list],
                        nominal_reduction_tco2e=nominal_total,
                        adjusted_reduction_tco2e=adjusted_total,
                        overlap_difference_tco2e=diff,
                        explanation=(
                            f"Multiple interventions target the same {scope} / {category} emissions pool. "
                            f"Sequential residual abatement applied: nominal sum of {nominal_total:.2f} tCO2e was "
                            f"adjusted to {adjusted_total:.2f} tCO2e, eliminating {diff:.2f} tCO2e of double counting."
                        ),
                    )
                )

        return adjusted_reductions, warnings

    @classmethod
    def calculate_financial_assessment(
        cls,
        interventions: List[ScenarioIntervention],
        currency: str,
        baseline_year: int,
        target_year: int,
        cumulative_tco2e_avoided: float,
    ) -> FinancialAssessment:
        """
        Calculates CAPEX, Payback, NPV, and Cost/tCO2e avoided ONLY when inputs are provided.
        Never fabricates financial inputs or returns.
        """
        if not interventions:
            return FinancialAssessment(
                currency=currency,
                is_complete=False,
                missing_inputs=["No interventions configured"],
            )

        missing_inputs: List[str] = []
        has_capex = False
        has_savings = False
        total_capex = 0.0
        total_annual_savings = 0.0
        total_annual_cost = 0.0

        for itv in interventions:
            if not itv.is_eligible:
                continue
            if itv.capex is not None:
                total_capex += itv.capex
                has_capex = True
            else:
                missing_inputs.append(f"CAPEX for '{itv.name}'")

            if itv.annual_opex_savings is not None:
                total_annual_savings += itv.annual_opex_savings
                has_savings = True
            else:
                missing_inputs.append(f"Annual OPEX savings for '{itv.name}'")

            if itv.annual_opex_cost is not None:
                total_annual_cost += itv.annual_opex_cost

        is_complete = len(missing_inputs) == 0
        net_annual_savings = (total_annual_savings - total_annual_cost) if has_savings else None

        # Payback period
        payback: Optional[float] = None
        if has_capex and net_annual_savings is not None and net_annual_savings > 0.0001:
            payback = round(total_capex / net_annual_savings, 2)

        # NPV
        npv: Optional[float] = None
        duration = max(1, target_year - baseline_year)
        # Check discount rate across interventions or default to None
        rates = [itv.discount_rate for itv in interventions if itv.discount_rate is not None]
        avg_discount_rate = rates[0] if rates else None

        if has_capex and net_annual_savings is not None and avg_discount_rate is not None:
            # -CAPEX + sum_{t=1}^T (CF / (1 + d)^t)
            pv_cashflows = sum(
                net_annual_savings / ((1.0 + avg_discount_rate) ** t)
                for t in range(1, duration + 1)
            )
            npv = round(pv_cashflows - total_capex, 2)

        # Cost per tCO2e avoided (Marginal Abatement Cost)
        cost_per_tco2e: Optional[float] = None
        if has_capex and net_annual_savings is not None and cumulative_tco2e_avoided > 0.0001:
            net_lifetime_cost = total_capex - (duration * net_annual_savings)
            cost_per_tco2e = round(net_lifetime_cost / cumulative_tco2e_avoided, 2)

        # Carbon Price Sensitivity
        sensitivity_scenarios: List[Dict[str, Any]] = []
        if cumulative_tco2e_avoided > 0.0001:
            # Standard price tiers based on currency
            base_p = 1500.0 if currency == "INR" else 20.0
            tiers = [
                ("Conservative Carbon Value", base_p),
                ("Moderate Carbon Value", base_p * 1.5),
                ("Aggressive Carbon Value", base_p * 2.5),
            ]
            for label, price in tiers:
                val = round(cumulative_tco2e_avoided * price, 2)
                sensitivity_scenarios.append(
                    {
                        "scenario_name": label,
                        "carbon_price": price,
                        "currency": currency,
                        "total_carbon_value_saved": val,
                    }
                )

        return FinancialAssessment(
            currency=currency,
            is_complete=is_complete,
            missing_inputs=missing_inputs,
            total_capex=round(total_capex, 2) if has_capex else None,
            total_annual_opex_savings=round(total_annual_savings, 2) if has_savings else None,
            total_annual_opex_cost=round(total_annual_cost, 2) if total_annual_cost > 0 else None,
            net_annual_savings=round(net_annual_savings, 2) if net_annual_savings is not None else None,
            payback_period_years=payback,
            npv=npv,
            discount_rate_applied=avg_discount_rate,
            cumulative_tco2e_avoided=round(cumulative_tco2e_avoided, 4),
            cost_per_tco2e_avoided=cost_per_tco2e,
            carbon_price_sensitivity=sensitivity_scenarios,
        )

    @classmethod
    def run_simulation(
        cls,
        db: Session,
        scenario: DecarbonizationScenario,
    ) -> SimulationResult:
        """
        Deterministic simulation of the scenario pathway from baseline_year to target_year.
        Enforces double-counting prevention, non-negative bounds, and transparent separation.
        """
        # 1. Total baseline footprint for the organization
        total_baseline = TargetService.resolve_baseline_emissions(
            db=db,
            organization_id=scenario.organization_id,
            baseline_year=scenario.baseline_year,
            scope2_method=scenario.scope2_method,
            unit_id=scenario.unit_id,
        )

        interventions = list(scenario.interventions)

        # 2. Re-verify intervention baseline and eligibility against verified ledger
        for itv in interventions:
            base, eligible, reason = cls.resolve_intervention_baseline(
                db=db,
                organization_id=scenario.organization_id,
                baseline_year=scenario.baseline_year,
                scope2_method=scenario.scope2_method,
                scope=itv.scope,
                category=itv.category,
                unit_id=itv.unit_id or scenario.unit_id,
            )
            itv.baseline_emissions_tco2e = base
            itv.is_eligible = eligible
            itv.eligibility_reason = reason

        # 3. Double-counting prevention
        adj_reductions, overlap_warnings = cls.calculate_non_overlapping_reductions(interventions)

        # Update intervention reduction metrics
        for itv in interventions:
            if itv.is_eligible and itv.id in adj_reductions:
                itv.annual_reduction_tco2e = adj_reductions[itv.id]
                # Ramp active years
                active_years = max(1, scenario.target_year - itv.start_year + 1)
                itv.cumulative_reduction_tco2e = round(adj_reductions[itv.id] * active_years, 4)
            else:
                itv.annual_reduction_tco2e = 0.0
                itv.cumulative_reduction_tco2e = 0.0

        db.commit()

        # 4. Generate annual pathway
        pathway: List[AnnualPathwayPoint] = []
        cumulative_avoided = 0.0

        for y in range(scenario.baseline_year, scenario.target_year + 1):
            if y == scenario.baseline_year:
                pathway.append(
                    AnnualPathwayPoint(
                        year=y,
                        baseline_emissions_tco2e=total_baseline,
                        simulated_emissions_tco2e=total_baseline,
                        annual_reduction_tco2e=0.0,
                        cumulative_reduction_tco2e=0.0,
                        active_interventions_count=0,
                    )
                )
                continue

            year_red = 0.0
            active_count = 0

            for itv in interventions:
                if not itv.is_eligible:
                    continue
                if y < itv.start_year:
                    continue

                active_count += 1
                full_red = adj_reductions.get(itv.id, 0.0)

                if y >= itv.completion_year:
                    ramp = 1.0
                else:
                    total_ramp_span = max(1, itv.completion_year - itv.start_year + 1)
                    step = y - itv.start_year + 1
                    ramp = step / float(total_ramp_span)

                year_red += full_red * ramp

            year_red = min(year_red, total_baseline)
            cumulative_avoided += year_red
            sim_emiss = max(0.0, round(total_baseline - year_red, 4))

            pathway.append(
                AnnualPathwayPoint(
                    year=y,
                    baseline_emissions_tco2e=total_baseline,
                    simulated_emissions_tco2e=sim_emiss,
                    annual_reduction_tco2e=round(year_red, 4),
                    cumulative_reduction_tco2e=round(cumulative_avoided, 4),
                    active_interventions_count=active_count,
                )
            )

        target_year_point = pathway[-1]
        target_sim_emiss = target_year_point.simulated_emissions_tco2e
        total_annual_red = target_year_point.annual_reduction_tco2e
        total_cum_red = target_year_point.cumulative_reduction_tco2e
        red_pct = round(
            (total_annual_red / total_baseline * 100.0) if total_baseline > 0 else 0.0,
            2,
        )

        # 5. Scope Breakdown
        exclude = TargetService._exclude_scope(scenario.scope2_method)
        scope_rows = db.query(
            EmissionsLedgerEntry.scope,
            func.sum(EmissionsLedgerEntry.emissions_tco2e).label("scope_total"),
        ).filter(
            EmissionsLedgerEntry.organization_id == scenario.organization_id,
            EmissionsLedgerEntry.is_official_inventory == True,
            EmissionsLedgerEntry.is_verified == True,
            EmissionsLedgerEntry.is_superseded == False,
            EmissionsLedgerEntry.scope != exclude,
            func.substr(EmissionsLedgerEntry.reporting_period, 1, 4) == str(scenario.baseline_year),
        ).group_by(EmissionsLedgerEntry.scope).all()

        scope_breakdown: List[ScopeReductionBreakdown] = []
        for s_scope, s_tot in scope_rows:
            s_base = float(s_tot or 0.0)
            # Find all interventions in this scope
            s_red = sum(
                adj_reductions.get(itv.id, 0.0)
                for itv in interventions
                if itv.is_eligible and itv.scope == s_scope
            )
            s_red = min(s_red, s_base)
            s_sim = max(0.0, s_base - s_red)
            s_pct = round((s_red / s_base * 100.0) if s_base > 0 else 0.0, 2)
            scope_breakdown.append(
                ScopeReductionBreakdown(
                    scope=s_scope,
                    baseline_emissions_tco2e=round(s_base, 4),
                    simulated_emissions_tco2e=round(s_sim, 4),
                    reduction_tco2e=round(s_red, 4),
                    reduction_percentage=s_pct,
                )
            )

        # 6. Financial Assessment
        fin_assess = cls.calculate_financial_assessment(
            interventions=interventions,
            currency=scenario.currency,
            baseline_year=scenario.baseline_year,
            target_year=scenario.target_year,
            cumulative_tco2e_avoided=total_cum_red,
        )

        return SimulationResult(
            scenario_id=scenario.id,
            scenario_name=scenario.name,
            organization_id=scenario.organization_id,
            scope2_method=scenario.scope2_method,
            baseline_year=scenario.baseline_year,
            target_year=scenario.target_year,
            baseline_emissions_tco2e=round(total_baseline, 4),
            target_year_simulated_emissions_tco2e=target_sim_emiss,
            total_annual_reduction_tco2e=total_annual_red,
            total_cumulative_reduction_tco2e=total_cum_red,
            reduction_percentage=red_pct,
            pathway=pathway,
            scope_breakdown=scope_breakdown,
            category_breakdown=[],
            overlaps_detected=overlap_warnings,
            financial_assessment=fin_assess,
            interventions_count=len(interventions),
            generated_at=datetime.now(timezone.utc),
        )

    # ── CRUD Operations ────────────────────────────────────────────────────────

    @classmethod
    def create_scenario(
        cls,
        db: Session,
        organization_id: str,
        user_id: Optional[str],
        req: ScenarioCreateRequest,
    ) -> DecarbonizationScenario:
        if req.target_year <= req.baseline_year:
            raise ValueError(
                f"Target year ({req.target_year}) must be strictly after baseline year ({req.baseline_year})."
            )

        scenario = DecarbonizationScenario(
            organization_id=organization_id,
            unit_id=req.unit_id,
            name=req.name,
            description=req.description,
            baseline_year=req.baseline_year,
            target_year=req.target_year,
            scope2_method=req.scope2_method,
            status=ScenarioStatus.ACTIVE.value,
            currency=req.currency,
            current_version=1,
            metadata_json=req.metadata_json or {},
            created_by_user_id=user_id,
        )
        db.add(scenario)
        db.flush()

        if req.interventions:
            for itv_req in req.interventions:
                cls.add_intervention(
                    db=db,
                    organization_id=organization_id,
                    scenario_id=scenario.id,
                    req=itv_req,
                    commit=False,
                )

        db.commit()
        db.refresh(scenario)
        return scenario

    @classmethod
    def add_intervention(
        cls,
        db: Session,
        organization_id: str,
        scenario_id: str,
        req: InterventionCreateRequest,
        commit: bool = True,
    ) -> ScenarioIntervention:
        scenario = db.query(DecarbonizationScenario).filter(
            DecarbonizationScenario.organization_id == organization_id,
            DecarbonizationScenario.id == scenario_id,
        ).first()
        if not scenario:
            raise ValueError(f"Scenario '{scenario_id}' not found.")

        # Baseline resolution from Phase 3 verified ledger
        base, eligible, reason = cls.resolve_intervention_baseline(
            db=db,
            organization_id=organization_id,
            baseline_year=scenario.baseline_year,
            scope2_method=scenario.scope2_method,
            scope=req.scope,
            category=req.category,
            unit_id=req.unit_id or scenario.unit_id,
        )

        annual_red = round(base * (req.reduction_percentage / 100.0), 4) if eligible else 0.0
        active_years = max(1, scenario.target_year - req.start_year + 1)
        cum_red = round(annual_red * active_years, 4)

        # Financial metrics per intervention
        payback: Optional[float] = None
        if req.capex is not None and req.annual_opex_savings is not None:
            net_save = req.annual_opex_savings - (req.annual_opex_cost or 0.0)
            if net_save > 0.0001:
                payback = round(req.capex / net_save, 2)

        itv = ScenarioIntervention(
            scenario_id=scenario_id,
            organization_id=organization_id,
            unit_id=req.unit_id or scenario.unit_id,
            name=req.name,
            intervention_type=req.intervention_type,
            scope=req.scope,
            category=req.category,
            start_year=req.start_year,
            completion_year=req.completion_year,
            baseline_emissions_tco2e=base,
            reduction_percentage=req.reduction_percentage,
            annual_reduction_tco2e=annual_red,
            cumulative_reduction_tco2e=cum_red,
            capex=req.capex,
            annual_opex_savings=req.annual_opex_savings,
            annual_opex_cost=req.annual_opex_cost,
            carbon_price_per_tco2e=req.carbon_price_per_tco2e,
            discount_rate=req.discount_rate,
            payback_period_years=payback,
            is_eligible=eligible,
            eligibility_reason=reason,
            assumptions_json=req.assumptions_json or {},
        )
        db.add(itv)
        if commit:
            db.commit()
            db.refresh(itv)
        return itv

    @classmethod
    def delete_intervention(
        cls,
        db: Session,
        organization_id: str,
        scenario_id: str,
        intervention_id: str,
    ) -> None:
        itv = db.query(ScenarioIntervention).filter(
            ScenarioIntervention.organization_id == organization_id,
            ScenarioIntervention.scenario_id == scenario_id,
            ScenarioIntervention.id == intervention_id,
        ).first()
        if not itv:
            raise ValueError(f"Intervention '{intervention_id}' not found.")
        db.delete(itv)
        db.commit()

    @classmethod
    def get_scenarios(
        cls,
        db: Session,
        organization_id: str,
        unit_id: Optional[str] = None,
        status: Optional[str] = None,
    ) -> ScenarioListResponse:
        query = db.query(DecarbonizationScenario).filter(
            DecarbonizationScenario.organization_id == organization_id
        )
        if unit_id:
            query = query.filter(DecarbonizationScenario.unit_id == unit_id)
        if status:
            query = query.filter(DecarbonizationScenario.status == status)

        scenarios = query.order_by(DecarbonizationScenario.created_at.desc()).all()

        unit_ids = [s.unit_id for s in scenarios if s.unit_id]
        units_cache = {
            u.id: u.name
            for u in db.query(OrganizationUnit).filter(OrganizationUnit.id.in_(unit_ids)).all()
        } if unit_ids else {}

        items: List[ScenarioResponse] = []
        for s in scenarios:
            items.append(
                ScenarioResponse(
                    id=s.id,
                    organization_id=s.organization_id,
                    unit_id=s.unit_id,
                    unit_name=units_cache.get(s.unit_id, "Organization-Wide"),
                    name=s.name,
                    description=s.description,
                    baseline_year=s.baseline_year,
                    target_year=s.target_year,
                    scope2_method=s.scope2_method,
                    status=s.status,
                    currency=s.currency,
                    current_version=s.current_version,
                    metadata_json=s.metadata_json,
                    created_at=s.created_at,
                    updated_at=s.updated_at,
                    interventions=[
                        InterventionResponse(
                            id=i.id,
                            scenario_id=i.scenario_id,
                            organization_id=i.organization_id,
                            unit_id=i.unit_id,
                            unit_name=units_cache.get(i.unit_id, "Corporate HQ / Unassigned"),
                            name=i.name,
                            intervention_type=i.intervention_type,
                            scope=i.scope,
                            category=i.category,
                            start_year=i.start_year,
                            completion_year=i.completion_year,
                            baseline_emissions_tco2e=i.baseline_emissions_tco2e,
                            reduction_percentage=i.reduction_percentage,
                            annual_reduction_tco2e=i.annual_reduction_tco2e,
                            cumulative_reduction_tco2e=i.cumulative_reduction_tco2e,
                            capex=i.capex,
                            annual_opex_savings=i.annual_opex_savings,
                            annual_opex_cost=i.annual_opex_cost,
                            carbon_price_per_tco2e=i.carbon_price_per_tco2e,
                            discount_rate=i.discount_rate,
                            payback_period_years=i.payback_period_years,
                            npv=i.npv,
                            cost_per_tco2e_avoided=i.cost_per_tco2e_avoided,
                            is_eligible=i.is_eligible,
                            eligibility_reason=i.eligibility_reason,
                            assumptions_json=i.assumptions_json,
                            created_at=i.created_at,
                        )
                        for i in s.interventions
                    ],
                )
            )

        return ScenarioListResponse(
            organization_id=organization_id,
            total_count=len(items),
            scenarios=items,
        )

    @classmethod
    def get_scenario_by_id(
        cls,
        db: Session,
        organization_id: str,
        scenario_id: str,
        include_simulation: bool = True,
    ) -> ScenarioResponse:
        scenario = db.query(DecarbonizationScenario).filter(
            DecarbonizationScenario.organization_id == organization_id,
            DecarbonizationScenario.id == scenario_id,
        ).first()
        if not scenario:
            raise ValueError(f"Scenario '{scenario_id}' not found.")

        sim_res = cls.run_simulation(db=db, scenario=scenario) if include_simulation else None

        unit_name = "Organization-Wide"
        if scenario.unit_id:
            u = db.query(OrganizationUnit).filter(OrganizationUnit.id == scenario.unit_id).first()
            if u:
                unit_name = u.name

        return ScenarioResponse(
            id=scenario.id,
            organization_id=scenario.organization_id,
            unit_id=scenario.unit_id,
            unit_name=unit_name,
            name=scenario.name,
            description=scenario.description,
            baseline_year=scenario.baseline_year,
            target_year=scenario.target_year,
            scope2_method=scenario.scope2_method,
            status=scenario.status,
            currency=scenario.currency,
            current_version=scenario.current_version,
            metadata_json=scenario.metadata_json,
            created_at=scenario.created_at,
            updated_at=scenario.updated_at,
            interventions=[
                InterventionResponse(
                    id=i.id,
                    scenario_id=i.scenario_id,
                    organization_id=i.organization_id,
                    unit_id=i.unit_id,
                    unit_name="Corporate HQ / Unassigned",
                    name=i.name,
                    intervention_type=i.intervention_type,
                    scope=i.scope,
                    category=i.category,
                    start_year=i.start_year,
                    completion_year=i.completion_year,
                    baseline_emissions_tco2e=i.baseline_emissions_tco2e,
                    reduction_percentage=i.reduction_percentage,
                    annual_reduction_tco2e=i.annual_reduction_tco2e,
                    cumulative_reduction_tco2e=i.cumulative_reduction_tco2e,
                    capex=i.capex,
                    annual_opex_savings=i.annual_opex_savings,
                    annual_opex_cost=i.annual_opex_cost,
                    carbon_price_per_tco2e=i.carbon_price_per_tco2e,
                    discount_rate=i.discount_rate,
                    payback_period_years=i.payback_period_years,
                    npv=i.npv,
                    cost_per_tco2e_avoided=i.cost_per_tco2e_avoided,
                    is_eligible=i.is_eligible,
                    eligibility_reason=i.eligibility_reason,
                    assumptions_json=i.assumptions_json,
                    created_at=i.created_at,
                )
                for i in scenario.interventions
            ],
            simulation_result=sim_res,
        )

    @classmethod
    def create_scenario_version(
        cls,
        db: Session,
        organization_id: str,
        scenario_id: str,
        user_id: Optional[str],
        name: str,
        description: Optional[str] = None,
    ) -> ScenarioVersion:
        """
        Creates an immutable frozen snapshot of a scenario version for reproducibility.
        """
        scenario = db.query(DecarbonizationScenario).filter(
            DecarbonizationScenario.organization_id == organization_id,
            DecarbonizationScenario.id == scenario_id,
        ).first()
        if not scenario:
            raise ValueError(f"Scenario '{scenario_id}' not found.")

        sim = cls.run_simulation(db=db, scenario=scenario)

        snapshot = {
            "scenario_metadata": {
                "id": scenario.id,
                "name": scenario.name,
                "description": scenario.description,
                "baseline_year": scenario.baseline_year,
                "target_year": scenario.target_year,
                "scope2_method": scenario.scope2_method,
                "currency": scenario.currency,
                "version": scenario.current_version,
            },
            "interventions": [
                {
                    "id": i.id,
                    "name": i.name,
                    "type": i.intervention_type,
                    "scope": i.scope,
                    "category": i.category,
                    "start_year": i.start_year,
                    "completion_year": i.completion_year,
                    "baseline_emissions_tco2e": i.baseline_emissions_tco2e,
                    "reduction_percentage": i.reduction_percentage,
                    "annual_reduction_tco2e": i.annual_reduction_tco2e,
                    "cumulative_reduction_tco2e": i.cumulative_reduction_tco2e,
                    "capex": i.capex,
                    "annual_opex_savings": i.annual_opex_savings,
                    "assumptions_json": i.assumptions_json,
                }
                for i in scenario.interventions
            ],
            "simulation_result": sim.model_dump(mode="json"),
            "frozen_at": datetime.now(timezone.utc).isoformat(),
        }

        ver = ScenarioVersion(
            scenario_id=scenario_id,
            version_number=scenario.current_version,
            name=name,
            description=description,
            snapshot_data=snapshot,
            created_by_user_id=user_id,
        )
        db.add(ver)

        # Increment version for active scenario
        scenario.current_version += 1
        db.commit()
        db.refresh(ver)
        return ver

    @classmethod
    def compare_scenarios(
        cls,
        db: Session,
        organization_id: str,
        scenario_ids: List[str],
    ) -> ScenarioCompareResponse:
        """
        Compare multiple scenarios side-by-side against baseline and target outcomes.
        """
        scenarios_db = db.query(DecarbonizationScenario).filter(
            DecarbonizationScenario.organization_id == organization_id,
            DecarbonizationScenario.id.in_(scenario_ids),
        ).all()

        sc_map = {s.id: s for s in scenarios_db}
        scenarios = [sc_map[sid] for sid in scenario_ids if sid in sc_map]

        if len(scenarios) < 2:
            raise ValueError("At least 2 valid scenarios required for comparison.")

        base_year = scenarios[0].baseline_year
        target_year = scenarios[0].target_year
        scope2_method = scenarios[0].scope2_method
        currency = scenarios[0].currency

        items: List[ScenarioComparisonItem] = []
        for s in scenarios:
            sim = cls.run_simulation(db=db, scenario=s)
            items.append(
                ScenarioComparisonItem(
                    scenario_id=s.id,
                    scenario_name=s.name,
                    version_number=s.current_version,
                    baseline_emissions_tco2e=sim.baseline_emissions_tco2e,
                    target_year_simulated_emissions_tco2e=sim.target_year_simulated_emissions_tco2e,
                    annual_reduction_tco2e=sim.total_annual_reduction_tco2e,
                    cumulative_reduction_tco2e=sim.total_cumulative_reduction_tco2e,
                    reduction_percentage=sim.reduction_percentage,
                    interventions_count=sim.interventions_count,
                    total_capex=sim.financial_assessment.total_capex,
                    payback_period_years=sim.financial_assessment.payback_period_years,
                    npv=sim.financial_assessment.npv,
                    cost_per_tco2e_avoided=sim.financial_assessment.cost_per_tco2e_avoided,
                    pathway=sim.pathway,
                )
            )

        return ScenarioCompareResponse(
            organization_id=organization_id,
            baseline_year=base_year,
            target_year=target_year,
            scope2_method=scope2_method,
            currency=currency,
            scenarios=items,
            generated_at=datetime.now(timezone.utc),
        )

    @classmethod
    def delete_scenario(
        cls,
        db: Session,
        organization_id: str,
        scenario_id: str,
    ) -> None:
        scenario = db.query(DecarbonizationScenario).filter(
            DecarbonizationScenario.organization_id == organization_id,
            DecarbonizationScenario.id == scenario_id,
        ).first()
        if not scenario:
            raise ValueError(f"Scenario '{scenario_id}' not found.")
        db.delete(scenario)
        db.commit()
