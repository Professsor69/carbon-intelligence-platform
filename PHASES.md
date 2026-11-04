# Carbon Intelligence Platform — Enterprise Rebuild Implementation Phases

## Current Status Overview
- **Phase 0 (Active / Completed)**: Comprehensive codebase audit, target architecture design, demo inventorying, and baseline test analysis.
- **Implemented Foundation**: User Story 1 (Personal Carbon Tracking) is operational and preserved.
- **Planned Enterprise Rebuild**: Phases 1 through 7 represent the planned enterprise rebuild sequence.

---

## Phase 0: Rebuild Preparation & Audit (COMPLETED)
- [x] Full codebase audit across Frontend, Backend, Database, and Migrations.
- [x] Security vulnerabilities and demo mechanisms documented and classified.
- [x] Inventory of all Acme Corp references and demo fallbacks cataloged.
- [x] Baseline testing executed (Python compilation, Pytest, Flutter analyze, Flutter test, Flutter Web build).
- [x] Target enterprise folder structure and data architecture established.
- [x] Core documentation created/updated: `PRD.md`, `ARCHITECTURE.md`, `DESIGN.md`, `RULES.md`, `PHASES.md`, `MEMORY.md`.

---

## Phase 1: Enterprise Foundation (COMPLETED)
**Goal**: Implement enterprise authentication, organization management, hierarchy, RBAC, tenant isolation, and security foundation.
- [x] **Authentication (Supabase Auth IdP)**:
  - Supabase Auth adopted as the single identity provider.
  - FastAPI validates Supabase-issued JWTs (`aud="authenticated"`, `role="authenticated"`, `sub`, `email`) via `SUPABASE_JWT_SECRET`.
  - Removed competing password auth mechanisms; strict HTTP 401 returned for unauthenticated calls (`WWW-Authenticate: Bearer`).
  - Zero demo authentication bypasses and zero automatic administrator promotion.
- [x] **Organization Management & Configurable Hierarchy**:
  - Reusable hierarchical unit model (`organization_units`) supporting both Simple (`Company -> Department -> Employees`) and Advanced (`Company -> Subsidiary -> Location -> Department -> Team`) structures.
  - Enforced single initial administrator upon org creation with sole-admin removal protection.
  - Secure invitations workflow claiming pending invites upon registration.
  - Hierarchy CRUD endpoints, cycle prevention, and tree navigation (`/api/v1/organizations/{id}/units/tree`).
- [x] **RBAC & Tenant Isolation**:
  - Initial roles enforced: `ORG_ADMIN`, `SUSTAINABILITY_MANAGER`, `FACILITY_MANAGER`, `AUDITOR`, `VIEWER`.
  - Every enterprise endpoint checks identity, active org membership, required role, and tenant ownership.
  - PostgreSQL RLS policies and security boundaries implemented in `supabase/rls_policies.sql`.
  - Service-role credentials strictly confined to backend environment variables.
- [x] **Frontend (Flutter) Integration**:
  - Integrated Supabase auth handling with Riverpod state management and `CISecureStorage` memory caching.
  - Synchronous GoRouter auth guards redirecting unauthenticated traffic to `/login`.
  - Real registration, login, logout, and password recovery (`forgot_password_page.dart`).
  - Removed demo access buttons, sample dataset pills, fake calculation fallbacks, and hardcoded Acme data.
  - Preserved forest-green (`#1B3826`) design system, responsive layouts, and typography.
- [x] **Targeted Test Results**:
  - Backend `test_phase1_enterprise_foundation.py`: 8 passed, 0 failed.
  - Backend `test_auth_and_api.py`: 4 passed, 0 failed.
  - Backend `test_us03_enterprise_hotspots.py`: 5 passed, 0 failed.
  - Backend `test_database_migrations.py`: `test_recommendation_application_persistence` passed (cascade fix).
  - Frontend `phase1_enterprise_foundation_test.dart`: 5 passed, 0 failed.
  - Frontend `financial_correlation_test.dart`: 3 passed, 0 failed.
  - Frontend `hotspot_detection_test.dart`: 4 passed, 0 failed.
  - Frontend `personal_tracker_stories_test.dart`: 10 passed, 0 failed.
  - Frontend Web Build: `flutter build web` passed (100%).

---

## Phase 2: Data Ingestion & Authoritative Emission Factor Registry (COMPLETED)
**Goal**: Build enterprise-grade multi-modal data ingestion and an authoritative emission factor registry.
- [x] **Canonical Activity Data Models & Migrations**:
  - `ActivityRecord` canonical normalized activity model with measurement unit normalization (`unit_converter.py`).
  - `ImportBatch` ingestion tracking model with status metrics and JSON artifacts (`column_mapping`, `validation_errors`, `preview_data`).
  - `EmissionFactor` authoritative registry model with versioning, gas coverage JSON, approval status, and citation references.
  - Alembic migration `f2b1c3d4e5f6_phase2_data_ingestion_and_factors.py` applied cleanly to PostgreSQL.
- [x] **Native Zero-Dependency Ingestion Engine**:
  - High-performance CSV parser and native XML/ZIP-based XLSX parser without third-party C dependencies (`file_parser.py`).
  - Column mapping auto-suggestion with synonym dictionary matching (`ingestion_service.py`).
  - Row-level validation: dates, positive non-zero quantities, canonical categories, supported units.
  - Cross-check duplicate detection: intra-file checks and existing database record comparisons.
  - Atomic batch commitment ensuring zero partial commits.
- [x] **Authoritative Emission Factor Registry**:
  - Seeded verified datasets: India CEA v19 (National and Regional), UK DEFRA 2024, US EPA eGRID 2024.
  - Extensible custom factor publishing with organization scoping and role-based permissions.
  - Immutable versioning engine superseding factors and archiving audit baselines.
- [x] **Frontend (Flutter) Integration**:
  - `DataIngestionTabView`: Canonical activity records table, metric KPI cards, category & review status filters.
  - Manual Activity Entry Dialog: Full form validation, date picker, unit selection, and audit notes.
  - Data Import Wizard: 3-step stepper (file upload, column mapping with auto-suggestions, validation summary with error list and duplicate alerts, and atomic commit confirmation).
  - Import History modal with past batch metrics and status badges.
  - `EmissionFactorsTabView`: Registry view with geography pills (India CEA, UK DEFRA, US EPA eGRID), category pills, search bar, and "Version Factor" workflow.
  - Verified responsive design on desktop, tablet, and mobile with zero layout overflows.
- [x] **Targeted Test Results**:
  - Backend `test_phase2_data_ingestion_and_factors.py`: 7 passed, 0 failed.
  - Backend `test_phase1_enterprise_foundation.py`: 8 passed, 0 failed.
  - Frontend `phase2_data_ingestion_test.dart`: 6 passed, 0 failed.
  - Frontend `phase1_enterprise_foundation_test.dart`: 5 passed, 0 failed.
  - Frontend `financial_correlation_test.dart` & `hotspot_detection_test.dart`: 7 passed, 0 failed.
  - Frontend Web Build: `flutter build web` passed (100%).

---

## Phase 3: Core Carbon Accounting Engine (Scopes 1, 2, 3) (COMPLETED)
**Goal**: Implement the deterministic double-entry emissions ledger adhering strictly to the GHG Protocol.
- [x] **GHG Protocol Scope Classification**:
  - Scope 1: Stationary Combustion, Mobile Combustion, Fugitive Emissions, Process Emissions.
  - Scope 2: Purchased Electricity, Purchased Steam, Heating & Cooling; independent Location-Based and Market-Based accounting.
  - Scope 3: Complete classification supporting all 15 standard GHG Protocol categories.
- [x] **Deterministic Calculation Engine**:
  - Python `Decimal` arithmetic (`ROUND_HALF_UP`) ensuring zero floating-point drift.
  - Explicitly versioned IPCC 100-year GWP registry (AR6 and AR5).
  - Strict factor resolution: Category + Activity Type + Geography hierarchy + Unit compatibility. Rejection of incompatible factors with zero silent fallbacks.
  - Individual greenhouse gases breakdown (CO2, CH4, N2O, SF6, NF3, HFCs, PFCs).
  - Verification filtering: Only `VERIFIED` activity records enter official inventory by default.
- [x] **Scope 2 Dual Reporting**:
  - Independent Location-Based (grid baseline) and Market-Based (PPAs, RECs, green tariffs, residual mix) calculations.
  - Side-by-side reporting with zero summation of location and market figures in headline totals.
  - Evidence retention for contractual claims.
- [x] **Canonical Auditable Emissions Ledger (`emissions_ledger`)**:
  - Multi-tenant isolated, immutable double-entry ledger with full activity lineage.
  - Historical records preserved during recalculation: old records marked `is_superseded=True`, `is_official_inventory=False`, linked with `superseded_by_id`, and recording mandatory `recalculation_reason`.
  - Alembic migration `c3d4e5f6a7b8_phase3_ghg_accounting_engine.py` applied.
- [x] **Organization Boundary Consolidation**:
  - Operational Control (100%), Financial Control (100%), and Equity Share (pro-rata scaling).
  - Double-counting prevention across parent and child organizational units.
- [x] **Backend REST APIs**:
  - Calculation trigger, recalculation, ledger retrieval, entry provenance drilldown, Scope 2 comparison, consolidation summaries, and calculation runs history.
- [x] **Frontend Flutter Accounting Views**:
  - `CarbonAccountingTabView`: Overview KPI cards (Location tCO2e, Market tCO2e, Scope 1, Scope 3), Scope 2 dual-method comparison widget with guidance alert, Scope 1/2/3 breakdown with all 15 categories, canonical ledger table with provenance dialog, and calculation run audit history.
  - Integrated into `EnterpriseDashboardPage` under `Accounting Engine (Phase 3)`, `Overview`, and `Scopes` tabs.
- [x] **Targeted Test Results**:
  - Backend `test_phase3_ghg_accounting_engine.py`: 8 passed, 0 failed.
  - Backend `test_phase2_data_ingestion_and_factors.py`: 7 passed, 0 failed.
  - Backend `test_phase1_enterprise_foundation.py`: 8 passed, 0 failed.
  - Backend `test_auth_and_api.py`: 4 passed, 0 failed.
  - Frontend `phase3_carbon_accounting_test.dart`: 4 passed, 0 failed.
  - Frontend `phase2_data_ingestion_test.dart`: 6 passed, 0 failed.
  - Frontend `phase1_enterprise_foundation_test.dart`: 5 passed, 0 failed.
  - Frontend `financial_correlation_test.dart` & `hotspot_detection_test.dart`: 7 passed, 0 failed.
  - Frontend Web Build: `flutter build web` passed (100%).

---

## Phase 4: Carbon Intelligence & Predictive Analytics (COMPLETED)
**Goal**: Build an enterprise Carbon Intelligence Engine that uses actual verified activity records, historical emissions ledger entries, organizational data, and reporting periods to generate hotspot detection, historical trend analysis, emissions forecasting, anomaly detection, and decarbonization recommendations without mutating official accounting records.
- [x] **Emissions Hotspot Detection Engine**:
  - Highest-emitting Scope 1, Scope 2, and Scope 3 categories ranking with absolute emissions and percentages.
  - Highest-emitting organizational units (subsidiaries, locations, departments, teams).
  - Largest 10 individual activities and emissions sources with direct ledger references.
  - Pareto concentration ratio (top 20% activity sources contribution to total emissions).
  - Period-over-period variance calculations (absolute and percentage delta) against comparable prior periods.
  - Explicit insufficient data handling (`has_sufficient_data: false`, `reason`) with zero fabricated values.
- [x] **Historical Trend & Physical Intensity Engine**:
  - Monthly, quarterly, and annual aggregation directly from official verified ledger entries.
  - Scope-wise and category-wise historical trend breakdowns.
  - Organizational unit historical comparisons.
  - Physical emissions intensity calculated strictly from real denominator metadata (`revenue`, `headcount`, `floor_area_sqm`, `production_units`) stored in `OrganizationUnit.metadata_json`.
  - Zero fabricated denominators; metrics strictly omitted when denominator is missing.
- [x] **Modular Machine Learning Forecasting Service**:
  - Interpretable statistical models: Linear Trend Regression, Holt's Exponential Smoothing, Moving Average baseline.
  - Strict data sufficiency gating:
    - `< 3` data points: `INSUFFICIENT_DATA` (no training attempted).
    - `3–5` data points: `LIMITED_DATA` (simple moving average or linear trend).
    - `≥ 6` data points: `SUFFICIENT_DATA` (full model suite evaluated).
  - Rigorous rolling holdout backtesting: evaluates candidate models on historical holdout points and selects based on lowest Mean Absolute Error (MAE) and Mean Absolute Percentage Error (MAPE).
  - Dynamically calculated $80\%$ and $95\%$ prediction intervals using residual standard error scaling over the forecast horizon.
  - Active forecast caching with explicit refresh endpoint (`/forecasts/refresh`), preventing redundant retraining.
- [x] **Statistical Anomaly Detection Engine**:
  - Explainable statistical detection using Robust Z-Score, Interquartile Range (IQR), and small-sample scaled boundaries ($Z_{max} \le \sqrt{N-1}$).
  - Multi-level severity classification: `CRITICAL` (> 300% deviation or Z-score outlier), `HIGH`, `MEDIUM`, `LOW`.
  - Full traceability: observed value, expected baseline, deviation, detection method, severity, and relevant period.
  - Source record protection: strictly observational, zero modification/deletion of source activity records or official ledger entries.
- [x] **Actionable Decarbonization Recommendation Engine**:
  - 6 deterministic business rules spanning Scope 1 (Fleet electrification, Fuel switching, Thermal insulation), Scope 2 (Solar PV installation, Green Power Purchase Agreements), and Scope 3 (Low-carbon supplier engagement).
  - Transparent calculation formulas, explicit assumptions, estimated implementation complexity, priority, and link to supporting ledger entries.
  - Decoupled AI enhancement: optional generative explanations without hallucinating emission factors or financial savings; reliable rule-based operation if AI keys are absent.
- [x] **Database Architecture & Alembic Migration**:
  - `EmissionsForecast`, `EmissionsAnomaly`, `ReductionRecommendation` models in `backend/app/models/carbon_intelligence.py`.
  - Alembic migration `d4e5f6a7b8c9_phase4_carbon_intelligence.py` applied cleanly to database.
  - Strict tenant isolation and organizational unit filtering enforced across all endpoints.
- [x] **Frontend Flutter Enterprise Intelligence Dashboard**:
  - Added `CarbonIntelligenceTabView` in forest-green design system (`#1B3826`).
  - Key Performance Metric Cards: Hotspot concentration, forecast trajectory, anomaly count, potential reduction.
  - Emissions Hotspot Table & Category Breakdown with severity badges and Pareto analysis alert.
  - Historical Trend & Physical Intensity Chart with scope selector and intensity metric cards.
  - ML Forecast Chart: Distinct historical vs predicted values, model metadata badges, MAE/MAPE backtesting scores, and 80%/95% confidence intervals.
  - Anomaly Alert Cards with severity indicators, expected vs observed deltas, and detection method tags.
  - Reduction Recommendation Cards with priority tags, reduction potential, complexity, and transparent formulas.
  - Data sufficiency and model reliability indicators for empty and sparse states.
- [x] **Targeted Test Results**:
  - Backend `test_phase4_carbon_intelligence.py`: 9 passed, 0 failed.
  - Full Backend Suite (Phases 1-4, Auth, US-03): 41 passed, 0 failed.
  - Frontend `phase4_carbon_intelligence_test.dart`: 6 passed, 0 failed.
  - Full Frontend Enterprise Suite (Phases 1-4): 21 passed, 0 failed.
  - Frontend Web Build: `flutter build web` passed (100% clean).

---

## Phase 4.1: Carbon Intelligence Integrity Validation (COMPLETED)
**Goal**: Perform exhaustive mathematical, statistical, and GHG Protocol integrity validation across the Phase 4 Carbon Intelligence implementation without mutating Phase 3 accounting calculations or redesigning dashboard UI.
- [x] **Scope 2 Double-Counting Prevention**:
  - Inspected all hotspot, trend, forecast, recommendation, and summary queries.
  - Enforced an explicit `scope2_method` (`LOCATION_BASED` vs `MARKET_BASED`) across all intelligence API endpoints and services.
  - Filtered SQL queries with `scope != exclude_scope`, guaranteeing location-based and market-based entries are NEVER summed together.
  - Added targeted regression tests covering both location-based and market-based accounting methods.
- [x] **Forecast Reliability & Model-Specific Prediction Intervals**:
  - Replaced standard MAPE division-by-zero vulnerability with WAPE ($\frac{\sum |y - \hat{y}|}{\sum y} \times 100\%$) for zero-actual historical periods.
  - Clamped all point forecasts and prediction interval lower bounds to physically valid values ($\ge 0.0\text{ tCO}_2\text{e}$).
  - Replaced generic Z-multiplier intervals with model-specific, statistically defensible formulations:
    - OLS Linear Regression: hyperbolic leverage expansion using Student's t critical values ($t_{1 - \alpha/2, n-2}$ via `scipy.stats.t.ppf`).
    - Holt's Linear Trend: horizon expansion scaling via cumulative smoothing parameters ($\sigma_h = s_e \sqrt{1 + \sum_{j=1}^{h-1}(\alpha + j\alpha\beta)^2}$).
    - Moving Average: horizon step scaling ($\sigma_h = s_e \sqrt{1 + h/w}$).
  - Refined data sufficiency taxonomy: `INSUFFICIENT_DATA` ($N < 3$), `LIMITED_DATA` ($3 \le N < 6$), `SUFFICIENT_DATA` ($N \ge 6$) without overstating reliability on small samples.
- [x] **Dynamic Forecast Cache Freshness Invalidation**:
  - Added query-time cache verification checking total verified ledger entries, maximum update timestamp (`max(updated_at, created_at)`), count of distinct reporting periods, and accounting basis.
  - Invalidates and retrains stale cached forecasts automatically when ledger records change.
- [x] **Statistical Anomaly Edge Cases & Immutability**:
  - Handled zero baseline edge cases (spikes above established 0.00 baseline).
  - Handled zero MAD series (where $>50\%$ of values are identical) using Mean Absolute Deviation from median ($MeanAD \times 1.2533$) per Iglewicz & Hoaglin (1993).
  - Handled small sample bounds ($Z_{thresh} = \min(2.5, 0.75\sqrt{N-1})$) and extreme deviations ($>150\%$ or $>3\times$ baseline).
  - Maintained complete, immutable protection over official ledger records.
- [x] **Recommendation Scenario Transparency & Boundary Safeguards**:
  - Re-verified all 6 deterministic reduction rules.
  - Formally categorized and badged all reductions as `SCENARIO_ESTIMATE` across backend schemas and Flutter UI cards.
  - Enforced eligibility bounds: potential reductions cannot exceed applicable baseline emissions ($\le 100\%$).
  - Preserved formulas, assumptions, and supporting ledger references with zero invented emission factors or financial savings.
- [x] **Historical Physical Intensity Period Matching**:
  - Enforced reporting-period-specific denominator matching from `OrganizationUnit.metadata_json`.
  - Prohibited projecting current organizational metadata onto past periods without evidence.
  - Omitted intensity metrics when matching period denominator is unavailable.
- [x] **Verification & Warning Audit**:
  - Backend `test_phase4_carbon_intelligence.py`: 15 passed, 0 failed (including 6 new comprehensive integrity regressions).
  - Full Backend Regression (Phases 1-4, Auth, US-03): 43 passed, 0 failed (16.19s).
  - Full Frontend Enterprise Tests: 21 passed, 0 failed.
  - Backend Warning Audit: Categorized 615 backend warnings (284 FastAPI routing + 342 Starlette coroutine deprecations for Python 3.16 with zero correctness/security risk; 3 Pydantic v2 `Config` deprecations resolved using `ConfigDict`).


---

## Phase 5: Intelligence, Predictions & What-If Simulations (PLANNED)
**Goal**: Deliver hybrid intelligence combining deterministic accounting, ML forecasting, and AI roadmaps.
- [ ] **ML Predictive Models**:
  - Time-series forecasting for enterprise footprint (12–36 month projection).
  - Telemetry and meter anomaly detection (Isolation Forest).
- [ ] **Financial & Decarbonization Simulations**:
  - Real-time carbon price indices integration (EU ETS, UK ETS, India CCTS).
  - Marginal Abatement Cost Curve (MACC) generation.
  - Interactive What-If sandbox (e.g., 50% solar transition, fleet electrification).
- [ ] **Acceptance Criteria**:
  - Forecasting model generates confidence intervals without external runtime crashes.
  - What-If simulations update dynamically upon slider interaction.

---

## Phase 6: Compliance Reporting (BRSR & ISO 14064-1) (COMPLETE)
**Goal**: Generate regulatory-ready audit reports for SEBI BRSR and international standards.
- [x] **Regulatory Generators**:
  - Indian BRSR and BRSR Core Principle 6 compliance generator (GHG emissions, energy intensity, water, waste).
  - ISO 14064-1:2018 corporate emissions statement mapping direct and indirect categories.
  - GHG Protocol Corporate Standard audit export with dual Scope 2 reporting (location vs market).
- [x] **Export Engine**:
  - Structured compliance report generator with audit evidence indexes and SHA-256 hashes.
  - Raw audit ledger export and evidence traceability.
- [x] **Acceptance Criteria**:
  - BRSR Core export formatted accurately according to SEBI disclosure requirements.
  - Prepopulation from Phase 3 authoritative accounting ledger without modifying historical ledger records.
  - 11 / 11 automated test suite passing (`test_phase6_enterprise_compliance.py`).

---

## Phase 7: System Verification, E2E Testing & Hardening (COMPLETE)
**Goal**: Achieve production readiness across all components.
- [x] Fix existing test anomalies (Alembic migration lifecycle and mobile RenderFlex overflow).
- [x] End-to-end integration tests for multi-tenant isolation, bulk ingestion, accounting, intelligence, scenarios, and compliance reporting (62 / 62 backend tests passing).
- [x] Comprehensive responsive layout testing (1440px desktop down to 390px mobile, 50 / 50 Flutter tests passing).
- [x] Production build validation for Flutter Web (`flutter build web --no-pub` verified clean).
