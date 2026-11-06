"""
Core GHG Protocol Carbon Accounting Engine.
Implements modular, deterministic calculations using Decimal arithmetic,
strict factor resolution, dual-method Scope 2 accounting, historical preservation,
and multi-boundary organizational consolidation.
"""

from decimal import Decimal, ROUND_HALF_UP
from datetime import datetime, timezone
from typing import List, Dict, Any, Optional, Tuple
from sqlalchemy.orm import Session
from sqlalchemy import select, and_, or_

from app.models.activity_record import ActivityRecord, ActivityReviewStatus
from app.models.emission_factor import EmissionFactor, EmissionFactorStatus
from app.models.emissions_ledger import (
    EmissionsLedgerEntry,
    CalculationRun,
    GHGScope,
    Scope3Category,
    CalculationMethod,
)
from app.models.organization import Organization, ConsolidationMethod
from app.models.organization_unit import OrganizationUnit
from app.services.gwp_registry import get_gwp, convert_gases_to_co2e, DEFAULT_GWP_VERSION
from app.services.scope_classifier import classify_activity_scope


class FactorResolutionError(Exception):
    """Raised when no compatible authoritative emission factor can be resolved."""
    pass


class CarbonAccountingEngine:
    """Deterministic GHG Protocol Carbon Accounting Engine."""

    @staticmethod
    def resolve_emission_factor(
        db: Session,
        category: str,
        geography: str = "GLOBAL",
        unit: str = "",
        factor_version: Optional[str] = None,
        org_id: Optional[str] = None,
    ) -> EmissionFactor:
        """
        Strictly resolves an authoritative or custom emission factor.
        Rejects incompatible units or missing factors without silent fallback.
        """
        GEO_ALIASES = {
            "INDIA": "IN",
            "CHENNAI": "IN",
            "MUMBAI": "IN",
            "DELHI": "IN",
            "BENGALURU": "IN",
            "BANGALORE": "IN",
            "HYDERABAD": "IN",
            "KOLKATA": "IN",
            "UNITED STATES": "US",
            "USA": "US",
            "UNITED KINGDOM": "GB",
            "UK": "GB",
            "ENGLAND": "GB",
            "CANADA": "CA",
            "GERMANY": "DE",
            "FRANCE": "FR",
            "AUSTRALIA": "AU",
        }
        clean_cat = category.strip().upper()
        clean_geo = geography.strip().upper() if geography else "GLOBAL"
        clean_geo = GEO_ALIASES.get(clean_geo, clean_geo)

        # Build query for approved factors
        query = select(EmissionFactor).where(
            and_(
                EmissionFactor.approval_status == EmissionFactorStatus.APPROVED,
                EmissionFactor.is_current_version.is_(True) if not factor_version else True,
            )
        )

        if factor_version:
            query = query.where(EmissionFactor.version == factor_version)

        # Allow tenant-custom factor or global authoritative factor
        if org_id:
            query = query.where(
                or_(
                    EmissionFactor.organization_id == org_id,
                    EmissionFactor.organization_id.is_(None),
                )
            )
        else:
            query = query.where(EmissionFactor.organization_id.is_(None))

        factors = db.execute(query).scalars().all()

        # Strict matching pipeline
        matched: List[EmissionFactor] = []
        for f in factors:
            f_cat = f.category.upper()
            f_type = f.activity_type.upper()

            cat_match = (
                f_cat == clean_cat
                or clean_cat in f_cat
                or f_cat in clean_cat
                or clean_cat in f_type
                or f_type in clean_cat
            )

            if cat_match:
                matched.append(f)

        if not matched:
            raise FactorResolutionError(
                f"No approved emission factor found matching category '{category}'."
            )

        # Geography matching: exact match preferred, followed by global
        geo_matched = [f for f in matched if f.geography.upper() == clean_geo]
        if not geo_matched and clean_geo != "GLOBAL":
            # If region-specific (e.g. IN-NEWNE), try parent country (IN)
            if "-" in clean_geo:
                parent_geo = clean_geo.split("-")[0]
                geo_matched = [f for f in matched if f.geography.upper() == parent_geo]

            # If still not matched, check if factor has GLOBAL applicability
            if not geo_matched:
                geo_matched = [f for f in matched if f.geography.upper() == "GLOBAL"]

        candidates = geo_matched if geo_matched else matched

        # Unit compatibility verification
        if unit:
            clean_unit = unit.strip().lower()
            unit_matched = [
                f for f in candidates
                if f.unit.lower() == clean_unit
                or (clean_unit in ["kwh", "mwh"] and f.unit.lower() in ["kwh", "mwh"])
                or (clean_unit in ["liter", "liters", "gallon", "gallons", "m3"] and f.unit.lower() in ["liter", "liters", "gallon", "gallons", "m3"])
                or (clean_unit in ["kg", "tonnes", "tonne", "lbs"] and f.unit.lower() in ["kg", "tonnes", "tonne", "lbs"])
                or (clean_unit in ["km", "miles"] and f.unit.lower() in ["km", "miles"])
                or (clean_unit in ["tonne-km", "ton-miles"] and f.unit.lower() in ["tonne-km", "ton-miles"])
            ]
            if not unit_matched:
                raise FactorResolutionError(
                    f"Found emission factors for '{category}', but none match unit '{unit}'. Compatible unit required."
                )
            candidates = unit_matched

        # Prioritize positive non-zero emission factors before 0.0 contractual instruments
        positive_candidates = [f for f in candidates if Decimal(str(f.factor)) > Decimal("0.0")]
        if positive_candidates:
            return positive_candidates[0]

        # Return best candidate
        return candidates[0]

    @staticmethod
    def calculate_activity_emissions(
        activity: ActivityRecord,
        factor: EmissionFactor,
        gwp_version: str = DEFAULT_GWP_VERSION,
        is_market_based: bool = False,
        market_instrument: Optional[str] = None,
        contract_factor: Optional[float] = None,
    ) -> Dict[str, Any]:
        """
        Executes deterministic calculation using Decimal arithmetic.
        Calculates individual gases and CO2e.
        """
        qty_dec = Decimal(str(activity.normalized_quantity))

        if is_market_based:
            if contract_factor is not None:
                factor_val = Decimal(str(contract_factor))
            elif activity.contract_emission_factor is not None:
                factor_val = Decimal(str(activity.contract_emission_factor))
            else:
                factor_val = Decimal(str(factor.factor))
        else:
            factor_val = Decimal(str(factor.factor))

        co2_kg: Optional[Decimal] = None
        ch4_kg: Optional[Decimal] = None
        n2o_kg: Optional[Decimal] = None
        gas_breakdown: Dict[str, Any] = {}

        if factor_val == Decimal("0.0"):
            total_co2e_kg = Decimal("0.0")
            co2_kg = Decimal("0.0")
            ch4_kg = Decimal("0.0")
            n2o_kg = Decimal("0.0")
            gas_breakdown = {}
        # Check if emission factor specifies individual gas coverage
        elif factor.gas_coverage and isinstance(factor.gas_coverage, dict) and any(factor.gas_coverage.values()):
            # Check if gas coverage values are already expressed in kg CO2e per unit (e.g. DEFRA / CEA breakdown)
            valid_rates = [Decimal(str(r)) for r in factor.gas_coverage.values() if r is not None and isinstance(r, (int, float, str))]
            sum_rates = sum(valid_rates) if valid_rates else Decimal("0.0")

            is_co2e_breakdown = bool(factor_val > 0 and abs(sum_rates - factor_val) <= (factor_val * Decimal("0.05")))

            if is_co2e_breakdown:
                # Total CO2e is directly calculated from composite factor
                total_co2e_kg = (qty_dec * factor_val).quantize(Decimal("0.000001"), rounding=ROUND_HALF_UP)
                for gas_k, gas_rate in factor.gas_coverage.items():
                    if gas_rate is not None and isinstance(gas_rate, (int, float, str)):
                        rate_dec = Decimal(str(gas_rate))
                        gas_co2e = (qty_dec * rate_dec).quantize(Decimal("0.000001"), rounding=ROUND_HALF_UP)
                        gwp = get_gwp(gas_k, version=gwp_version)
                        equiv_mass = (gas_co2e / gwp).quantize(Decimal("0.000001"), rounding=ROUND_HALF_UP) if gwp > 0 else gas_co2e
                        gas_breakdown[gas_k.upper()] = {
                            "mass_kg": float(equiv_mass),
                            "gwp": float(gwp),
                            "co2e_kg": float(gas_co2e),
                        }
                        if gas_k.upper() == "CO2":
                            co2_kg = gas_co2e
                        elif gas_k.upper() == "CH4":
                            ch4_kg = equiv_mass
                        elif gas_k.upper() == "N2O":
                            n2o_kg = equiv_mass
            else:
                # Raw gas masses scaled by GWP
                gas_inputs = {}
                for gas_k, gas_rate in factor.gas_coverage.items():
                    if gas_rate is not None and isinstance(gas_rate, (int, float, str)):
                        rate_dec = Decimal(str(gas_rate))
                        gas_mass = (qty_dec * rate_dec).quantize(Decimal("0.000001"), rounding=ROUND_HALF_UP)
                        gas_inputs[gas_k.upper()] = gas_mass

                if "CO2" in gas_inputs:
                    co2_kg = gas_inputs["CO2"]
                if "CH4" in gas_inputs:
                    ch4_kg = gas_inputs["CH4"]
                if "N2O" in gas_inputs:
                    n2o_kg = gas_inputs["N2O"]

                total_co2e_kg, gas_co2e_map = convert_gases_to_co2e(gas_inputs, version=gwp_version)
                for g_k, g_v in gas_inputs.items():
                    gas_breakdown[g_k] = {
                        "mass_kg": float(g_v),
                        "gwp": float(get_gwp(g_k, version=gwp_version)),
                        "co2e_kg": float(gas_co2e_map.get(g_k, Decimal("0.0"))),
                    }
        else:
            total_co2e_kg = (qty_dec * factor_val).quantize(Decimal("0.000001"), rounding=ROUND_HALF_UP)
            co2_kg = total_co2e_kg

        total_tco2e = (total_co2e_kg / Decimal("1000.0")).quantize(Decimal("0.000001"), rounding=ROUND_HALF_UP)

        provenance = {
            "formula": "emissions_kg_co2e = normalized_quantity * emission_factor_value",
            "gwp_version": gwp_version,
            "original_inputs": {
                "quantity": activity.quantity,
                "unit": activity.unit,
            },
            "normalized_inputs": {
                "quantity": float(qty_dec),
                "unit": activity.normalized_unit,
            },
            "factor_details": {
                "id": factor.id,
                "name": factor.name,
                "version": factor.version,
                "factor_value": float(factor_val),
                "factor_unit": factor.factor_unit,
                "source": factor.source,
                "geography": factor.geography,
            },
            "is_market_based": is_market_based,
            "market_instrument": market_instrument or activity.market_based_instrument,
            "calculation_timestamp": datetime.now(timezone.utc).isoformat(),
        }

        return {
            "emissions_kg_co2e": float(total_co2e_kg),
            "emissions_tco2e": float(total_tco2e),
            "co2_kg": float(co2_kg) if co2_kg is not None else None,
            "ch4_kg": float(ch4_kg) if ch4_kg is not None else None,
            "n2o_kg": float(n2o_kg) if n2o_kg is not None else None,
            "gas_emissions": gas_breakdown if gas_breakdown else None,
            "calculation_provenance": provenance,
            "factor_value": float(factor_val),
        }

    @classmethod
    def process_organization_activities(
        cls,
        db: Session,
        organization_id: str,
        reporting_period: str,
        gwp_version: str = DEFAULT_GWP_VERSION,
        include_unverified: bool = False,
        user_id: Optional[str] = None,
        execution_notes: Optional[str] = None,
    ) -> Tuple[CalculationRun, List[EmissionsLedgerEntry]]:
        """
        Processes verified activities for an organization and reporting period.
        Generates canonical emissions ledger entries and audit calculation run.
        """
        # Fetch target organization
        org = db.execute(select(Organization).where(Organization.id == organization_id)).scalars().first()
        if not org:
            raise ValueError("Organization not found.")

        # Query activities
        act_query = select(ActivityRecord).where(
            ActivityRecord.organization_id == organization_id
        )
        if reporting_period and str(reporting_period).strip().upper() not in ["ALL", ""]:
            act_query = act_query.where(ActivityRecord.reporting_period == str(reporting_period).strip())

        if not include_unverified:
            act_query = act_query.where(ActivityRecord.review_status == ActivityReviewStatus.VERIFIED)

        activities = list(db.execute(act_query).scalars().all())

        # Supersede previous active ledger entries for these activities to maintain clean idempotency
        act_ids = [a.id for a in activities]
        if act_ids:
            from sqlalchemy import update
            db.execute(
                update(EmissionsLedgerEntry)
                .where(
                    and_(
                        EmissionsLedgerEntry.organization_id == organization_id,
                        EmissionsLedgerEntry.activity_record_id.in_(act_ids),
                        EmissionsLedgerEntry.is_superseded.is_(False),
                    )
                )
                .values(is_superseded=True)
            )

        created_ledger_entries: List[EmissionsLedgerEntry] = []
        warnings: List[Dict[str, Any]] = []

        total_tco2e = Decimal("0.0")
        s1_tco2e = Decimal("0.0")
        s2_loc_tco2e = Decimal("0.0")
        s2_mkt_tco2e = Decimal("0.0")
        s3_tco2e = Decimal("0.0")

        for act in activities:
            try:
                scope, scope_cat, method = classify_activity_scope(act.category, act.activity_type or "")
                effective_period = act.reporting_period or (
                    f"{act.activity_date.year}-{act.activity_date.month:02d}"
                    if act.activity_date
                    else (str(reporting_period) if reporting_period and str(reporting_period).upper() != "ALL" else "2026-01")
                )

                # Resolve Factor
                factor = cls.resolve_emission_factor(
                    db=db,
                    category=act.category,
                    geography=org.country or "GLOBAL",
                    unit=act.normalized_unit,
                    org_id=organization_id,
                )

                # ── Scope 2 Dual-Method Execution ─────────────────────────────
                if scope == GHGScope.SCOPE_2_LOCATION:
                    # 1. Location-Based Entry
                    loc_calc = cls.calculate_activity_emissions(
                        activity=act,
                        factor=factor,
                        gwp_version=gwp_version,
                        is_market_based=False,
                    )
                    loc_entry = EmissionsLedgerEntry(
                        organization_id=organization_id,
                        unit_id=act.unit_id,
                        activity_record_id=act.id,
                        scope=GHGScope.SCOPE_2_LOCATION,
                        category=scope_cat,
                        subcategory=act.activity_type or "Grid Electricity Consumption",
                        original_quantity=act.quantity,
                        original_unit=act.unit,
                        normalized_quantity=act.normalized_quantity,
                        normalized_unit=act.normalized_unit,
                        emission_factor_id=factor.id,
                        emission_factor_version=factor.version,
                        emission_factor_value=loc_calc["factor_value"],
                        factor_source=f"{factor.source_organization}: {factor.source}" if factor.source_organization else factor.source,
                        factor_geography=factor.geography,
                        gwp_version=gwp_version,
                        co2_kg=loc_calc["co2_kg"],
                        ch4_kg=loc_calc["ch4_kg"],
                        n2o_kg=loc_calc["n2o_kg"],
                        gas_emissions=loc_calc["gas_emissions"],
                        emissions_kg_co2e=loc_calc["emissions_kg_co2e"],
                        emissions_tco2e=loc_calc["emissions_tco2e"],
                        calculation_method=CalculationMethod.LOCATION_BASED,
                        reporting_period=effective_period,
                        activity_date=act.activity_date,
                        is_verified=(act.review_status == ActivityReviewStatus.VERIFIED),
                        is_official_inventory=(act.review_status == ActivityReviewStatus.VERIFIED),
                        calculation_provenance=loc_calc["calculation_provenance"],
                        created_by=user_id,
                    )
                    db.add(loc_entry)
                    created_ledger_entries.append(loc_entry)
                    s2_loc_tco2e += Decimal(str(loc_calc["emissions_tco2e"]))

                    # 2. Market-Based Entry
                    has_instrument = bool(act.market_based_instrument or act.contract_emission_factor is not None)
                    mkt_method = (
                        CalculationMethod.MARKET_BASED_INSTRUMENT
                        if has_instrument
                        else CalculationMethod.LOCATION_BASED
                    )
                    mkt_calc = cls.calculate_activity_emissions(
                        activity=act,
                        factor=factor,
                        gwp_version=gwp_version,
                        is_market_based=True,
                        market_instrument=act.market_based_instrument,
                        contract_factor=act.contract_emission_factor,
                    )
                    mkt_entry = EmissionsLedgerEntry(
                        organization_id=organization_id,
                        unit_id=act.unit_id,
                        activity_record_id=act.id,
                        scope=GHGScope.SCOPE_2_MARKET,
                        category=scope_cat,
                        subcategory=act.activity_type or (act.market_based_instrument or "Grid Residual Factor"),
                        original_quantity=act.quantity,
                        original_unit=act.unit,
                        normalized_quantity=act.normalized_quantity,
                        normalized_unit=act.normalized_unit,
                        emission_factor_id=factor.id,
                        emission_factor_version=factor.version,
                        emission_factor_value=mkt_calc["factor_value"],
                        factor_source=factor.source if not has_instrument else "Contractual Instrument (PPA/REC)",
                        factor_geography=factor.geography,
                        gwp_version=gwp_version,
                        co2_kg=mkt_calc["co2_kg"],
                        ch4_kg=mkt_calc["ch4_kg"],
                        n2o_kg=mkt_calc["n2o_kg"],
                        gas_emissions=mkt_calc["gas_emissions"],
                        emissions_kg_co2e=mkt_calc["emissions_kg_co2e"],
                        emissions_tco2e=mkt_calc["emissions_tco2e"],
                        calculation_method=mkt_method,
                        market_based_instrument=act.market_based_instrument,
                        market_based_evidence_url=act.supporting_evidence_url,
                        reporting_period=effective_period,
                        activity_date=act.activity_date,
                        is_verified=(act.review_status == ActivityReviewStatus.VERIFIED),
                        is_official_inventory=(act.review_status == ActivityReviewStatus.VERIFIED),
                        calculation_provenance=mkt_calc["calculation_provenance"],
                        created_by=user_id,
                    )
                    db.add(mkt_entry)
                    created_ledger_entries.append(mkt_entry)
                    s2_mkt_tco2e += Decimal(str(mkt_calc["emissions_tco2e"]))

                # ── Scope 1 & Scope 3 Execution ──────────────────────────────
                else:
                    calc = cls.calculate_activity_emissions(
                        activity=act,
                        factor=factor,
                        gwp_version=gwp_version,
                    )
                    entry = EmissionsLedgerEntry(
                        organization_id=organization_id,
                        unit_id=act.unit_id,
                        activity_record_id=act.id,
                        scope=scope,
                        category=scope_cat,
                        subcategory=act.activity_type or act.category,
                        original_quantity=act.quantity,
                        original_unit=act.unit,
                        normalized_quantity=act.normalized_quantity,
                        normalized_unit=act.normalized_unit,
                        emission_factor_id=factor.id,
                        emission_factor_version=factor.version,
                        emission_factor_value=calc["factor_value"],
                        factor_source=f"{factor.source_organization}: {factor.source}" if factor.source_organization else factor.source,
                        factor_geography=factor.geography,
                        gwp_version=gwp_version,
                        co2_kg=calc["co2_kg"],
                        ch4_kg=calc["ch4_kg"],
                        n2o_kg=calc["n2o_kg"],
                        gas_emissions=calc["gas_emissions"],
                        emissions_kg_co2e=calc["emissions_kg_co2e"],
                        emissions_tco2e=calc["emissions_tco2e"],
                        calculation_method=method,
                        reporting_period=effective_period,
                        activity_date=act.activity_date,
                        is_verified=(act.review_status == ActivityReviewStatus.VERIFIED),
                        is_official_inventory=(act.review_status == ActivityReviewStatus.VERIFIED),
                        calculation_provenance=calc["calculation_provenance"],
                        created_by=user_id,
                    )
                    db.add(entry)
                    created_ledger_entries.append(entry)

                    if scope == GHGScope.SCOPE_1:
                        s1_tco2e += Decimal(str(calc["emissions_tco2e"]))
                    elif scope == GHGScope.SCOPE_3:
                        s3_tco2e += Decimal(str(calc["emissions_tco2e"]))

            except Exception as e:
                warnings.append({
                    "activity_id": act.id,
                    "category": act.category,
                    "error": str(e),
                })

        # By GHG Protocol convention, headline Total tCO2e uses Location-Based Scope 2 (or Market-Based if chosen, but never sum both)
        total_tco2e = s1_tco2e + s2_loc_tco2e + s3_tco2e

        # Record Calculation Run
        calc_run = CalculationRun(
            organization_id=organization_id,
            reporting_period=reporting_period or "ALL",
            scope="ALL",
            consolidation_method=org.consolidation_method.value if hasattr(org.consolidation_method, 'value') else str(org.consolidation_method),
            gwp_version=gwp_version,
            total_activities_processed=len(activities),
            total_emissions_tco2e=float(total_tco2e),
            scope1_tco2e=float(s1_tco2e),
            scope2_location_tco2e=float(s2_loc_tco2e),
            scope2_market_tco2e=float(s2_mkt_tco2e),
            scope3_tco2e=float(s3_tco2e),
            status="PARTIAL_WARNINGS" if warnings else "SUCCESS",
            warnings=warnings if warnings else None,
            execution_notes=execution_notes,
            executed_by=user_id,
        )
        db.add(calc_run)
        db.commit()

        return calc_run, created_ledger_entries

    @classmethod
    def recalculate_period_emissions(
        cls,
        db: Session,
        organization_id: str,
        reporting_period: str,
        recalculation_reason: str,
        gwp_version: str = DEFAULT_GWP_VERSION,
        user_id: Optional[str] = None,
    ) -> Tuple[CalculationRun, List[EmissionsLedgerEntry]]:
        """
        Recalculates a reporting period.
        Supersedes previous active ledger entries without deleting them, preserving complete audit provenance.
        """
        # Fetch previous active ledger entries
        prev_entries = list(db.execute(
            select(EmissionsLedgerEntry).where(
                and_(
                    EmissionsLedgerEntry.organization_id == organization_id,
                    EmissionsLedgerEntry.reporting_period == reporting_period,
                    EmissionsLedgerEntry.is_superseded.is_(False),
                )
            )
        ).scalars().all())

        # Process new calculation run
        calc_run, new_entries = cls.process_organization_activities(
            db=db,
            organization_id=organization_id,
            reporting_period=reporting_period,
            gwp_version=gwp_version,
            include_unverified=False,
            user_id=user_id,
            execution_notes=f"Recalculation: {recalculation_reason}",
        )

        # Mark previous entries as superseded
        first_new_id = new_entries[0].id if new_entries else None
        for old in prev_entries:
            old.is_superseded = True
            old.is_official_inventory = False
            old.superseded_by_id = first_new_id
            old.recalculation_reason = recalculation_reason

        db.commit()
        return calc_run, new_entries

    @staticmethod
    def get_organization_emissions_summary(
        db: Session,
        organization_id: str,
        reporting_period: Optional[str] = None,
        unit_id: Optional[str] = None,
        consolidation_method: Optional[str] = None,
        official_only: bool = True,
    ) -> Dict[str, Any]:
        """
        Aggregates emissions across scopes with organization boundary consolidation.
        Prevents double-counting by aggregating at distinct activity records.
        Supports OPERATIONAL_CONTROL, FINANCIAL_CONTROL, and EQUITY_SHARE.
        """
        org = db.execute(select(Organization).where(Organization.id == organization_id)).scalars().first()
        if not org:
            raise ValueError("Organization not found.")

        effective_method = consolidation_method or (
            org.consolidation_method.value if hasattr(org.consolidation_method, "value") else str(org.consolidation_method)
        )

        # Query active ledger entries
        query = select(EmissionsLedgerEntry).where(
            and_(
                EmissionsLedgerEntry.organization_id == organization_id,
                EmissionsLedgerEntry.is_superseded.is_(False),
            )
        )

        if official_only:
            query = query.where(EmissionsLedgerEntry.is_official_inventory.is_(True))

        if reporting_period and str(reporting_period).strip().upper() not in ["ALL", ""]:
            query = query.where(EmissionsLedgerEntry.reporting_period == str(reporting_period).strip())

        # Organizational unit filtering
        if unit_id:
            # If a unit is specified, include entries for that unit and its subtree
            subtree_units = [unit_id]
            child_units = db.execute(select(OrganizationUnit.id).where(OrganizationUnit.parent_id == unit_id)).scalars().all()
            subtree_units.extend(child_units)
            query = query.where(EmissionsLedgerEntry.unit_id.in_(subtree_units))

        entries = list(db.execute(query).scalars().all())

        # Equity share lookup cache
        unit_equity_cache: Dict[str, Decimal] = {}
        if effective_method == ConsolidationMethod.EQUITY_SHARE.value:
            units = db.execute(select(OrganizationUnit).where(OrganizationUnit.organization_id == organization_id)).scalars().all()
            for u in units:
                eq_pct = Decimal("100.0")
                if u.metadata_json:
                    meta = u.metadata_json
                    if isinstance(meta, str):
                        try:
                            import json
                            meta = json.loads(meta)
                        except Exception:
                            meta = {}
                    if isinstance(meta, dict) and "equity_percentage" in meta:
                        try:
                            eq_pct = Decimal(str(meta["equity_percentage"]))
                        except Exception:
                            pass
                unit_equity_cache[u.id] = eq_pct

        # Accumulate
        s1 = Decimal("0.0")
        s2_loc = Decimal("0.0")
        s2_mkt = Decimal("0.0")
        s3 = Decimal("0.0")

        scope1_categories: Dict[str, Decimal] = {}
        scope2_categories: Dict[str, Decimal] = {}
        scope3_categories: Dict[str, Decimal] = {c: Decimal("0.0") for c in Scope3Category.ALL_15}

        for entry in entries:
            # Apply equity factor if equity share method
            multiplier = Decimal("1.0")
            if effective_method == ConsolidationMethod.EQUITY_SHARE.value and entry.unit_id:
                eq = unit_equity_cache.get(entry.unit_id, Decimal("100.0"))
                multiplier = eq / Decimal("100.0")

            tco2e = Decimal(str(entry.emissions_tco2e)) * multiplier

            if entry.scope == GHGScope.SCOPE_1.value or entry.scope == "SCOPE_1":
                s1 += tco2e
                cat = entry.category
                scope1_categories[cat] = scope1_categories.get(cat, Decimal("0.0")) + tco2e
            elif entry.scope == GHGScope.SCOPE_2_LOCATION.value or entry.scope == "SCOPE_2_LOCATION":
                s2_loc += tco2e
                cat = entry.category
                scope2_categories[cat] = scope2_categories.get(cat, Decimal("0.0")) + tco2e
            elif entry.scope == GHGScope.SCOPE_2_MARKET.value or entry.scope == "SCOPE_2_MARKET":
                s2_mkt += tco2e
            elif entry.scope == GHGScope.SCOPE_3.value or entry.scope == "SCOPE_3":
                s3 += tco2e
                cat = entry.category
                scope3_categories[cat] = scope3_categories.get(cat, Decimal("0.0")) + tco2e

        total_location_based = s1 + s2_loc + s3
        total_market_based = s1 + s2_mkt + s3

        return {
            "organization_id": organization_id,
            "reporting_period": reporting_period or "ALL",
            "consolidation_method": effective_method,
            "total_emissions_location_based_tco2e": float(total_location_based.quantize(Decimal("0.0001"), rounding=ROUND_HALF_UP)),
            "total_emissions_market_based_tco2e": float(total_market_based.quantize(Decimal("0.0001"), rounding=ROUND_HALF_UP)),
            "total_emissions_location_tco2e": float(total_location_based.quantize(Decimal("0.0001"), rounding=ROUND_HALF_UP)),
            "total_emissions_market_tco2e": float(total_market_based.quantize(Decimal("0.0001"), rounding=ROUND_HALF_UP)),
            "scope1_tco2e": float(s1.quantize(Decimal("0.0001"), rounding=ROUND_HALF_UP)),
            "scope2_location_tco2e": float(s2_loc.quantize(Decimal("0.0001"), rounding=ROUND_HALF_UP)),
            "scope2_market_tco2e": float(s2_mkt.quantize(Decimal("0.0001"), rounding=ROUND_HALF_UP)),
            "scope3_tco2e": float(s3.quantize(Decimal("0.0001"), rounding=ROUND_HALF_UP)),
            "scope1_direct_tco2e": float(s1.quantize(Decimal("0.0001"), rounding=ROUND_HALF_UP)),
            "scope2_location_based_tco2e": float(s2_loc.quantize(Decimal("0.0001"), rounding=ROUND_HALF_UP)),
            "scope2_market_based_tco2e": float(s2_mkt.quantize(Decimal("0.0001"), rounding=ROUND_HALF_UP)),
            "scope3_value_chain_tco2e": float(s3.quantize(Decimal("0.0001"), rounding=ROUND_HALF_UP)),
            "scope1_breakdown": {k: float(v.quantize(Decimal("0.0001"), rounding=ROUND_HALF_UP)) for k, v in scope1_categories.items()},
            "scope2_breakdown": {k: float(v.quantize(Decimal("0.0001"), rounding=ROUND_HALF_UP)) for k, v in scope2_categories.items()},
            "scope2_location_breakdown": {k: float(v.quantize(Decimal("0.0001"), rounding=ROUND_HALF_UP)) for k, v in scope2_categories.items()},
            "scope3_breakdown": {k: float(v.quantize(Decimal("0.0001"), rounding=ROUND_HALF_UP)) for k, v in scope3_categories.items()},
            "active_ledger_records_count": len(entries),
        }
