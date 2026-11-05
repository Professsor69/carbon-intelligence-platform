# Carbon Intelligence Platform — Architecture Specification

## 1. System Topology Overview

```
                      +-----------------------------------------------+
                      |       Flutter Enterprise Web/Client App       |
                      |   (Riverpod 2.6 / GoRouter 14 / Dio / Canvas)  |
                      +-----------------------------------------------+
                                             |
                                             | HTTPS / REST (Bearer JWT Auth)
                                             v
                      +-----------------------------------------------+
                      |          FastAPI Enterprise Core API          |
                      |  (Pydantic v2 / Python 3.12+ / Security Gate)  |
                      +-----------------------------------------------+
                             |               |               |
              +--------------+               |               +---------------+
              |                              |                               |
              v                              v                               v
    +-------------------+          +-------------------+           +-------------------+
    | Accounting Engine |          | Predictive Models |           | Ingestion Worker  |
    | (Deterministic    |          | (ARIMA / Prophet  |           | (CSV / Excel /    |
    |  GHG Protocol)    |          |  Anomaly Forest)  |           |  Validation Bus)  |
    +-------------------+          +-------------------+           +-------------------+
              \                              |                               /
               \                             |                              /
                +----------------------------+-----------------------------+
                                             |
                              SQLAlchemy ORM | Alembic Migrations
                                             v
                      +-----------------------------------------------+
                      |       Supabase PostgreSQL Single Truth        |
                      |  - Multi-Tenant Isolated Schema               |
                      |  - Multi-Tier Organization Tree               |
                      |  - Immutable Double-Entry Emissions Ledger    |
                      |  - Global & India Emission Factors Registry   |
                      |  - Full Audit Log & Regulatory Snapshots      |
                      +-----------------------------------------------+
```

---

## 2. Target Project Folder Structure

### 2.1 Backend Architecture (`backend/app/`)
```
backend/
├── alembic/                          # Version-controlled schema migrations
│   ├── env.py
│   └── versions/                     # Linear Alembic migration files
├── app/
│   ├── api/
│   │   ├── deps.py                   # Strict auth deps: get_db, get_current_user, require_org_role
│   │   └── v1/
│   │       ├── router.py             # Master API v1 route aggregator
│   │       ├── auth.py               # Enterprise registration, login, refresh, logout
│   │       ├── organizations.py      # Hierarchy CRUD (Subsidiary, Location, Dept, Team)
│   │       ├── accounting.py         # Scopes 1, 2, 3 ledger calculation & queries
│   │       ├── data_ingestion.py     # CSV, Excel, manual entry validation & ingestion
│   │       ├── emission_factors.py   # Registry querying, custom factor creation, CEA/DEFRA
│   │       ├── intelligence.py       # ML trajectory forecasts, telemetry anomaly detection
│   │       ├── financial.py          # Carbon pricing, taxation liabilities, ETS exposure
│   │       ├── simulations.py        # What-If decarbonization scenarios, MACC curves
│   │       ├── targets.py            # SBTi 1.5°C targets, interim milestones, initiatives
│   │       ├── compliance.py         # BRSR Core, GHG Protocol, ISO 14064-1 reports
│   │       ├── personal.py           # Preserved personal tracking endpoints
│   │       └── admin.py              # Audit logs, members, role assignments, API keys
│   ├── core/
│   │   ├── config.py                 # Pydantic Settings, environment validation, CORS whitelist
│   │   ├── database.py               # SQLAlchemy Engine, SessionLocal, transaction helpers
│   │   ├── security.py               # Bcrypt password hashing, JWT encode/decode, token rotation
│   │   └── exceptions.py             # Custom domain exceptions and HTTP error handlers
│   ├── models/
│   │   ├── __init__.py               # Re-exports all SQLAlchemy Base models
│   │   ├── base.py                   # UUID primary key, timestamps, audit trail mixin
│   │   ├── user.py                   # Central User entity (system-wide authentication)
│   │   ├── organization.py           # Organization, Subsidiary, Location, Department, Team
│   │   ├── organization_member.py    # Multi-tenant user memberships, roles, permissions
│   │   ├── emission_factor.py        # Authoritative registry (India CEA, DEFRA, EPA, IPCC)
│   │   ├── emissions_ledger.py       # Immutable double-entry transaction records
│   │   ├── ingestion_batch.py        # File uploads, CSV/Excel parsing jobs, validation logs
│   │   ├── carbon_price.py           # Daily regional carbon taxes, ETS allowances, market indices
│   │   ├── target_initiative.py      # SBTi targets, decarbonization projects, CAPEX/OPEX
│   │   ├── scenario.py               # What-if simulation parameters and saved projection models
│   │   ├── compliance_report.py      # BRSR Core, ISO 14064-1, GHG Protocol filed snapshots
│   │   ├── audit_log.py              # Comprehensive tamper-evident system audit log
│   │   └── personal_*.py             # Preserved personal activities, profiles, scores
│   ├── schemas/                      # Strongly-typed Pydantic v2 schemas for all modules
│   └── services/
│       ├── auth_service.py           # Production auth, JWT lifecycle, RBAC validation
│       ├── org_hierarchy_service.py  # Hierarchy tree management, consolidation boundary logic
│       ├── calculation_service.py    # Deterministic GHG Protocol math engine
│       ├── factor_registry_service.py# Factor resolution with regional & temporal precedence
│       ├── ingestion_service.py      # Streamed CSV/Excel parser, column mapper, deduplication
│       ├── prediction_service.py     # Time-series ML forecasting & telemetry anomaly detector
│       ├── financial_service.py      # Carbon tax liability, ETS exposure, shadow price evaluator
│       ├── simulation_service.py     # Decarbonization scenario math & MACC calculator
│       ├── reporting_service.py      # India BRSR generator, ISO 14064-1 & GHG Protocol export
│       └── personal_service.py       # Preserved personal accounting service
├── main.py                           # Application factory, lifespan, CORS, middleware
├── requirements.txt
└── Dockerfile
```

### 2.2 Frontend Architecture (`frontend/lib/`)
```
frontend/lib/
├── app/
│   ├── app.dart                      # Root MaterialApp with CITheme & AppRouter
│   └── routes.dart                   # GoRouter with authentication & enterprise role guards
├── core/
│   ├── api/
│   │   ├── api_client.dart           # Dio instance with auth interceptor & refresh lock
│   │   ├── api_endpoints.dart        # Type-safe API URL registry
│   │   └── api_exceptions.dart       # HTTP error mappings and network error boundaries
│   ├── storage/
│   │   └── secure_storage.dart       # FlutterSecureStorage token persistence
│   ├── theme/
│   │   ├── colors.dart               # CIColors: Forest Green (#1B3826), Sage, Neutrals
│   │   ├── typography.dart           # CITypography: Inter headings, badges, data labels
│   │   ├── spacing.dart              # CISpacing: 4/8/12/16/24/32pt tokens
│   │   └── app_theme.dart            # ThemeData definitions preserving enterprise styling
│   └── utils/
│       ├── responsive.dart           # Breakpoint system: Desktop (1440), Tablet (1024), Mobile (390)
│       └── validators.dart           # Form validation rules
├── features/
│   ├── auth/                         # Login, Enterprise Registration, Password Reset
│   │   ├── controllers/auth_controller.dart
│   │   └── presentation/pages/
│   ├── enterprise/                   # Rebuilt Core Enterprise Suite
│   │   ├── overview/                 # Executive dashboard, total tCO2e, entity switcher
│   │   ├── organization/             # Hierarchy visualizer, subsidiary/facility/department CRUD
│   │   ├── accounting/               # Scope 1, 2, 3 ledgers, activity logs, location/market-based
│   │   ├── data_management/          # Ingestion wizard, CSV/Excel uploader, template generator
│   │   ├── intelligence/             # ML trajectory charts, anomaly alerts, AI recommendations
│   │   ├── financial_analysis/       # Dual-axis carbon cost charts, regional pricing, liabilities
│   │   ├── simulations/              # What-If scenario sandbox, MACC abatement curves
│   │   ├── targets/                  # SBTi targets, decarbonization initiatives, progress trackers
│   │   ├── compliance/               # Indian BRSR Core exporter, ISO 14064-1, GHG Protocol PDFs
│   │   └── administration/           # Users & roles, workspace settings, audit logs
│   └── personal/                     # Preserved personal footprint tracker (US-01)
└── shared/
    └── widgets/                      # Preserved CI design system components
        ├── ci_button.dart
        ├── ci_text_field.dart
        ├── ci_toggle.dart
        ├── ci_card.dart
        ├── ci_auth_layout.dart
        └── ci_responsive_container.dart
```

---

## 3. Core Domain Models

### 3.1 Organization Hierarchy Model
The platform models corporate structure via a self-referencing and tiered relational model supporting both Simple and Advanced modes:

```
[ organizations (Holding / Company) ]
        |
        +-- 1:N --> [ subsidiaries (Legal entities / SPVs) ]
                         |
                         +-- 1:N --> [ locations (Facilities / Plants / Offices) ]
                                          |
                                          +-- 1:N --> [ departments (Divisions / Ops) ]
                                                           |
                                                           +-- 1:N --> [ teams (Cost Centers) ]
```

- **Consolidation Boundaries**: Organizations configure their accounting boundary (`OPERATIONAL_CONTROL`, `FINANCIAL_CONTROL`, or `EQUITY_SHARE`).
- **Scoped Permissions**: Users can be assigned roles globally at the Organization level or scoped specifically to a Subsidiary, Location, or Department.

### 3.2 Immutable Emissions Ledger Model
Emissions are tracked as double-entry immutable records:
- **`activity_record_id`**: Unique UUID.
- **`tenant_id`**: Foreign key to `organizations.id` (strictly indexed).
- **`hierarchy_node_id`**: Scoped location, facility, or department ID.
- **`activity_date`**: Exact timestamp or reporting period (YYYY-MM).
- **`scope`**: `SCOPE_1`, `SCOPE_2_LOCATION`, `SCOPE_2_MARKET`, `SCOPE_3`.
- **`ghg_category`**: Standard GHG Protocol category (e.g., Stationary Combustion, Purchased Electricity, Cat 4 Upstream Transport).
- **`raw_amount` & `raw_unit`**: The measured operational input (e.g., 14,500 L of diesel, 240,000 kWh of grid power).
- **`emission_factor_id`**: Exact reference to the factor applied.
- **`calculated_emissions_tco2e`**: Math output in metric tonnes CO₂e.
- **`ghg_breakdown`**: JSONB containing constituent gases (`co2_kg`, `ch4_kg`, `n2o_kg`, `hfcs_kg`).
- **`provenance`**: Ingestion batch ID, uploaded filename, entry method (`MANUAL`, `CSV`, `EXCEL`, `IOT_METER`).
- **`verification_status`**: `DRAFT`, `SUBMITTED`, `VERIFIED`, `AUDITED`.

### 3.3 Emission Factor Registry (Global & India-Specific)
A versioned, authoritative emission factor registry:
- **India Dataset**:
  - Central Electricity Authority (CEA) CO₂ Baseline Database for the Indian Power Sector (User/Grid average, Weighted Average Emission Rate ~0.71–0.82 kg CO₂/kWh).
  - Indian Bureau of Energy Efficiency (BEE) and MoEFCC specific fuel emission factors.
- **Global Datasets**:
  - UK DEFRA / BEIS Greenhouse Gas Reporting conversion factors.
  - US EPA GHG Emission Factors Hub (eGRID sub-regional factors for US electricity grids).
  - IPCC Fifth and Sixth Assessment Reports (Global Warming Potentials: GWP AR5 / AR6).
  - IEA Country-specific electricity grid emission factors.
- **Hierarchy of Factor Resolution**:
  1. Organization-specific custom verified factor (e.g., supplier-specific EPD or utility contract).
  2. Regional/State factor (e.g., Indian Northern/Western regional grid, US eGRID subregion).
  3. National factor (e.g., CEA National Grid, DEFRA UK Grid).
  4. Global IPCC baseline default.

### 3.4 Data Ingestion Pipeline
```
[ File Upload / Manual Entry ]
             │
             ▼
[ Streamed Validation & Header Normalization ] ──(Invalid Format)──> [ Row-Level Error Report ]
             │
             ▼
[ Schema & Unit Mapping Engine ] (Convert kWh, therms, MWh, liters, gallons, tonne-km)
             │
             ▼
[ Deterministic Calculation Worker ] (Lookup Factor → Multiply → Compute tCO₂e)
             │
             ▼
[ Anomaly & Duplicate Detection ] (Flag statistical outliers > 3σ from historical baseline)
             │
             ▼
[ Supabase PostgreSQL Emissions Ledger ] (Atomic Transaction Commit)
```

---

## 4. Authentication, Tenancy & Security Architecture

1. **Supabase Auth Single Identity Provider**:
   - Supabase Auth functions as the single IdP for user registration, login, logout, and password recovery.
   - Tokens issued by Supabase Auth (or the enterprise auth service) are validated in FastAPI via `get_current_user` in `backend/app/api/deps.py`.
   - Supports Supabase JWT claims (`aud="authenticated"`, `role="authenticated"`, `sub=<user_id>`, `email`) validated against `SUPABASE_JWT_SECRET` with HS256/RS256 signature verification.
   - All unauthenticated requests to protected endpoints return HTTP 401 with `WWW-Authenticate: Bearer`.
   - Legacy custom competing password systems, automatic Acme Corp provisioning, and demo user fallbacks have been completely excised.

2. **Hierarchical Organization Model (`organization_units`)**:
   - Corporate structures are modeled using a unified, self-referencing hierarchy model in `backend/app/models/organization_unit.py`.
   - Supports both configured structures:
     - **Simple**: Company → Department → Employees.
     - **Advanced**: Company → Subsidiary → Location → Department → Team.
   - Unit types: `SUBSIDIARY`, `LOCATION`, `DEPARTMENT`, `TEAM`.
   - Relational parent-child tree with self-referential foreign key `parent_id` and recursive CTE tree resolution.
   - Endpoints in `backend/app/api/v1/organizations.py` provide full CRUD, `/tree` navigation, and unit validation preventing circular ancestry.

3. **Role-Based Access Control (RBAC) & Tenant Isolation**:
   - Enforced Enterprise Roles:
     - `ORG_ADMIN`: Full administrative control, organization settings, unit structuring, member management.
     - `SUSTAINABILITY_MANAGER`: Data ingestion, emissions ledger calculations, factor management, targets, and reporting.
     - `FACILITY_MANAGER`: Scoped to assigned operational locations/facilities for activity logging and meter data.
     - `AUDITOR`: Read-only access to emissions records, calculations, factor provenance, and compliance reports.
     - `VIEWER`: High-level dashboard viewing with no write permissions.
   - Every protected enterprise endpoint verifies:
     1. Authenticated identity (`get_current_user`).
     2. Active organization membership (`require_org_member`).
     3. Minimum required enterprise role (`require_roles(...)`).
     4. Record ownership and tenant boundaries (`organization_id == target_org.id`).
   - Frontend-supplied organization IDs are never trusted without backend validation.

4. **PostgreSQL Row-Level Security (RLS) Boundaries**:
   - Secondary security boundary codified in `supabase/rls_policies.sql`.
   - Helper functions: `auth_user_id()`, `is_org_member(org_id)`, `is_org_admin(org_id)`.
   - RLS enabled across `organizations`, `organization_members`, `organization_units`, `activity_records`, `compliance_reports`, and `audit_logs`.
   - Guarantees tenant isolation at the database layer even if application layers are bypassed.
   - Supabase service-role keys are strictly kept server-side in backend environment variables and never exposed to Flutter client code.

5. **CORS & Network Boundaries**:
   - FastAPI CORS middleware restricted strictly to verified frontend application origins configured via `CORS_ORIGINS`.
   - Wildcard `*` origins with credentials are fully prohibited.

6. **Flutter Client Navigation & Route Guards**:
   - Synchronous GoRouter `redirect` in `frontend/lib/app/routes.dart` backed by `CISecureStorage.instance.hasValidToken`.
   - Unauthenticated requests to `/enterprise/*` or `/personal/*` immediately redirect to `/login`.
   - Synchronous token memory caching ensures fast widget test execution and smooth frame rendering.
   - Clean loading, empty, and error states replace all previous demo fallbacks.

---

## 9. Phase 2 — Data Ingestion & Authoritative Emission Factor Registry

### 9.1 Data Ingestion Architecture & Pipeline
The Phase 2 ingestion engine implements a robust 4-stage pipeline for ingesting operational activity data into the platform:

```
[Raw File (CSV / XLSX)] 
          │
          ▼
1. Native File Parser (`file_parser.py`)
   - High-throughput CSV parsing with dialect autodetection.
   - Native Excel (.xlsx) parsing using Python standard library `zipfile` + `xml.etree.ElementTree`. Zero external C/Python dependencies.
   - Extracts headers and preview rows without memory bloat.
          │
          ▼
2. Schema & Column Mapping (`ingestion_service.py`)
   - Auto-suggests column mappings using synonym matching for activity_date, category, quantity, unit, source_supplier, and notes.
   - Validates user-confirmed column mapping against canonical schema requirements.
          │
          ▼
3. Validation & Duplicate Detection Engine
   - Row-level validation: verifies dates (ISO 8601, DMY, MDY), positive non-zero quantities, canonical category mappings, and supported units.
   - Cross-check duplicate detection: compares `(category, activity_date, quantity, unit, supplier)` against intra-batch entries and existing database records.
   - Produces structured error summaries (`row`, `field`, `error`, `raw_value`) and duplicate warnings without aborting valid rows.
          │
          ▼
4. Atomic Batch Commitment & Unit Normalization
   - Pre-converts all quantities to canonical standard units (`kWh`, `liters`, `kg`, `km`, `tonne-km`) via `unit_converter.py`.
   - Executes atomic commit inside a database transaction: persists all valid rows to `activity_records` and updates batch status to `COMMITTED`. If any unhandled exception occurs, rolls back cleanly.
   - Prevents duplicate commits through state machine enforcement (`UPLOADED` -> `VALIDATED` -> `COMMITTED` / `CANCELLED`).

### 9.2 Canonical Activity Data Schema (`activity_records`)
- **`organization_id`**: Foreign key to `organizations.id` with cascade deletion; strictly isolated per tenant.
- **`unit_id`**: Optional reference to `organization_units.id` assigning the activity to a specific facility, subsidiary, or department.
- **`category`**: Standardized enum (`ELECTRICITY`, `STATIONARY_FUEL`, `COMPANY_VEHICLES`, `REFRIGERANTS`, `BUSINESS_TRAVEL`, `EMPLOYEE_COMMUTING`, `PURCHASED_GOODS`, `WASTE`, `FREIGHT_TRANSPORTATION`).
- **`activity_date` & `reporting_period`**: Operational date and accounting period string (e.g. `2026-03`).
- **`quantity` & `unit`**: Raw input values as reported by the supplier or utility bill.
- **`normalized_quantity` & `normalized_unit`**: Converted standard values for calculation consistency.
- **`source_supplier`**: Name of the vendor, utility, or carrier providing the service.
- **`data_source` & `import_batch_id`**: Audit lineage tracking (`MANUAL`, `CSV_IMPORT`, `EXCEL_IMPORT`).
- **`review_status`**: Verification workflow (`DRAFT`, `PENDING_REVIEW`, `VERIFIED`, `REJECTED`).

### 9.3 Authoritative Emission Factor Registry
- **Centralized Versioned Model (`emission_factors`)**:
  - Stores emission factors with full provenance: `name`, `category`, `geography`, `applicable_activity`, `unit`, `co2e_factor`, `factor_unit`, `gas_coverage` (JSON breakdown of CO2, CH4, N2O), `source_organization`, `source_reference`, `publication_year`, `version`, `effective_from`, `effective_to`, `approval_status`.
  - Authoritative datasets seeded with verified sources:
    - **India CEA**: CO2 baseline database v19 for national grid (0.716 kg CO2/kWh) and regional grids.
    - **UK DEFRA**: 2024 conversion factors for UK grid electricity, diesel fuel, petrol, natural gas, short/long-haul air travel, and freight transport.
    - **US EPA eGRID**: 2024 subregion factors including US National Average, CAMX (California), and ERCT (Texas).
  - Versioning Engine: Superseding a factor automatically deprecates previous versions and marks the new version as active (`is_current_version=True`), providing an immutable audit trail for historical carbon accounting.

### 9.4 Core GHG Protocol Carbon Accounting Engine & Canonical Ledger Architecture (Phase 3)
The Phase 3 carbon accounting engine implements a modular, deterministic, double-entry emissions ledger aligning with the GHG Protocol Corporate Standard, ISO 14064-1:2018, and Indian BRSR Core requirements.

```
+─────────────────────────────────────────────────────────────────────────────────────────+
|                                    ACTIVITY RECORD                                      |
|  - Category: Scope 1 / 2 / 15 Scope 3 Categories                                        |
|  - Normalized Quantity & Unit (kWh, Liters, kg, km, tonne-km)                           |
|  - Verification Status: VERIFIED (Official Inventory) vs PENDING / DRAFT                |
+─────────────────────────────────────────────────────────────────────────────────────────+
                                             │
                                             ▼
+─────────────────────────────────────────────────────────────────────────────────────────+
|                             FACTOR RESOLUTION PIPELINE                                  |
|  - Match: Category + Activity Type + Geography (Hierarchy: Org -> Region -> Country ->   |
|           Global) + Normalized Unit Compatibility                                       |
|  - Strict Invariant: Missing or incompatible factors are explicitly REJECTED with       |
|    FactorResolutionError. ZERO silent fallbacks to unrelated factors.                    |
+─────────────────────────────────────────────────────────────────────────────────────────+
                                             │
                                             ▼
+─────────────────────────────────────────────────────────────────────────────────────────+
|                         DETERMINISTIC CALCULATION ENGINE                                |
|  - Arithmetic: Strict Python Decimal arithmetic (ROUND_HALF_UP, 6 decimal precision).   |
|  - GWP Registry: Explicitly versioned IPCC 100-year GWPs (AR6 vs AR5).                   |
|    * AR6: CO2=1, CH4=27.9, N2O=273, SF6=25200, NF3=17400, HFC-134a=1530, R-410A=2255.5  |
|    * AR5: CO2=1, CH4=28.0, N2O=265, SF6=23500, NF3=16100, HFC-134a=1300, R-410A=2087.5  |
|  - Scope 1: Stationary Combustion, Mobile Combustion, Fugitive Emissions, Process Emiss.|
|  - Scope 2 Dual Reporting:                                                             |
|    * Location-Based: Normalized kWh * Grid Baseline Factor (e.g. India CEA 0.716 kg/kWh)|
|    * Market-Based: Normalized kWh * Contract Factor (e.g. 100% Solar PPA = 0.0 kg/kWh)   |
|    * Dual Invariant: Independent ledger records; headline total NEVER adds them together|
|  - Scope 3: Complete coverage of all 15 GHG Protocol Categories.                        |
+─────────────────────────────────────────────────────────────────────────────────────────+
                                             │
                                             ▼
+─────────────────────────────────────────────────────────────────────────────────────────+
|                        CANONICAL AUDITABLE EMISSIONS LEDGER                             |
|  Table: `emissions_ledger`                                                              |
|  - Organization ID & Unit ID (Hierarchical multi-tenant isolation)                      |
|  - Scope (`SCOPE_1`, `SCOPE_2_LOCATION`, `SCOPE_2_MARKET`, `SCOPE_3`)                   |
|  - Category, Subcategory, Raw Quantity & Unit, Normalized Quantity & Unit               |
|  - Factor ID, Version, Source, Geography, Applied Factor Value                          |
|  - GWP Version, Individual Gas Breakdown (`co2_kg`, `ch4_kg`, `n2o_kg`, `gas_emissions`)|
|  - Calculated `emissions_kg_co2e` and `emissions_tco2e`                                 |
|  - Calculation Method (`LOCATION_BASED`, `MARKET_BASED_INSTRUMENT`, etc.)                |
|  - Immutability & Audit Lineage: Historical calculations are NEVER silently overwritten.|
|    Recalculation marks old records `is_superseded=True`, preserves provenance, and links |
|    `superseded_by_id` with an explicit mandatory `recalculation_reason`.                |
+─────────────────────────────────────────────────────────────────────────────────────────+
                                             │
                                             ▼
+─────────────────────────────────────────────────────────────────────────────────────────+
|                        ORGANIZATIONAL CONSOLIDATION AGGREGATION                         |
|  - Operational Control (100% inclusion of controlled units)                             |
|  - Financial Control (100% inclusion of financial control boundary)                     |
|  - Equity Share (Pro-rata scaling based on `metadata_json.equity_percentage`)           |
|  - Zero Double Counting: Distinct activity aggregation prevents parent-child duplication|
+─────────────────────────────────────────────────────────────────────────────────────────+
```

### 9.5 Calculation Formulas & Scope Methodologies
1. **Scope 1 Stationary & Mobile Combustion**:
   $$\text{Emissions}_{\text{kg CO}_2\text{e}} = \text{Normalized Quantity} \times \text{Emission Factor Value}$$
   When constituent gases are reported, total $\text{CO}_2\text{e}$ is determined by:
   $$\text{Emissions}_{\text{kg CO}_2\text{e}} = \sum_{g} \left( \text{Mass}_g \times \text{GWP}_g \right)$$
2. **Scope 2 Dual-Reporting**:
   - Location-Based: $\text{Quantity}_{\text{kWh}} \times \text{Grid Factor}_{\text{kg CO}_2\text{e}/\text{kWh}}$
   - Market-Based: $\text{Quantity}_{\text{kWh}} \times \text{Contract Factor}_{\text{kg CO}_2\text{e}/\text{kWh}}$ (or 0.0 for certified 100% RE PPA/REC).
3. **Scope 3 Value Chain (All 15 Categories)**:
   - Evaluated using average-data, supplier-specific, distance-based, or waste-type factors.
   - All 15 standard categories are supported:
     1. Purchased Goods and Services
     2. Capital Goods
     3. Fuel- and Energy-Related Activities (not included in Scope 1 or Scope 2)
     4. Upstream Transportation and Distribution
     5. Waste Generated in Operations
     6. Business Travel
     7. Employee Commuting
     8. Upstream Leased Assets
     9. Downstream Transportation and Distribution
     10. Processing of Sold Products
     11. Use of Sold Products
     12. End-of-Life Treatment of Sold Products
     13. Downstream Leased Assets
     14. Franchises
     15. Investments

---

## 10. Phase 4 — Carbon Intelligence & Predictive Analytics Architecture

### 10.1 Architectural Decoupling & Authority Separation
The Phase 4 Carbon Intelligence Engine is built on a strict one-way dependency model:
- **Authoritative Single Source of Truth**: The Phase 3 deterministic accounting engine (`emissions_ledger`) is the immutable foundation.
- **Strict Immutability Invariant**: ML models, statistical forecasting algorithms, anomaly detection routines, and recommendation heuristics read verified official ledger records (`is_official_inventory = True`, `is_superseded = False`) as input, but **NEVER modify, delete, supersede, or write to official accounting ledger entries**.
- **Separate Intelligence Tables**: Forecasts (`emissions_forecasts`), anomalies (`emissions_anomalies`), and reduction initiatives (`reduction_recommendations`) reside in their own tables with foreign-key traceability to ledger entries and activity records.

```
+───────────────────────────────────────────────────────────────────────────+
|               OFFICIAL ACCOUNTING LEDGER (Phase 3 Foundation)             |
|                 `emissions_ledger` (Immutable & Authoritative)            |
+───────────────────────────────────────────────────────────────────────────+
                                     │ (Read-Only Analytical Input)
                                     ▼
+───────────────────────────────────────────────────────────────────────────+
|                 PHASE 4 CARBON INTELLIGENCE ENGINE PIPELINE               |
|                                                                           |
|  ┌─────────────────────┐  ┌─────────────────────┐  ┌───────────────────┐  |
|  │   Hotspot Engine    │  │    Trend Engine     │  │ Forecasting Engine│  |
|  │ - Category Rankings │  │ - Multi-period Roll │  │ - Linear Trend Reg│  |
|  │ - Unit Aggregation  │  │ - Scope Breakdowns  │  │ - Holt's Exp Smooth│  |
|  │ - Pareto Top 20%    │  │ - Verified Intensity│  │ - Backtesting Eval│  |
|  │ - Period Variance   │  │   (Revenue/HC/Area) │  │ - 80% & 95% Bounds│  |
|  └─────────────────────┘  └─────────────────────┘  └───────────────────┘  |
|  ┌──────────────────────────────────────────────┐  ┌───────────────────┐  |
|  │               Anomaly Engine                 │  │Recommendation Eng │  |
|  │ - Robust Z-Score (|z| >= 2.0 / 3.5)          │  │ - Transparent Calc│  |
|  │ - Interquartile Range (IQR Outliers)         │  │ - Scopes 1, 2 & 3 │  |
|  │ - Small-sample constraint handling           │  │ - Deterministic   │  |
|  │ - Severity grading (LOW, MED, HIGH, CRITICAL)│  │ - Optional AI Exp │  |
|  └──────────────────────────────────────────────┘  └───────────────────┘  |
+───────────────────────────────────────────────────────────────────────────+
                                     │
                                     ▼
+───────────────────────────────────────────────────────────────────────────+
|              PERSISTED PREDICTIVE & ACTIONABLE INTELLIGENCE               |
|  - `emissions_forecasts`: Predicted tCO2e, 80%/95% intervals, MAE, MAPE   |
|  - `emissions_anomalies`: Observed, Baseline, Deviation %, Traceability   |
|  - `reduction_recommendations`: Abatement tCO2e, Formulas, Interventions  |
+───────────────────────────────────────────────────────────────────────────+
                                     │
                                     ▼
+───────────────────────────────────────────────────────────────────────────+
|             FLUTTER ENTERPRISE CARBON INTELLIGENCE DASHBOARD              |
|  - Executive KPI Cards (Inventory, Hotspot, Forecast, Anomalies, Savings) |
|  - Hotspot Ranking & Pareto Concentration Ratio                           |
|  - Historical Trends & Physical Intensity Breakdown                       |
|  - Actual vs Predicted Forecast Chart with Confidence Intervals           |
|  - Statistical Anomaly Alerts with Severity Badges                        |
|  - Transparent Decarbonization Recommendations                            |
+───────────────────────────────────────────────────────────────────────────+
```

### 10.2 Model Selection, Backtesting, & Forecasting Methodology
1. **Candidate Models**:
   - **Linear Trend Regression**: Interpretable linear projection of directional drift.
   - **Holt's Linear Exponential Smoothing**: Dual-parameter ($\alpha$ level, $\beta$ trend) exponential smoothing responsive to recent changes.
   - **Simple / Weighted Moving Average**: Conservative baseline for steady operational facilities.
2. **Data Sufficiency Rules**:
   - **$N < 3$ Reporting Periods**: `INSUFFICIENT_DATA`. Model training is strictly avoided to prevent fabricating predictions.
   - **$3 \le N < 6$ Reporting Periods**: `LIMITED_DATA`. Fits interpretable linear regression baseline; calculates residual standard error for confidence intervals.
   - **$N \ge 6$ Reporting Periods**: `SUFFICIENT_DATA`. Evaluates candidate models via rolling holdout backtesting ($k = \min(2, N // 3)$ validation periods). The model with the lowest Mean Absolute Error (MAE) and Mean Absolute Percentage Error (MAPE) is selected and retrained on the full dataset.
3. **Prediction Intervals**:
   - Standard Error of the Estimate: $SE = \sqrt{\frac{\sum (y_i - \hat{y}_i)^2}{N - 2}}$.
   - $80\%$ Prediction Interval: $\hat{y} \pm 1.282 \times SE \times \sqrt{1 + \frac{h}{N}}$.
   - $95\%$ Prediction Interval: $\hat{y} \pm 1.960 \times SE \times \sqrt{1 + \frac{h}{N}}$.
   - Non-negativity constraint: Lower bounds are capped at $0.0\text{ tCO}_2\text{e}$.

### 10.3 Anomaly Detection Statistical Engine
1. **Standard & Robust Z-Scores**:
   - $z = \frac{|x_i - \mu|}{\sigma}$.
   - Small-sample constraint adjustment: In samples where $N \le 10$, the maximum possible sample Z-score is mathematically bounded by $\sqrt{N-1}$. Thresholds scale dynamically so extreme scale spikes ($> 300\%$ of mean) are classified as `CRITICAL` or `HIGH`.
2. **Interquartile Range (IQR)**:
   - Outliers flagged when $x_i < Q_1 - 1.5 \times IQR$ or $x_i > Q_3 + 1.5 \times IQR$.
   - Extreme IQR outliers flagged when $x_i > Q_3 + 3.0 \times IQR$.
3. **Traceability**:
   - Every anomaly links to `activity_record_id`, `ledger_entry_id`, `reporting_period`, and organizational unit. Official records are never deleted or modified.

### 10.4 Decarbonization Recommendation Engine
- **Deterministic Rule Catalogue**: Transparent reduction formulas mapped to empirical emission hotspots:
  - Scope 2 Electricity: Rooftop Solar & Renewable PPA ($35\%$ baseline reduction).
  - Scope 1 Stationary Diesel: Waste Heat Economizer & Boiler Tuning ($25\%$ baseline reduction).
  - Scope 1 Commercial Fleet: Route Optimization & Commercial EV Transition ($30\%$ baseline reduction).
  - Scope 3 Category 6 Business Travel: Virtual Meeting Mandates & Rail Shift ($25\%$ baseline reduction).
  - Scope 3 Category 4 Freight: Milk-run Routing & Intermodal Rail ($20\%$ baseline reduction).
  - Scope 3 Category 1 Purchased Goods: Top Tier 1 Supplier Decarbonization ($15\%$ baseline reduction).
- **Separation of Deterministic Rules and AI**:
  - Deterministic recommendations always function without external LLM dependencies.
  - If no external AI API key is configured, the system cleanly outputs deterministic guidance without hallucinated responses.
  - Estimated savings are explicitly labeled as estimates and separated from measured accounting inventory.

### 10.5 Phase 4.1 Carbon Intelligence Integrity Validation

Phase 4.1 rigorously hardens and validates the mathematical and statistical integrity of all carbon intelligence engines without mutating Phase 3 accounting calculations:

1. **Scope 2 Double-Counting Prevention & Explicit Accounting Basis**:
   - Scope 2 dual reporting in the GHG Protocol generates two independent accounting lines for electricity: `SCOPE_2_LOCATION` and `SCOPE_2_MARKET`.
   - All Phase 4 analytical engines (`HotspotEngine`, `TrendEngine`, `ForecastingEngine`, `RecommendationEngine`, and `ExecutiveSummary`) enforce an explicit accounting basis (`scope2_method="LOCATION_BASED"` vs `"MARKET_BASED"`).
   - SQL queries strictly filter by excluding the opposite method (`exclude_scope = GHGScope.SCOPE_2_MARKET if method == "LOCATION_BASED" else GHGScope.SCOPE_2_LOCATION`), guaranteeing that location-based and market-based numbers are NEVER summed together in aggregates, trends, or Pareto rankings.

2. **Forecast Reliability & Model-Specific Prediction Intervals**:
   - **Zero Actual Handling in Error Metrics**: Zero actual emission values cause standard MAPE ($\frac{|y - \hat{y}|}{y} \times 100\%$) to explode or divide by zero. The forecasting service dynamically evaluates WAPE (Weighted Absolute Percentage Error, $\frac{\sum |y - \hat{y}|}{\sum y} \times 100\%$) when actual series contain zero values, and yields exact 0.0% when all actuals and predictions are zero.
   - **Physically Valid Predictions**: Negative emissions are physically impossible for normal operational footprints. All forecasts and lower bounds of prediction intervals are strictly clamped to $\ge 0.0\text{ tCO}_2\text{e}$.
   - **Model-Specific Prediction Intervals**:
     - *OLS Linear Regression*: Uses exact Student's t distribution critical values ($t_{1 - \alpha/2, n-2}$ via `scipy.stats.t.ppf`) and hyperbolic expansion leverage:
       $$SE_h = s_e \sqrt{1 + \frac{1}{n} + \frac{(x_h - \bar{x})^2}{\sum_{i=1}^n (x_i - \bar{x})^2}}$$
     - *Holt's Linear Trend*: Variance expands over forecast horizon $h$ proportional to cumulative smoothing parameters:
       $$\sigma_h = s_e \sqrt{1 + \sum_{j=1}^{h-1} (\alpha + j \alpha \beta)^2}$$
     - *Moving Average*: Accumulated variance scales with forecast step and rolling window:
       $$\sigma_h = s_e \sqrt{1 + \frac{h}{w}}$$
   - **Data Sufficiency Taxonomy**: Distinguishes `INSUFFICIENT_DATA` ($N < 3$), `LIMITED_DATA` ($3 \le N < 6$), and `SUFFICIENT_DATA` ($N \ge 6$), explicitly disclaiming reliability when sample size is limited rather than claiming false certainty.

3. **Query-Time Forecast Cache Freshness Validation**:
   - Cached forecasts in `emissions_forecasts` are dynamically validated against the current state of the emissions ledger at query time.
   - The validation checks: total verified ledger entry count, maximum ledger modification timestamp (`max(updated_at, created_at)`), total distinct reporting periods, and the selected Scope 2 accounting basis.
   - If any underlying ledger entry is added, modified, verified, or recalculated, or if the accounting basis changes, the cached forecast is automatically invalidated and transparently retrained.

4. **Anomaly Engine Edge Case Resilience**:
   - *Zero Baseline*: Detects anomalous emissions spikes when historical activity for a category is established at $0.00\text{ tCO}_2\text{e}$.
   - *Zero MAD Series*: When $>50\%$ of historical points are identical, Median Absolute Deviation collapses to zero ($MAD = 0$). In accordance with Boris Iglewicz and David Hoaglin (1993), the engine falls back to Mean Absolute Deviation from the median ($MeanAD \times 1.2533$) and explicitly documents "Zero MAD series evaluated via MeanAD" in the audit trail.
   - *Small-Sample Bounded Scaling*: For $N \le 10$, modified Z-score thresholds scale by $Z_{thresh} = \min(2.5, 0.75 \sqrt{N - 1})$ reflecting mathematical sample bounds.
   - *Absolute Ledger Immutability*: Anomalies remain strictly observational records; they never alter, mutate, or delete official ledger records.

5. **Recommendation Scenario Estimates & Safeguards**:
   - All 6 deterministic decarbonization rules are explicitly labeled as `SCENARIO_ESTIMATE` across API responses and UI cards, preventing confusion with measured or guaranteed savings.
   - Potential reductions are strictly clamped so they never exceed the applicable baseline emissions ($\le 100\%$ of baseline).
   - No financial savings or arbitrary emission factors are invented; formulas and supporting ledger references are fully preserved.

6. **Historical Physical Intensity Period-Specific Matching**:
   - Denominators (revenue, headcount, floor area, production units) must match the specific reporting period of the emissions.
   - Current organizational metadata is never misapplied to historical periods without explicit temporal evidence.
   - Intensity metrics are strictly omitted (`intensity_metrics: []`) when the period-appropriate denominator is unavailable.

---

## 11. Phase 5 — Decarbonization Strategy & What-If Simulation Architecture

### 11.1 Target Management Engine
- **Target Boundaries**: Supports organization-wide, subsidiary, facility, scope-specific (`SCOPE_1`, `SCOPE_2_LOCATION`, `SCOPE_2_MARKET`, `SCOPE_3`), and category-specific targets.
- **Reduction Pathways**: Configurable linear annual trajectories and custom milestone schedules.
- **Progress Tracking**: Compares actual Phase 3 ledger emissions strictly against targets with Scope 2 accounting basis separation.

### 11.2 What-If Simulation Engine
- **Deterministic Interventions**: Solar PV, renewable PPA, fleet electrification, boiler efficiency, heat pump retrofit, business travel reduction, supplier decarbonization, and waste reduction.
- **Compounding Overlap Protection**: Multiple interventions targeting the same category combine multiplicatively to eliminate double counting.
- **Conservative Financial Projections**: CapEx, OpEx savings, carbon price avoidance, and payback periods computed only when real inputs are supplied.

---

## 12. Phase 6 — Enterprise Sustainability & Compliance Architecture

### 12.1 Multi-Framework Compliance Registry
- **Supported Standards**: GHG Protocol Corporate Standard, ISO 14064-1:2018 (direct, indirect, other indirect categories), and Indian SEBI BRSR / BRSR Core Principle 6.
- **Authoritative Prepopulation**: Automatically populates disclosures from verified Phase 3 accounting ledger entries with Scope 2 dual-reporting separation.

### 12.2 Audit Evidence & Immutable Snapshot Freeze
- **Document Management**: Evidence files registered with SHA-256 checksums, size, and document types.
- **Segregation of Duties**: Enforces multi-role segregation (contributors submit, reviewers verify, organization administrators approve).
- **Snapshot Immutability**: Freezes full reporting state in JSON snapshots. Reopening creates a new version while preserving the previous snapshot as an immutable audit record.





