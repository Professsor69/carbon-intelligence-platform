"""Authoritative Emission Factor Registry Service."""

from datetime import datetime, date
from typing import List, Dict, Any, Optional
from sqlalchemy.orm import Session
from sqlalchemy import select, and_, or_, desc

from app.models.emission_factor import EmissionFactor, EmissionFactorStatus


OFFICIAL_INITIAL_FACTORS = [
    # ── India Central Electricity Authority (CEA) CO2 Baseline Database Ver 19 ──
    {
        "name": "India National Grid Electricity (CEA Ver 19)",
        "category": "ELECTRICITY",
        "activity_type": "grid_electricity",
        "applicable_activity": "Electricity consumed from the Indian National Grid",
        "geography": "IN",
        "factor": 0.716,
        "unit": "kWh",
        "factor_unit": "kg_co2e_per_kwh",
        "gas_coverage": {"co2": 0.712, "ch4": 0.001, "n2o": 0.003},
        "source_organization": "CEA",
        "source": "CEA CO2 Baseline Database for the Indian Power Sector, Ver 19.0 (2024)",
        "source_reference": "Government of India, Ministry of Power, Central Electricity Authority",
        "publication_year": 2024,
        "version": "19.0",
        "effective_from": date(2023, 4, 1),
        "effective_to": date(2025, 3, 31),
        "approval_status": EmissionFactorStatus.APPROVED,
    },
    {
        "name": "India Northern/Eastern/Western/North-Eastern Grid (NEWNE)",
        "category": "ELECTRICITY",
        "activity_type": "grid_electricity",
        "applicable_activity": "Sub-grid electricity for NEWNE synchronous region",
        "geography": "IN-NEWNE",
        "factor": 0.725,
        "unit": "kWh",
        "factor_unit": "kg_co2e_per_kwh",
        "gas_coverage": {"co2": 0.720, "ch4": 0.001, "n2o": 0.004},
        "source_organization": "CEA",
        "source": "CEA CO2 Baseline Database, Ver 19.0 Regional Analysis",
        "source_reference": "CEA Regional Sub-grid Dispatch Tables",
        "publication_year": 2024,
        "version": "19.0",
        "effective_from": date(2023, 4, 1),
        "effective_to": date(2025, 3, 31),
        "approval_status": EmissionFactorStatus.APPROVED,
    },
    {
        "name": "India Southern Grid (SR)",
        "category": "ELECTRICITY",
        "activity_type": "grid_electricity",
        "applicable_activity": "Sub-grid electricity for Southern Region (SR)",
        "geography": "IN-SR",
        "factor": 0.698,
        "unit": "kWh",
        "factor_unit": "kg_co2e_per_kwh",
        "gas_coverage": {"co2": 0.693, "ch4": 0.001, "n2o": 0.004},
        "source_organization": "CEA",
        "source": "CEA CO2 Baseline Database, Ver 19.0 Regional Analysis",
        "source_reference": "CEA Southern Region Operations Review",
        "publication_year": 2024,
        "version": "19.0",
        "effective_from": date(2023, 4, 1),
        "effective_to": date(2025, 3, 31),
        "approval_status": EmissionFactorStatus.APPROVED,
    },

    # ── UK Department for Environment, Food & Rural Affairs (DEFRA 2024) ──
    {
        "name": "UK Grid Electricity (DEFRA 2024)",
        "category": "ELECTRICITY",
        "activity_type": "grid_electricity",
        "applicable_activity": "Electricity consumed from Great Britain national grid",
        "geography": "GB",
        "factor": 0.20705,
        "unit": "kWh",
        "factor_unit": "kg_co2e_per_kwh",
        "gas_coverage": {"co2": 0.2045, "ch4": 0.0008, "n2o": 0.0017},
        "source_organization": "DEFRA",
        "source": "UK Government GHG Conversion Factors for Company Reporting (2024)",
        "source_reference": "DESNZ / DEFRA Environmental Reporting Guidelines 2024",
        "publication_year": 2024,
        "version": "2024.1",
        "effective_from": date(2024, 1, 1),
        "effective_to": date(2024, 12, 31),
        "approval_status": EmissionFactorStatus.APPROVED,
    },
    {
        "name": "Diesel Fuel - 100% Mineral (DEFRA 2024)",
        "category": "STATIONARY_FUEL",
        "activity_type": "diesel",
        "applicable_activity": "Diesel combustion in stationary engines, generators or boilers",
        "geography": "GB",
        "factor": 2.68697,
        "unit": "liters",
        "factor_unit": "kg_co2e_per_liter",
        "gas_coverage": {"co2": 2.651, "ch4": 0.0005, "n2o": 0.035},
        "source_organization": "DEFRA",
        "source": "UK Government GHG Conversion Factors for Company Reporting (2024)",
        "source_reference": "DESNZ Fuels Sheet (Direct CO2e)",
        "publication_year": 2024,
        "version": "2024.1",
        "effective_from": date(2024, 1, 1),
        "effective_to": date(2024, 12, 31),
        "approval_status": EmissionFactorStatus.APPROVED,
    },
    {
        "name": "Natural Gas - Gross CV (DEFRA 2024)",
        "category": "STATIONARY_FUEL",
        "activity_type": "natural_gas",
        "applicable_activity": "Natural gas combustion in boilers and heating systems",
        "geography": "GB",
        "factor": 0.18293,
        "unit": "kWh",
        "factor_unit": "kg_co2e_per_kwh",
        "gas_coverage": {"co2": 0.1825, "ch4": 0.0002, "n2o": 0.0002},
        "source_organization": "DEFRA",
        "source": "UK Government GHG Conversion Factors for Company Reporting (2024)",
        "source_reference": "DESNZ Fuels Sheet (Gross CV)",
        "publication_year": 2024,
        "version": "2024.1",
        "effective_from": date(2024, 1, 1),
        "effective_to": date(2024, 12, 31),
        "approval_status": EmissionFactorStatus.APPROVED,
    },
    {
        "name": "Road Freight - Rigid HGV (DEFRA 2024)",
        "category": "FREIGHT_TRANSPORTATION",
        "activity_type": "hgv_rigid",
        "applicable_activity": "Heavy goods vehicle road haulage (Rigid >7.5t-17t)",
        "geography": "GB",
        "factor": 0.58231,
        "unit": "km",
        "factor_unit": "kg_co2e_per_km",
        "gas_coverage": {"co2": 0.575, "ch4": 0.0003, "n2o": 0.007},
        "source_organization": "DEFRA",
        "source": "UK Government GHG Conversion Factors for Company Reporting (2024)",
        "source_reference": "DESNZ Freighting Goods Tables",
        "publication_year": 2024,
        "version": "2024.1",
        "effective_from": date(2024, 1, 1),
        "effective_to": date(2024, 12, 31),
        "approval_status": EmissionFactorStatus.APPROVED,
    },

    # ── US Environmental Protection Agency (EPA eGRID 2022 / 2024 Summary) ──
    {
        "name": "US National Average Electricity (EPA eGRID)",
        "category": "ELECTRICITY",
        "activity_type": "grid_electricity",
        "applicable_activity": "Electricity consumed from the US contiguous national grid",
        "geography": "US",
        "factor": 0.3719,
        "unit": "kWh",
        "factor_unit": "kg_co2e_per_kwh",
        "gas_coverage": {"co2": 0.369, "ch4": 0.001, "n2o": 0.002},
        "source_organization": "EPA",
        "source": "US EPA Emissions & Generation Resource Integrated Database (eGRID2022)",
        "source_reference": "EPA eGRID Summary Tables, Output Emission Rates",
        "publication_year": 2024,
        "version": "2024.1",
        "effective_from": date(2023, 1, 1),
        "effective_to": date(2025, 12, 31),
        "approval_status": EmissionFactorStatus.APPROVED,
    },
    {
        "name": "US California Subregion CAMX (EPA eGRID)",
        "category": "ELECTRICITY",
        "activity_type": "grid_electricity",
        "applicable_activity": "WECC California grid subregion",
        "geography": "US-CAMX",
        "factor": 0.2248,
        "unit": "kWh",
        "factor_unit": "kg_co2e_per_kwh",
        "gas_coverage": {"co2": 0.223, "ch4": 0.0008, "n2o": 0.001},
        "source_organization": "EPA",
        "source": "US EPA eGRID2022 Subregion Resource Mix",
        "source_reference": "CAMX Regional Emission Profile Table",
        "publication_year": 2024,
        "version": "2024.1",
        "effective_from": date(2023, 1, 1),
        "effective_to": date(2025, 12, 31),
        "approval_status": EmissionFactorStatus.APPROVED,
    },
    {
        "name": "US Texas ERCOT Subregion ERCT (EPA eGRID)",
        "category": "ELECTRICITY",
        "activity_type": "grid_electricity",
        "applicable_activity": "ERCOT Texas regional grid",
        "geography": "US-ERCT",
        "factor": 0.3892,
        "unit": "kWh",
        "factor_unit": "kg_co2e_per_kwh",
        "gas_coverage": {"co2": 0.386, "ch4": 0.001, "n2o": 0.002},
        "source_organization": "EPA",
        "source": "US EPA eGRID2022 Subregion Resource Mix",
        "source_reference": "ERCT Regional Emission Profile Table",
        "publication_year": 2024,
        "version": "2024.1",
        "effective_from": date(2023, 1, 1),
        "effective_to": date(2025, 12, 31),
        "approval_status": EmissionFactorStatus.APPROVED,
    },

    # ── Additional Scope 1 Combustion & Fugitive Emission Factors ──
    {
        "name": "Petrol / Motor Gasoline (DEFRA 2024)",
        "category": "COMPANY_VEHICLES",
        "activity_type": "petrol",
        "applicable_activity": "Motor gasoline combustion in mobile company fleet or stationary engines",
        "geography": "GB",
        "factor": 2.31440,
        "unit": "liters",
        "factor_unit": "kg_co2e_per_liter",
        "gas_coverage": {"co2": 2.290, "ch4": 0.0012, "n2o": 0.0232},
        "source_organization": "DEFRA",
        "source": "UK Government GHG Conversion Factors for Company Reporting (2024)",
        "source_reference": "DESNZ Fuel Properties Tables",
        "publication_year": 2024,
        "version": "2024.1",
        "effective_from": date(2024, 1, 1),
        "effective_to": date(2024, 12, 31),
        "approval_status": EmissionFactorStatus.APPROVED,
    },
    {
        "name": "Refrigerant HFC-134a / R-134a (IPCC AR6 / DEFRA)",
        "category": "REFRIGERANTS",
        "activity_type": "r134a",
        "applicable_activity": "Fugitive leakage from chillers and air conditioning equipment",
        "geography": "GLOBAL",
        "factor": 1530.0,
        "unit": "kg",
        "factor_unit": "kg_co2e_per_kg",
        "gas_coverage": {"hfc134a": 1.0},
        "source_organization": "IPCC",
        "source": "IPCC Sixth Assessment Report (AR6) Working Group I GWP-100 Table",
        "source_reference": "IPCC AR6 Chapter 7 Table 7.15",
        "publication_year": 2021,
        "version": "AR6.1",
        "effective_from": date(2021, 1, 1),
        "effective_to": None,
        "approval_status": EmissionFactorStatus.APPROVED,
    },
    {
        "name": "Refrigerant Blend R-410A (IPCC AR6 / DEFRA)",
        "category": "REFRIGERANTS",
        "activity_type": "r410a",
        "applicable_activity": "Fugitive emissions from commercial VRF and rooftop HVAC systems",
        "geography": "GLOBAL",
        "factor": 2256.0,
        "unit": "kg",
        "factor_unit": "kg_co2e_per_kg",
        "gas_coverage": {"r410a": 1.0},
        "source_organization": "IPCC",
        "source": "IPCC Sixth Assessment Report (AR6) GWP-100 Table",
        "source_reference": "IPCC AR6 Report Section 7.SM",
        "publication_year": 2021,
        "version": "AR6.1",
        "effective_from": date(2021, 1, 1),
        "effective_to": None,
        "approval_status": EmissionFactorStatus.APPROVED,
    },

    # ── Scope 2 Market-Based Instruments (PPA, Green Tariffs, RECs) ──
    {
        "name": "100% Renewable Electricity (PPA / Bundled REC)",
        "category": "ELECTRICITY",
        "activity_type": "renewable_ppa",
        "applicable_activity": "Zero-emissions renewable electricity backed by contract instruments",
        "geography": "GLOBAL",
        "factor": 0.0,
        "unit": "kWh",
        "factor_unit": "kg_co2e_per_kwh",
        "gas_coverage": {"co2": 0.0, "ch4": 0.0, "n2o": 0.0},
        "source_organization": "GHG_PROTOCOL",
        "source": "GHG Protocol Scope 2 Guidance Market-Based Method",
        "source_reference": "Contractual Instruments Hierarchy (RECs, PPAs, GOs)",
        "publication_year": 2024,
        "version": "1.0",
        "effective_from": date(2020, 1, 1),
        "effective_to": None,
        "approval_status": EmissionFactorStatus.APPROVED,
    },

    # ── Scope 3 Value Chain Baseline Factors ──
    {
        "name": "Business Travel - Domestic Flight (DEFRA 2024)",
        "category": "BUSINESS_TRAVEL",
        "activity_type": "flight_domestic",
        "applicable_activity": "Domestic air passenger travel with radiative forcing",
        "geography": "GLOBAL",
        "factor": 0.24587,
        "unit": "km",
        "factor_unit": "kg_co2e_per_km",
        "gas_coverage": {"co2": 0.241, "ch4": 0.0001, "n2o": 0.0047},
        "source_organization": "DEFRA",
        "source": "UK Government GHG Conversion Factors for Company Reporting (2024)",
        "source_reference": "DESNZ Business Travel - Air Sheet",
        "publication_year": 2024,
        "version": "2024.1",
        "effective_from": date(2024, 1, 1),
        "effective_to": date(2024, 12, 31),
        "approval_status": EmissionFactorStatus.APPROVED,
    },
    {
        "name": "Business Travel - Long-Haul Flight (DEFRA 2024)",
        "category": "BUSINESS_TRAVEL",
        "activity_type": "flight_long_haul",
        "applicable_activity": "International long-haul air passenger travel (>3,700km)",
        "geography": "GLOBAL",
        "factor": 0.19309,
        "unit": "km",
        "factor_unit": "kg_co2e_per_km",
        "gas_coverage": {"co2": 0.189, "ch4": 0.0001, "n2o": 0.0039},
        "source_organization": "DEFRA",
        "source": "UK Government GHG Conversion Factors for Company Reporting (2024)",
        "source_reference": "DESNZ Business Travel - Air Sheet",
        "publication_year": 2024,
        "version": "2024.1",
        "effective_from": date(2024, 1, 1),
        "effective_to": date(2024, 12, 31),
        "approval_status": EmissionFactorStatus.APPROVED,
    },
    {
        "name": "Employee Commuting - Average Passenger Car (DEFRA 2024)",
        "category": "EMPLOYEE_COMMUTING",
        "activity_type": "car_commuting",
        "applicable_activity": "Employee commute by average petrol/diesel passenger car",
        "geography": "GLOBAL",
        "factor": 0.17048,
        "unit": "km",
        "factor_unit": "kg_co2e_per_km",
        "gas_coverage": {"co2": 0.168, "ch4": 0.0002, "n2o": 0.0022},
        "source_organization": "DEFRA",
        "source": "UK Government GHG Conversion Factors for Company Reporting (2024)",
        "source_reference": "DESNZ Passenger Vehicles Sheet",
        "publication_year": 2024,
        "version": "2024.1",
        "effective_from": date(2024, 1, 1),
        "effective_to": date(2024, 12, 31),
        "approval_status": EmissionFactorStatus.APPROVED,
    },
    {
        "name": "Commercial Waste - Landfill Disposal (DEFRA 2024)",
        "category": "WASTE",
        "activity_type": "landfill",
        "applicable_activity": "Municipal and commercial solid waste sent to landfill",
        "geography": "GLOBAL",
        "factor": 0.58618,
        "unit": "kg",
        "factor_unit": "kg_co2e_per_kg",
        "gas_coverage": {"co2": 0.052, "ch4": 0.534, "n2o": 0.0001},
        "source_organization": "DEFRA",
        "source": "UK Government GHG Conversion Factors for Company Reporting (2024)",
        "source_reference": "DESNZ Waste Disposal Tables",
        "publication_year": 2024,
        "version": "2024.1",
        "effective_from": date(2024, 1, 1),
        "effective_to": date(2024, 12, 31),
        "approval_status": EmissionFactorStatus.APPROVED,
    },
    {
        "name": "Commercial Waste - Closed-Loop Recycling (DEFRA 2024)",
        "category": "WASTE",
        "activity_type": "recycling",
        "applicable_activity": "Commercial waste diverted to material recovery and recycling",
        "geography": "GLOBAL",
        "factor": 0.02129,
        "unit": "kg",
        "factor_unit": "kg_co2e_per_kg",
        "gas_coverage": {"co2": 0.020, "ch4": 0.0008, "n2o": 0.0004},
        "source_organization": "DEFRA",
        "source": "UK Government GHG Conversion Factors for Company Reporting (2024)",
        "source_reference": "DESNZ Waste Disposal Tables",
        "publication_year": 2024,
        "version": "2024.1",
        "effective_from": date(2024, 1, 1),
        "effective_to": date(2024, 12, 31),
        "approval_status": EmissionFactorStatus.APPROVED,
    },
    {
        "name": "Purchased Goods - Generic Manufacturing Goods",
        "category": "PURCHASED_GOODS",
        "activity_type": "purchased_goods",
        "applicable_activity": "Scope 3 Category 1 purchased physical goods and raw materials",
        "geography": "GLOBAL",
        "factor": 1.8500,
        "unit": "kg",
        "factor_unit": "kg_co2e_per_kg",
        "gas_coverage": {"co2": 1.75, "ch4": 0.06, "n2o": 0.04},
        "source_organization": "GHG_PROTOCOL",
        "source": "GHG Protocol Quantis Scope 3 Evaluator Benchmark",
        "source_reference": "Scope 3 Calculation Guidance Table 1.1",
        "publication_year": 2024,
        "version": "1.0",
        "effective_from": date(2022, 1, 1),
        "effective_to": None,
        "approval_status": EmissionFactorStatus.APPROVED,
    },
]


class FactorRegistryService:
    @staticmethod
    def ensure_official_factors_seeded(db: Session) -> int:
        """Seeds authoritative baseline factors from India CEA, DEFRA, and US EPA if absent."""
        seeded_count = 0
        for data in OFFICIAL_INITIAL_FACTORS:
            existing = db.execute(
                select(EmissionFactor).where(
                    and_(
                        EmissionFactor.source_organization == data["source_organization"],
                        EmissionFactor.geography == data["geography"],
                        EmissionFactor.activity_type == data["activity_type"],
                        EmissionFactor.version == data["version"],
                        EmissionFactor.organization_id.is_(None)
                    )
                )
            ).scalars().first()

            if not existing:
                factor = EmissionFactor(
                    name=data["name"],
                    category=data["category"],
                    activity_type=data["activity_type"],
                    applicable_activity=data["applicable_activity"],
                    geography=data["geography"],
                    region=data["geography"],
                    factor=data["factor"],
                    unit=data["unit"],
                    factor_unit=data["factor_unit"],
                    gas_coverage=data["gas_coverage"],
                    source_organization=data["source_organization"],
                    source=data["source"],
                    source_reference=data["source_reference"],
                    publication_year=data["publication_year"],
                    version=data["version"],
                    is_current_version=True,
                    effective_from=data["effective_from"],
                    effective_to=data["effective_to"],
                    approval_status=data["approval_status"],
                    organization_id=None,
                )
                db.add(factor)
                seeded_count += 1

        if seeded_count > 0:
            db.commit()
        return seeded_count

    @staticmethod
    def list_factors(
        db: Session,
        organization_id: Optional[str] = None,
        geography: Optional[str] = None,
        category: Optional[str] = None,
        source_org: Optional[str] = None,
        year: Optional[int] = None,
        search_query: Optional[str] = None,
        status: Optional[str] = None,
    ) -> List[EmissionFactor]:
        """Lists emission factors with multi-tenant filtering (global factors + tenant custom factors)."""
        # Ensure official registry factors are seeded
        FactorRegistryService.ensure_official_factors_seeded(db)

        # Base filter: either global factors (org_id is None) OR factors owned by the organization
        if organization_id:
            org_filter = or_(EmissionFactor.organization_id.is_(None), EmissionFactor.organization_id == organization_id)
        else:
            org_filter = EmissionFactor.organization_id.is_(None)

        query = select(EmissionFactor).where(org_filter)

        if geography:
            query = query.where(EmissionFactor.geography == geography.upper())
        if category:
            query = query.where(EmissionFactor.category == category.upper())
        if source_org:
            query = query.where(EmissionFactor.source_organization == source_org.upper())
        if year:
            query = query.where(EmissionFactor.publication_year == year)
        if status:
            query = query.where(EmissionFactor.approval_status == status.upper())
        else:
            query = query.where(EmissionFactor.approval_status != EmissionFactorStatus.ARCHIVED)

        if search_query:
            term = f"%{search_query.strip()}%"
            query = query.where(
                or_(
                    EmissionFactor.name.ilike(term),
                    EmissionFactor.activity_type.ilike(term),
                    EmissionFactor.source.ilike(term),
                    EmissionFactor.source_organization.ilike(term)
                )
            )

        query = query.order_by(
            EmissionFactor.geography,
            EmissionFactor.category,
            desc(EmissionFactor.publication_year)
        )
        return list(db.execute(query).scalars().all())

    @staticmethod
    def get_factor(db: Session, factor_id: str, organization_id: Optional[str] = None) -> Optional[EmissionFactor]:
        """Retrieves a single factor verifying organization ownership if custom."""
        factor = db.execute(select(EmissionFactor).where(EmissionFactor.id == factor_id)).scalars().first()
        if not factor:
            return None
        if factor.organization_id is not None and organization_id and factor.organization_id != organization_id:
            return None
        return factor

    @staticmethod
    def create_custom_factor(
        db: Session,
        organization_id: str,
        user_id: Optional[str],
        data: Dict[str, Any]
    ) -> EmissionFactor:
        """Creates a tenant-custom emission factor."""
        factor = EmissionFactor(
            organization_id=organization_id,
            created_by=user_id,
            name=data["name"],
            category=data["category"].upper(),
            activity_type=data["activity_type"],
            applicable_activity=data.get("applicable_activity"),
            geography=data.get("geography", "GLOBAL").upper(),
            region=data.get("geography", "GLOBAL").upper(),
            factor=float(data["factor"]),
            unit=data["unit"],
            factor_unit=data.get("factor_unit") or f"kg_co2e_per_{data['unit'].lower()}",
            gas_coverage=data.get("gas_coverage"),
            source_organization=data.get("source_organization", "Custom / Tenant"),
            source=data.get("source", "Custom Verified Emission Factor"),
            source_reference=data.get("source_reference"),
            publication_year=data.get("publication_year", datetime.now().year),
            version=data.get("version", "1.0"),
            is_current_version=True,
            effective_from=data.get("effective_from"),
            effective_to=data.get("effective_to"),
            approval_status=data.get("approval_status", EmissionFactorStatus.APPROVED),
        )
        db.add(factor)
        db.commit()
        db.refresh(factor)
        return factor

    @staticmethod
    def create_new_version(
        db: Session,
        factor_id: str,
        new_version_string: str,
        new_factor_value: float,
        effective_from: Optional[date] = None,
        effective_to: Optional[date] = None,
        user_id: Optional[str] = None,
        organization_id: Optional[str] = None,
    ) -> EmissionFactor:
        """
        Creates a new version of an emission factor, setting the prior version's is_current_version=False.
        """
        old_factor = db.execute(select(EmissionFactor).where(EmissionFactor.id == factor_id)).scalars().first()
        if not old_factor:
            raise ValueError("Emission factor not found.")

        # If custom factor, verify tenant ownership
        if old_factor.organization_id and organization_id and old_factor.organization_id != organization_id:
            raise ValueError("Not authorized to version this emission factor.")

        # Mark old version as not current
        old_factor.is_current_version = False
        if effective_from:
            from datetime import timedelta
            old_factor.effective_to = effective_from - timedelta(days=1)

        new_factor = EmissionFactor(
            organization_id=old_factor.organization_id,
            created_by=user_id or old_factor.created_by,
            name=old_factor.name,
            category=old_factor.category,
            activity_type=old_factor.activity_type,
            applicable_activity=old_factor.applicable_activity,
            geography=old_factor.geography,
            region=old_factor.region,
            factor=new_factor_value,
            unit=old_factor.unit,
            factor_unit=old_factor.factor_unit,
            gas_coverage=old_factor.gas_coverage,
            source_organization=old_factor.source_organization,
            source=old_factor.source,
            source_reference=old_factor.source_reference,
            publication_year=datetime.now().year,
            version=new_version_string,
            is_current_version=True,
            effective_from=effective_from,
            effective_to=effective_to,
            approval_status=EmissionFactorStatus.APPROVED,
        )
        db.add(new_factor)
        db.commit()
        db.refresh(new_factor)
        return new_factor
