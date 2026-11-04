"""
Prepopulation Service for Phase 6 — Enterprise Sustainability & Compliance Management.
Extracts verified data from Phase 2 (Activity/Energy), Phase 3 (Emissions Ledger),
Phase 5 (Decarbonization Targets), and Phase 6 (Water/Waste Records) into Disclosure Records.
Strictly preserves Phase 3 ledger records and enforces Scope 2 dual-reporting separation.
"""

import json
from typing import List, Optional
from datetime import date
from sqlalchemy.orm import Session
from sqlalchemy import or_, and_

from app.models.organization import Organization, ConsolidationMethod
from app.models.organization_unit import OrganizationUnit
from app.models.activity_record import ActivityRecord
from app.models.emissions_ledger import (
    EmissionsLedgerEntry,
    CalculationMethod,
)
from app.models.strategy import ReductionTarget
from app.models.compliance import (
    DisclosureRecord,
    EnvironmentalDataRecord,
    EnvironmentalCategory,
    DisclosureReviewStatus,
)
from app.services.framework_registry import FrameworkRegistryService


class PrepopulationService:
    """Prepopulates disclosure templates using authoritative underlying data."""

    @staticmethod
    def prepopulate_disclosures(
        db: Session,
        organization_id: str,
        framework_code: str,
        reporting_year: int,
        version_code: Optional[str] = None,
        scope2_method: str = "LOCATION_BASED",
        organization_unit_id: Optional[str] = None,
    ) -> List[DisclosureRecord]:
        """
        Resolves underlying verified activity, ledger, environmental, and target data,
        then seeds or updates DisclosureRecord entries for the specified framework and year.
        Does NOT modify any official Phase 3 ledger entries or Phase 5 targets.
        """
        # Ensure templates exist
        templates = FrameworkRegistryService.get_templates(db, framework_code, version_code)
        if not templates:
            return []

        # 1. Fetch organization metadata
        org = db.query(Organization).filter(Organization.id == organization_id).first()
        org_name = org.name if org else "Enterprise"
        consolidation = org.consolidation_method.value if org else ConsolidationMethod.OPERATIONAL_CONTROL.value

        # Resolve revenue and headcount for intensity
        turnover_inr = 0.0
        headcount = 0
        units = db.query(OrganizationUnit).filter(OrganizationUnit.organization_id == organization_id).all()
        for u in units:
            if u.metadata_json:
                try:
                    m = json.loads(u.metadata_json) if isinstance(u.metadata_json, str) else u.metadata_json
                    turnover_inr += float(m.get("revenue", 0.0))
                    headcount += int(m.get("headcount", 0))
                except Exception:
                    pass

        # 2. Fetch Phase 3 verified emissions
        start_date = date(reporting_year, 1, 1)
        end_date = date(reporting_year, 12, 31)

        base_query = db.query(EmissionsLedgerEntry).filter(
            EmissionsLedgerEntry.organization_id == organization_id,
            EmissionsLedgerEntry.activity_date >= start_date,
            EmissionsLedgerEntry.activity_date <= end_date,
            EmissionsLedgerEntry.is_official_inventory.is_(True),
            EmissionsLedgerEntry.is_verified.is_(True),
            EmissionsLedgerEntry.is_superseded.is_(False),
        )
        if organization_unit_id:
            base_query = base_query.filter(EmissionsLedgerEntry.unit_id == organization_unit_id)

        # Scope 1 Total
        s1_entries = base_query.filter(EmissionsLedgerEntry.scope.in_(["SCOPE_1", "Scope 1"])).all()
        s1_total = sum(e.emissions_tco2e for e in s1_entries)

        # Scope 2 Location-Based Total
        s2_loc_entries = base_query.filter(
            or_(
                EmissionsLedgerEntry.scope == "SCOPE_2_LOCATION",
                and_(
                    EmissionsLedgerEntry.scope.in_(["SCOPE_2", "SCOPE_2_LOCATION"]),
                    EmissionsLedgerEntry.calculation_method == CalculationMethod.LOCATION_BASED,
                ),
            )
        ).all()
        s2_loc_total = sum(e.emissions_tco2e for e in s2_loc_entries)

        # Scope 2 Market-Based Total
        s2_mkt_entries = base_query.filter(
            or_(
                EmissionsLedgerEntry.scope == "SCOPE_2_MARKET",
                and_(
                    EmissionsLedgerEntry.scope.in_(["SCOPE_2", "SCOPE_2_MARKET"]),
                    EmissionsLedgerEntry.calculation_method != CalculationMethod.LOCATION_BASED,
                ),
            )
        ).all()
        s2_mkt_total = sum(e.emissions_tco2e for e in s2_mkt_entries)

        # Scope 3 Total
        s3_entries = base_query.filter(EmissionsLedgerEntry.scope.in_(["SCOPE_3", "Scope 3"])).all()
        s3_total = sum(e.emissions_tco2e for e in s3_entries)

        # Scope 3 Transportation
        s3_transport = sum(
            e.emissions_tco2e for e in s3_entries
            if (e.category and "TRANSPORT" in str(e.category).upper())
            or (e.subcategory and "TRANSPORT" in str(e.subcategory).upper())
            or (e.category and "TRAVEL" in str(e.category).upper())
        )

        # Scope 3 Products
        s3_products = sum(
            e.emissions_tco2e for e in s3_entries
            if (e.category and ("PURCHASED" in str(e.category).upper() or "CAPITAL" in str(e.category).upper()))
            or (e.subcategory and ("PURCHASED" in str(e.subcategory).upper() or "CAPITAL" in str(e.subcategory).upper()))
        )

        # 3. Fetch Phase 2 Energy activity
        act_query = db.query(ActivityRecord).filter(
            ActivityRecord.organization_id == organization_id,
            ActivityRecord.activity_date >= start_date,
            ActivityRecord.activity_date <= end_date,
        )
        if organization_unit_id:
            act_query = act_query.filter(ActivityRecord.unit_id == organization_unit_id)
        activities = act_query.all()

        total_electricity_kwh = sum(
            a.normalized_quantity or 0.0 for a in activities
            if str(a.category).upper() in ["ELECTRICITY", "PURCHASED_ELECTRICITY"]
        )
        total_fuel_gj = sum(
            a.normalized_quantity or 0.0 for a in activities
            if str(a.category).upper() in ["STATIONARY_COMBUSTION", "MOBILE_COMBUSTION", "FUEL"]
        )

        # 4. Fetch Phase 6 Environmental Data (Water & Waste)
        env_query = db.query(EnvironmentalDataRecord).filter(
            EnvironmentalDataRecord.organization_id == organization_id,
            EnvironmentalDataRecord.reporting_year == reporting_year,
        )
        if organization_unit_id:
            env_query = env_query.filter(EnvironmentalDataRecord.organization_unit_id == organization_unit_id)
        env_records = env_query.all()

        water_records = [r for r in env_records if r.category == EnvironmentalCategory.WATER]
        waste_records = [r for r in env_records if r.category == EnvironmentalCategory.WASTE]
        energy_records = [r for r in env_records if r.category == EnvironmentalCategory.ENERGY_ADDITIONAL]

        water_withdrawal = sum(r.freshwater_withdrawal_kl or 0.0 for r in water_records)
        water_consumption = sum(r.consumption_kl or 0.0 for r in water_records)
        waste_generated = sum(
            (r.hazardous_waste_mt or 0.0) + (r.non_hazardous_waste_mt or 0.0)
            for r in waste_records
        )
        waste_recovered = sum(
            (r.waste_recycled_mt or 0.0) + (r.waste_reused_mt or 0.0) + (r.waste_recovered_mt or 0.0)
            for r in waste_records
        )
        waste_disposed = sum(r.waste_disposed_landfill_mt or 0.0 for r in waste_records)

        # Energy renewables from Phase 6 record if available
        renewable_share = 0.0
        if energy_records and energy_records[0].renewable_share_percentage is not None:
            renewable_share = energy_records[0].renewable_share_percentage

        # 5. Fetch Phase 5 targets
        targets = db.query(ReductionTarget).filter(
            ReductionTarget.organization_id == organization_id,
            ReductionTarget.status != "ARCHIVED",
        ).all()
        target_summary_texts = []
        for t in targets:
            ttype = t.target_type.value if hasattr(t.target_type, "value") else str(t.target_type)
            target_summary_texts.append(
                f"{t.name}: {t.target_reduction_percentage}% reduction by {t.target_year} (Baseline: {t.baseline_year}, Type: {ttype})"
            )
        target_notes = "; ".join(target_summary_texts) if target_summary_texts else None

        # Prepopulate each template into DisclosureRecord
        disclosures_created_or_updated: List[DisclosureRecord] = []

        for tmpl in templates:
            existing = db.query(DisclosureRecord).filter(
                DisclosureRecord.organization_id == organization_id,
                DisclosureRecord.framework_code == tmpl.framework_code,
                DisclosureRecord.version_code == tmpl.version_code,
                DisclosureRecord.reporting_year == reporting_year,
                DisclosureRecord.template_code == tmpl.code,
                DisclosureRecord.organization_unit_id == organization_unit_id,
            ).first()

            val_num: Optional[float] = None
            val_text: Optional[str] = None
            val_json: Optional[str] = None
            source_type = "PREPOPULATED_PHASE3"
            ref: Optional[str] = None
            method: Optional[str] = None

            code = tmpl.code

            # Matching logic
            if code in ["GHG_BOUNDARIES", "ISO_BOUNDARIES"]:
                val_text = f"Consolidation Approach: {consolidation}. Governing Entity: {org_name}. Reporting Year: {reporting_year}."
                source_type = "ORGANIZATION_METADATA"
                ref = f"organizations:{organization_id}:consolidation_method"
                method = "GHG Protocol Corporate Standard Chapter 3 (Setting Organizational Boundaries)"

            elif code in ["GHG_S1_TOTAL", "ISO_CAT1_DIRECT", "BRSR_P6_C1_SCOPE1"]:
                val_num = round(s1_total, 4)
                source_type = "PREPOPULATED_PHASE3"
                ref = f"emissions_ledger:scope1:{reporting_year}:{len(s1_entries)}_entries"
                method = "IPCC 2006 / CEA Guidelines, Tier 1/2 activity quantification"

            elif code in ["GHG_S2_LOC", "ISO_CAT2_ENERGY", "BRSR_P6_C2_SCOPE2"]:
                val_num = round(s2_loc_total, 4)
                source_type = "PREPOPULATED_PHASE3"
                ref = f"emissions_ledger:scope2_loc:{reporting_year}:{len(s2_loc_entries)}_entries"
                method = "GHG Protocol Scope 2 Guidance (Location-Based: CEA / Grid Average Factors)"

            elif code == "GHG_S2_MKT":
                val_num = round(s2_mkt_total, 4)
                source_type = "PREPOPULATED_PHASE3"
                ref = f"emissions_ledger:scope2_mkt:{reporting_year}:{len(s2_mkt_entries)}_entries"
                method = "GHG Protocol Scope 2 Guidance (Market-Based: Contractual / Supplier Specific Factors)"

            elif code == "GHG_S3_TOTAL":
                val_num = round(s3_total, 4)
                source_type = "PREPOPULATED_PHASE3"
                ref = f"emissions_ledger:scope3:{reporting_year}:{len(s3_entries)}_entries"
                method = "GHG Protocol Corporate Value Chain (Scope 3) Standard"

            elif code == "ISO_CAT3_TRANSPORT":
                val_num = round(s3_transport, 4)
                source_type = "PREPOPULATED_PHASE3"
                ref = f"emissions_ledger:scope3_transport:{reporting_year}"
                method = "ISO 14064-1:2018 Category 3 (Transportation)"

            elif code == "ISO_CAT4_PRODUCTS":
                val_num = round(s3_products, 4)
                source_type = "PREPOPULATED_PHASE3"
                ref = f"emissions_ledger:scope3_products:{reporting_year}"
                method = "ISO 14064-1:2018 Category 4 (Products Used)"

            elif code in ["GHG_METH_EF", "ISO_METHODOLOGY"]:
                val_text = "Activity data recorded and calculated using IPCC AR5 Global Warming Potentials. Factors sourced from CEA CO2 Database v20.0 and DEFRA 2024."
                source_type = "AUTHORITATIVE_METHODOLOGY"
                ref = "emission_factors:CEA:DEFRA:IPCC_AR5"
                method = "Authoritative factor matching via Phase 3 Accounting Engine"

            elif code == "BRSR_P6_E1_ENERGY":
                val_num = round(total_electricity_kwh, 2)
                source_type = "PREPOPULATED_PHASE2"
                ref = f"activity_records:electricity:{reporting_year}"
                method = "Metred utility invoices normalized to kWh"

            elif code == "BRSR_P6_E2_RENEWABLE":
                val_num = round(renewable_share, 2)
                source_type = "PREPOPULATED_PHASE6" if energy_records else "MANUAL_ENTRY"
                ref = f"environmental_records:energy:{reporting_year}"

            elif code == "BRSR_P6_E3_FUEL":
                val_num = round(total_fuel_gj, 2)
                source_type = "PREPOPULATED_PHASE2"
                ref = f"activity_records:fuel:{reporting_year}"

            elif code == "BRSR_P6_W1_WATER_WITHDRAWAL":
                val_num = round(water_withdrawal, 2) if water_records else None
                source_type = "PREPOPULATED_PHASE6" if water_records else "MANUAL_ENTRY"
                ref = f"environmental_records:water:{reporting_year}"

            elif code == "BRSR_P6_W2_WATER_CONSUMPTION":
                val_num = round(water_consumption, 2) if water_records else None
                source_type = "PREPOPULATED_PHASE6" if water_records else "MANUAL_ENTRY"
                ref = f"environmental_records:water:{reporting_year}"

            elif code == "BRSR_P6_W3_WATER_INTENSITY":
                if water_consumption > 0 and turnover_inr > 0:
                    val_num = round(water_consumption / turnover_inr, 8)
                source_type = "CALCULATED_INTENSITY"
                ref = f"water_consumption:{water_consumption}/turnover:{turnover_inr}"

            elif code == "BRSR_P6_C3_GHG_INTENSITY":
                loc_total = s1_total + s2_loc_total
                if loc_total > 0 and turnover_inr > 0:
                    val_num = round(loc_total / turnover_inr, 8)
                source_type = "CALCULATED_INTENSITY"
                ref = f"ghg_loc:{loc_total}/turnover:{turnover_inr}"

            elif code == "BRSR_P6_WS1_WASTE_GEN":
                val_num = round(waste_generated, 2) if waste_records else None
                source_type = "PREPOPULATED_PHASE6" if waste_records else "MANUAL_ENTRY"

            elif code == "BRSR_P6_WS2_WASTE_RECOVERED":
                val_num = round(waste_recovered, 2) if waste_records else None
                source_type = "PREPOPULATED_PHASE6" if waste_records else "MANUAL_ENTRY"

            elif code == "BRSR_P6_WS3_WASTE_DISPOSED":
                val_num = round(waste_disposed, 2) if waste_records else None
                source_type = "PREPOPULATED_PHASE6" if waste_records else "MANUAL_ENTRY"

            elif code in ["GHG_BASE_YEAR", "BRSR_P6_TARGETS"]:
                val_text = target_notes
                source_type = "PREPOPULATED_PHASE5" if target_notes else "MANUAL_ENTRY"
                ref = "reduction_targets:active"

            elif code == "BRSR_CORE_E1_ENERGY_INTENSITY":
                if total_electricity_kwh > 0 and turnover_inr > 0:
                    val_num = round(total_electricity_kwh / turnover_inr, 6)
                source_type = "CALCULATED_INTENSITY"

            elif code == "BRSR_CORE_W1_WATER_INTENSITY":
                if water_consumption > 0 and turnover_inr > 0:
                    val_num = round(water_consumption / turnover_inr, 8)
                source_type = "CALCULATED_INTENSITY"

            elif code == "BRSR_CORE_C1_SCOPE1_INTENSITY":
                if s1_total > 0 and turnover_inr > 0:
                    val_num = round(s1_total / turnover_inr, 8)
                source_type = "CALCULATED_INTENSITY"

            elif code == "BRSR_CORE_C2_SCOPE2_INTENSITY":
                if s2_loc_total > 0 and turnover_inr > 0:
                    val_num = round(s2_loc_total / turnover_inr, 8)
                source_type = "CALCULATED_INTENSITY"

            elif code == "BRSR_CORE_WS1_WASTE_RECOVERY_RATIO":
                if waste_generated > 0:
                    val_num = round((waste_recovered / waste_generated) * 100.0, 2)
                source_type = "CALCULATED_RATIO"

            # If existing, update non-empty fields; else create
            if existing:
                if val_num is not None:
                    existing.value_numeric = val_num
                if val_text is not None:
                    existing.value_text = val_text
                if val_json is not None:
                    existing.value_json = val_json
                if ref:
                    existing.source_reference = ref
                if method:
                    existing.calculation_methodology = method
                disclosures_created_or_updated.append(existing)
            else:
                record = DisclosureRecord(
                    organization_id=organization_id,
                    organization_unit_id=organization_unit_id,
                    framework_code=tmpl.framework_code,
                    version_code=tmpl.version_code,
                    reporting_year=reporting_year,
                    template_id=tmpl.id,
                    template_code=tmpl.code,
                    value_numeric=val_num,
                    value_text=val_text,
                    value_json=val_json,
                    unit=tmpl.unit,
                    data_source=source_type,
                    source_reference=ref,
                    calculation_methodology=method,
                    review_status=DisclosureReviewStatus.DRAFT,
                )
                db.add(record)
                disclosures_created_or_updated.append(record)

        db.commit()
        return disclosures_created_or_updated

