"""
Framework Registry Service for Phase 6 — Enterprise Sustainability & Compliance Management.
Manages frameworks (GHG Protocol, ISO 14064-1:2018, BRSR, BRSR Core),
versioned disclosure templates, ISO mapping, and template seeding.
"""

from typing import List, Optional
from sqlalchemy.orm import Session
from app.models.compliance import (
    ComplianceFramework,
    FrameworkVersion,
    DisclosureTemplate,
    FrameworkCode,
    DisclosureDataType,
)

# Standard frameworks and disclosure catalog
DEFAULT_FRAMEWORKS = [
    {
        "code": FrameworkCode.GHG_PROTOCOL.value,
        "name": "GHG Protocol Corporate Standard",
        "description": "The international standard for corporate greenhouse gas accounting and reporting across Scope 1, Scope 2, and Scope 3.",
        "governing_body": "WRI & WBCSD",
        "versions": [
            {
                "version_code": "2024",
                "valid_from_year": 2024,
                "is_default": True,
                "templates": [
                    {
                        "code": "GHG_BOUNDARIES",
                        "title": "Organizational Boundaries & Consolidation Approach",
                        "section": "General Disclosures",
                        "description": "Disclosure of organizational boundaries (Operational Control, Financial Control, or Equity Share).",
                        "data_type": DisclosureDataType.TEXT.value,
                        "unit": None,
                        "is_required": True,
                        "phase_source_hint": "ORGANIZATION_METADATA",
                    },
                    {
                        "code": "GHG_S1_TOTAL",
                        "title": "Gross Direct Scope 1 GHG Emissions",
                        "section": "Direct Emissions",
                        "description": "Gross Scope 1 emissions in metric tonnes of CO2 equivalent from stationary combustion, mobile combustion, process emissions, and fugitive sources.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "tCO2e",
                        "is_required": True,
                        "phase_source_hint": "PHASE_3_LEDGER_SCOPE1",
                    },
                    {
                        "code": "GHG_S2_LOC",
                        "title": "Gross Indirect Scope 2 GHG Emissions (Location-Based)",
                        "section": "Indirect Emissions",
                        "description": "Scope 2 emissions calculated using grid-average emission factors reflecting local grid intensity.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "tCO2e",
                        "is_required": True,
                        "phase_source_hint": "PHASE_3_LEDGER_SCOPE2_LOC",
                    },
                    {
                        "code": "GHG_S2_MKT",
                        "title": "Gross Indirect Scope 2 GHG Emissions (Market-Based)",
                        "section": "Indirect Emissions",
                        "description": "Scope 2 emissions calculated using supplier-specific, PPA, or contractual instrument emission factors.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "tCO2e",
                        "is_required": True,
                        "phase_source_hint": "PHASE_3_LEDGER_SCOPE2_MKT",
                    },
                    {
                        "code": "GHG_S3_TOTAL",
                        "title": "Gross Other Indirect Scope 3 GHG Emissions",
                        "section": "Value Chain Emissions",
                        "description": "Relevant upstream and downstream Scope 3 categories evaluated across value chain operations.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "tCO2e",
                        "is_required": False,
                        "phase_source_hint": "PHASE_3_LEDGER_SCOPE3",
                    },
                    {
                        "code": "GHG_METH_EF",
                        "title": "Quantification Methodologies & Emission Factor Provenance",
                        "section": "Methodology",
                        "description": "Description of activity data collection, IPCC/CEA/DEFRA emission factor versions, and GWP references used.",
                        "data_type": DisclosureDataType.TEXT.value,
                        "unit": None,
                        "is_required": True,
                        "phase_source_hint": "PHASE_3_FACTORS_METADATA",
                    },
                    {
                        "code": "GHG_BASE_YEAR",
                        "title": "Base Year & Recalculation Disclosures",
                        "section": "Methodology",
                        "description": "Base year selected, rationale, significance threshold for recalculation, and any structural changes.",
                        "data_type": DisclosureDataType.TEXT.value,
                        "unit": None,
                        "is_required": False,
                        "phase_source_hint": "PHASE_5_TARGETS",
                    },
                    {
                        "code": "GHG_EXCLUSIONS",
                        "title": "Exclusions and Estimation Methodology",
                        "section": "Methodology",
                        "description": "Documented exclusions of operations, facilities, or greenhouse gases, with materiality justification.",
                        "data_type": DisclosureDataType.TEXT.value,
                        "unit": None,
                        "is_required": False,
                    },
                ],
            }
        ],
    },
    {
        "code": FrameworkCode.ISO_14064_1.value,
        "name": "ISO 14064-1:2018 GHG Standard",
        "description": "Specification with guidance at the organization level for quantification and reporting of greenhouse gas emissions and removals.",
        "governing_body": "International Organization for Standardization (ISO)",
        "versions": [
            {
                "version_code": "2018",
                "valid_from_year": 2018,
                "is_default": True,
                "templates": [
                    {
                        "code": "ISO_BOUNDARIES",
                        "title": "Reporting and Organizational Boundaries",
                        "section": "Boundaries",
                        "description": "Organizational and reporting boundaries established under ISO 14064-1 clauses 5.1 and 5.2.",
                        "data_type": DisclosureDataType.TEXT.value,
                        "unit": None,
                        "is_required": True,
                        "phase_source_hint": "ORGANIZATION_METADATA",
                    },
                    {
                        "code": "ISO_CAT1_DIRECT",
                        "title": "Category 1: Direct GHG Emissions and Removals",
                        "section": "Direct Emissions",
                        "description": "Emissions and removals from sources owned or controlled by the organization (stationary, mobile, process, fugitive).",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "tCO2e",
                        "is_required": True,
                        "iso_category": "CATEGORY_1_DIRECT",
                        "phase_source_hint": "PHASE_3_LEDGER_SCOPE1",
                    },
                    {
                        "code": "ISO_CAT2_ENERGY",
                        "title": "Category 2: Indirect GHG Emissions from Imported Energy",
                        "section": "Indirect Emissions",
                        "description": "Emissions from the generation of electricity, heat, steam, and cooling purchased or acquired by the organization.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "tCO2e",
                        "is_required": True,
                        "iso_category": "CATEGORY_2_ENERGY",
                        "phase_source_hint": "PHASE_3_LEDGER_SCOPE2_LOC",
                    },
                    {
                        "code": "ISO_CAT3_TRANSPORT",
                        "title": "Category 3: Indirect GHG Emissions from Transportation",
                        "section": "Indirect Emissions",
                        "description": "Emissions from upstream and downstream transportation of goods, business travel, and employee commuting.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "tCO2e",
                        "is_required": False,
                        "iso_category": "CATEGORY_3_TRANSPORT",
                        "phase_source_hint": "PHASE_3_LEDGER_SCOPE3_TRANSPORT",
                    },
                    {
                        "code": "ISO_CAT4_PRODUCTS",
                        "title": "Category 4: Indirect GHG Emissions from Products Used by Organization",
                        "section": "Indirect Emissions",
                        "description": "Emissions from goods and services purchased, capital goods, disposal of solid and liquid waste, and leased assets.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "tCO2e",
                        "is_required": False,
                        "iso_category": "CATEGORY_4_PRODUCTS_USED",
                        "phase_source_hint": "PHASE_3_LEDGER_SCOPE3_PRODUCTS",
                    },
                    {
                        "code": "ISO_CAT5_USE_PRODUCTS",
                        "title": "Category 5: Indirect GHG Emissions Associated with the Use of Products",
                        "section": "Indirect Emissions",
                        "description": "Emissions from the use of products sold by the organization, end-of-life treatment, downstream franchises.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "tCO2e",
                        "is_required": False,
                        "iso_category": "CATEGORY_5_USE_OF_PRODUCTS",
                    },
                    {
                        "code": "ISO_CAT6_OTHER",
                        "title": "Category 6: Indirect GHG Emissions from Other Sources",
                        "section": "Indirect Emissions",
                        "description": "Any other indirect GHG emissions not covered in Categories 2 through 5.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "tCO2e",
                        "is_required": False,
                        "iso_category": "CATEGORY_6_OTHER",
                    },
                    {
                        "code": "ISO_UNCERTAINTY",
                        "title": "Uncertainty Assessment & Data Quality Management",
                        "section": "Quality Management",
                        "description": "Qualitative or quantitative assessment of inventory uncertainty and data quality processes.",
                        "data_type": DisclosureDataType.TEXT.value,
                        "unit": None,
                        "is_required": True,
                    },
                    {
                        "code": "ISO_METHODOLOGY",
                        "title": "Quantification Methodologies, Factor Provenance & GWP",
                        "section": "Methodology",
                        "description": "Detailed explanation of models, emission factors, and GWP metric references (IPCC AR5/AR6).",
                        "data_type": DisclosureDataType.TEXT.value,
                        "unit": None,
                        "is_required": True,
                    },
                    {
                        "code": "ISO_EXCLUSIONS",
                        "title": "Exclusions Justification",
                        "section": "Boundaries",
                        "description": "Justification for the exclusion of any GHG sources, sinks, or reservoirs.",
                        "data_type": DisclosureDataType.TEXT.value,
                        "unit": None,
                        "is_required": True,
                    },
                ],
            }
        ],
    },
    {
        "code": FrameworkCode.BRSR.value,
        "name": "SEBI Business Responsibility and Sustainability Report (BRSR)",
        "description": "Indian statutory ESG disclosure format mandated by the Securities and Exchange Board of India for listed entities.",
        "governing_body": "Securities and Exchange Board of India (SEBI)",
        "versions": [
            {
                "version_code": "2024-2025",
                "valid_from_year": 2024,
                "is_default": True,
                "templates": [
                    {
                        "code": "BRSR_P6_E1_ENERGY",
                        "title": "Total Electricity Consumption (Grid + Captive)",
                        "section": "Principle 6 - Energy",
                        "description": "Total electricity consumed by operations during the reporting financial year.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "kWh",
                        "is_required": True,
                        "phase_source_hint": "PHASE_2_ENERGY_ELECTRICITY",
                    },
                    {
                        "code": "BRSR_P6_E2_RENEWABLE",
                        "title": "Renewable Energy Share in Total Energy",
                        "section": "Principle 6 - Energy",
                        "description": "Percentage of total energy consumption derived from renewable sources (solar, wind, biomass, hydro).",
                        "data_type": DisclosureDataType.PERCENTAGE.value,
                        "unit": "%",
                        "is_required": True,
                        "phase_source_hint": "PHASE_6_ENERGY_RENEWABLE_SHARE",
                    },
                    {
                        "code": "BRSR_P6_E3_FUEL",
                        "title": "Total Fuel Consumption",
                        "section": "Principle 6 - Energy",
                        "description": "Total fuel consumed across stationary diesel, natural gas, furnace oil, petrol, and coal.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "GJ",
                        "is_required": True,
                        "phase_source_hint": "PHASE_2_ENERGY_FUEL",
                    },
                    {
                        "code": "BRSR_P6_W1_WATER_WITHDRAWAL",
                        "title": "Total Water Withdrawal by Source",
                        "section": "Principle 6 - Water",
                        "description": "Total water withdrawn across surface water, groundwater, municipal third-party, and seawater.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "kL",
                        "is_required": True,
                        "phase_source_hint": "PHASE_6_WATER_WITHDRAWAL",
                    },
                    {
                        "code": "BRSR_P6_W2_WATER_CONSUMPTION",
                        "title": "Total Water Consumption",
                        "section": "Principle 6 - Water",
                        "description": "Net water consumed across operations after subtracting treated wastewater discharge.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "kL",
                        "is_required": True,
                        "phase_source_hint": "PHASE_6_WATER_CONSUMPTION",
                    },
                    {
                        "code": "BRSR_P6_W3_WATER_INTENSITY",
                        "title": "Water Intensity per Rupee of Turnover",
                        "section": "Principle 6 - Water",
                        "description": "Water consumed divided by total standalone gross revenue (kL per INR revenue).",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "kL/INR",
                        "is_required": True,
                        "phase_source_hint": "PHASE_6_WATER_INTENSITY",
                    },
                    {
                        "code": "BRSR_P6_C1_SCOPE1",
                        "title": "Gross Scope 1 Emissions (Break-up of 7 GHGs)",
                        "section": "Principle 6 - Air & GHG",
                        "description": "Total Scope 1 emissions in metric tonnes of CO2 equivalent.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "tCO2e",
                        "is_required": True,
                        "phase_source_hint": "PHASE_3_LEDGER_SCOPE1",
                    },
                    {
                        "code": "BRSR_P6_C2_SCOPE2",
                        "title": "Gross Scope 2 Emissions (Location-Based)",
                        "section": "Principle 6 - Air & GHG",
                        "description": "Total Scope 2 indirect emissions from purchased electricity and utilities.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "tCO2e",
                        "is_required": True,
                        "phase_source_hint": "PHASE_3_LEDGER_SCOPE2_LOC",
                    },
                    {
                        "code": "BRSR_P6_C3_GHG_INTENSITY",
                        "title": "GHG Emissions Intensity per Rupee of Turnover",
                        "section": "Principle 6 - Air & GHG",
                        "description": "Total (Scope 1 + Scope 2 Location-Based) emissions in tCO2e per rupee of turnover.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "tCO2e/INR",
                        "is_required": True,
                        "phase_source_hint": "PHASE_3_GHG_INTENSITY",
                    },
                    {
                        "code": "BRSR_P6_WS1_WASTE_GEN",
                        "title": "Total Waste Generated",
                        "section": "Principle 6 - Waste",
                        "description": "Total hazardous and non-hazardous waste generated during the year.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "MT",
                        "is_required": True,
                        "phase_source_hint": "PHASE_6_WASTE_GEN",
                    },
                    {
                        "code": "BRSR_P6_WS2_WASTE_RECOVERED",
                        "title": "Total Waste Recycled, Reused or Recovered",
                        "section": "Principle 6 - Waste",
                        "description": "Waste recovered through recycling, reuse, composting, and co-processing.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "MT",
                        "is_required": True,
                        "phase_source_hint": "PHASE_6_WASTE_RECOVERED",
                    },
                    {
                        "code": "BRSR_P6_WS3_WASTE_DISPOSED",
                        "title": "Total Waste Disposed to Landfill",
                        "section": "Principle 6 - Waste",
                        "description": "Residual waste sent to secured landfill or incineration without energy recovery.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "MT",
                        "is_required": True,
                        "phase_source_hint": "PHASE_6_WASTE_DISPOSED",
                    },
                    {
                        "code": "BRSR_P6_TARGETS",
                        "title": "Emissions Reduction Targets & Progress",
                        "section": "Principle 6 - Strategy",
                        "description": "Organization's decarbonization targets, baseline years, milestones, and actual achievement.",
                        "data_type": DisclosureDataType.TEXT.value,
                        "unit": None,
                        "is_required": False,
                        "phase_source_hint": "PHASE_5_TARGETS",
                    },
                ],
            }
        ],
    },
    {
        "code": FrameworkCode.BRSR_CORE.value,
        "name": "SEBI BRSR Core Format",
        "description": "Sub-set of BRSR KPIs mandated for reasonable assurance for top 1,000 listed entities in India.",
        "governing_body": "Securities and Exchange Board of India (SEBI)",
        "versions": [
            {
                "version_code": "2024-2025",
                "valid_from_year": 2024,
                "is_default": True,
                "templates": [
                    {
                        "code": "BRSR_CORE_E1_ENERGY_INTENSITY",
                        "title": "Energy Intensity per Rupee of Turnover (Core)",
                        "section": "BRSR Core - Energy",
                        "description": "Total energy consumed (Joules/kWh) per rupee of turnover, subject to mandatory reasonable assurance.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "kWh/INR",
                        "is_required": True,
                    },
                    {
                        "code": "BRSR_CORE_W1_WATER_INTENSITY",
                        "title": "Water Consumption Intensity per Rupee of Turnover (Core)",
                        "section": "BRSR Core - Water",
                        "description": "Water consumed in kL per rupee of turnover, subject to assurance.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "kL/INR",
                        "is_required": True,
                    },
                    {
                        "code": "BRSR_CORE_C1_SCOPE1_INTENSITY",
                        "title": "Scope 1 Emissions Intensity per Rupee of Turnover (Core)",
                        "section": "BRSR Core - GHG",
                        "description": "Scope 1 emissions in tCO2e per rupee of turnover.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "tCO2e/INR",
                        "is_required": True,
                    },
                    {
                        "code": "BRSR_CORE_C2_SCOPE2_INTENSITY",
                        "title": "Scope 2 Emissions Intensity per Rupee of Turnover (Core)",
                        "section": "BRSR Core - GHG",
                        "description": "Scope 2 location-based emissions in tCO2e per rupee of turnover.",
                        "data_type": DisclosureDataType.NUMERIC.value,
                        "unit": "tCO2e/INR",
                        "is_required": True,
                    },
                    {
                        "code": "BRSR_CORE_WS1_WASTE_RECOVERY_RATIO",
                        "title": "Waste Recovery / Circularity Ratio (Core)",
                        "section": "BRSR Core - Waste",
                        "description": "Percentage of total waste recovered through recycling or reuse.",
                        "data_type": DisclosureDataType.PERCENTAGE.value,
                        "unit": "%",
                        "is_required": True,
                    },
                ],
            }
        ],
    },
]


class FrameworkRegistryService:
    """Service to ensure frameworks and versioned templates are seeded and queried."""

    @staticmethod
    def seed_frameworks_if_empty(db: Session) -> None:
        """Seeds the standard compliance frameworks and default templates if table is empty."""
        existing_count = db.query(ComplianceFramework).count()
        if existing_count > 0:
            return

        for fw_dict in DEFAULT_FRAMEWORKS:
            framework = ComplianceFramework(
                code=fw_dict["code"],
                name=fw_dict["name"],
                description=fw_dict.get("description"),
                governing_body=fw_dict["governing_body"],
                is_active=True,
            )
            db.add(framework)
            db.flush()

            for ver_dict in fw_dict.get("versions", []):
                ver = FrameworkVersion(
                    framework_code=framework.code,
                    version_code=ver_dict["version_code"],
                    valid_from_year=ver_dict["valid_from_year"],
                    valid_to_year=ver_dict.get("valid_to_year"),
                    is_default=ver_dict.get("is_default", False),
                )
                db.add(ver)
                db.flush()

                for tmpl_dict in ver_dict.get("templates", []):
                    tmpl = DisclosureTemplate(
                        framework_code=framework.code,
                        version_code=ver.version_code,
                        framework_version_id=ver.id,
                        code=tmpl_dict["code"],
                        title=tmpl_dict["title"],
                        section=tmpl_dict["section"],
                        description=tmpl_dict.get("description"),
                        reporting_instructions=tmpl_dict.get("reporting_instructions"),
                        data_type=tmpl_dict["data_type"],
                        unit=tmpl_dict.get("unit"),
                        is_required=tmpl_dict.get("is_required", True),
                        iso_category=tmpl_dict.get("iso_category"),
                        phase_source_hint=tmpl_dict.get("phase_source_hint"),
                    )
                    db.add(tmpl)
        db.commit()

    @staticmethod
    def get_frameworks(db: Session, active_only: bool = True) -> List[ComplianceFramework]:
        FrameworkRegistryService.seed_frameworks_if_empty(db)
        query = db.query(ComplianceFramework)
        if active_only:
            query = query.filter(ComplianceFramework.is_active.is_(True))
        return query.all()

    @staticmethod
    def get_framework_by_code(db: Session, code: str) -> Optional[ComplianceFramework]:
        FrameworkRegistryService.seed_frameworks_if_empty(db)
        return db.query(ComplianceFramework).filter(ComplianceFramework.code == code).first()

    @staticmethod
    def get_templates(
        db: Session,
        framework_code: str,
        version_code: Optional[str] = None
    ) -> List[DisclosureTemplate]:
        FrameworkRegistryService.seed_frameworks_if_empty(db)
        query = db.query(DisclosureTemplate).filter(DisclosureTemplate.framework_code == framework_code)
        if version_code:
            query = query.filter(DisclosureTemplate.version_code == version_code)
        else:
            # find default version
            ver = db.query(FrameworkVersion).filter(
                FrameworkVersion.framework_code == framework_code,
                FrameworkVersion.is_default.is_(True)
            ).first()
            if ver:
                query = query.filter(DisclosureTemplate.version_code == ver.version_code)
        return query.order_by(DisclosureTemplate.section, DisclosureTemplate.code).all()

