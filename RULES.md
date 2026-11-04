# Carbon Intelligence Platform — Engineering, Security & Accounting Rules

## 1. Zero-Demo & Integrity Mandate
- **No Mock Auth**: Never implement demo login buttons, fake-success credentials, or bypass logic. Unauthenticated requests must strictly receive HTTP 401 Unauthorized with `WWW-Authenticate: Bearer`.
- **No Automatic Administrator Promotion**: Never automatically assign `ORG_ADMIN` or administrative privileges upon registration or login. Administrator privileges require explicit organization-level authorization or initial tenant ownership.
- **No Fallback Data Injections**: Do not auto-seed benchmark data or inject hardcoded Acme Corp records when an organization has no emissions data. Empty organizations must display real, professional zero-state empty views with clear calls to action (e.g., "Upload operational data or log your first meter reading").
- **No Fake Controller Success**: Riverpod state notifiers must never catch network failures and substitute synthetic calculation results. Errors must be captured in state and presented gracefully to the user.

---

## 2. Carbon Accounting Standards

### 2.1 GHG Protocol Corporate Standard
- **Scope 1 (Direct)**: Measured fuel volume or mass × stoichiometric emission factor. Units must normalize to metric tonnes CO₂e (tCO₂e).
- **Scope 2 (Indirect Energy)**:
  - *Location-Based Method*: Activity (MWh) × Regional Grid Average Factor (CEA for India, eGRID for US, National Grid for UK).
  - *Market-Based Method*: Activity (MWh) × Supplier Contract Factor or Energy Attribute Certificate (REC/EAC). If no instrument exists, fall back to Residual Mix (or Grid Average if Residual Mix is unavailable).
- **Scope 3 (Value Chain)**:
  - Document calculation method for each of the 15 categories (Supplier-Specific, Hybrid, Average-Data, or Spend-Based).
  - Supplier-specific data always supersedes spend-based industry averages.
- **Global Warming Potentials (GWPs)**: Standardize on IPCC Sixth Assessment Report (AR6) 100-year GWPs unless explicitly required otherwise by a specific regional regulatory body.

### 2.2 ISO 14064-1:2018 Quantification
- Quantify emissions across the 6 mandatory ISO categories:
  1. Direct GHG emissions and removals.
  2. Indirect GHG emissions from imported energy.
  3. Indirect GHG emissions from transportation.
  4. Indirect GHG emissions from products used by organization.
  5. Indirect GHG emissions associated with the use of products from organization.
  6. Indirect GHG emissions from other sources.

### 2.3 Indian BRSR & SEBI Regulations
- Comply with SEBI circular SEBI/HO/CFD/CFD-SEC-2/P/CIR/2023/122 for BRSR Core:
  - Mandatory disclosure of GreenHouse Gas (GHG) footprint: Scope 1 and Scope 2 emissions in metric tonnes CO₂ equivalent.
  - Energy intensity per rupee of turnover and physical volume metric.
  - Independent third-party assurance readiness with complete data trail.

---

## 3. Backend & Database Engineering Rules
- **FastAPI Layer Separation**:
  - `api/v1/*`: Request parsing, schema validation, HTTP status codes, and dependency injection only. Zero business logic.
  - `services/*`: Core accounting logic, transaction orchestration, hierarchy management, and integration workers.
  - `models/*`: SQLAlchemy models reflecting the single source of truth in PostgreSQL.
  - `schemas/*`: Pydantic v2 schemas for all inputs and outputs.
- **Database Migrations via Alembic**:
  - Every schema change must have a corresponding Alembic migration script.
  - Never execute `Base.metadata.create_all()` in production code.
  - Downgrade scripts must cleanly reverse all applied changes.
- **Hierarchical Organization Modeling (`organization_units`)**:
  - Maintain a unified self-referential tree supporting both Simple (`Company -> Department -> Employees`) and Advanced (`Company -> Subsidiary -> Location -> Department -> Team`) hierarchies.
  - Enforce unit type rules and prevent circular parent-child ancestry.
- **Multi-Tenant Isolation Invariant**:
  - Every table storing corporate activity or emissions MUST have an `organization_id` foreign key.
  - Every ORM query must explicitly filter by the authenticated user's active tenant context.
  - Role-based permissions must be checked using reusable dependencies (`require_roles` / `require_org_member`).
  - Frontend-provided organization IDs must never be trusted without backend authorization checks.
- **PostgreSQL Row-Level Security (RLS)**:
  - Maintain RLS policies in `supabase/rls_policies.sql` enforcing tenant boundaries at the database layer.
  - Never expose Supabase service-role keys to frontend client code or repositories.

---

## 4. Frontend (Flutter) Development Rules
- **Design System Fidelity**:
  - Always use `CIColors`, `CITypography`, and `CISpacing`.
  - Zero arbitrary hardcoded colors (no inline `Color(0xFF...)` outside design token definitions).
- **Responsive Layout**:
  - All screens must be verified across Desktop (1440x900), Tablet (1024x768), and Mobile (390x844).
  - Zero RenderFlex layout overflow errors.
- **Secure Token Handling**:
  - Auth tokens must be persisted exclusively in `secure_storage.dart`.
  - Never expose API keys or access tokens in client-side logs or UI error dialogs.
- **GoRouter Navigation Guards**:
  - All enterprise routes (`/enterprise/*`) and personal routes (`/personal/*`) must be guarded; unauthenticated users redirect to `/login`.

---

## 5. Security & Cryptography Guardrails
- **Supabase Auth as Single Identity Provider**:
  - Validate Supabase-issued JWTs (`aud="authenticated"`, `role="authenticated"`, `sub`, `email`).
  - Support multi-secret fallback verification without committing static secrets.
- **JWT Secret**: Must be loaded dynamically from the environment (`SUPABASE_JWT_SECRET` / `JWT_SECRET`). Never commit default or fallback secret strings.
- **CORS Whitelist**: Strictly specify permitted origins. Never allow wildcard `*` alongside `allow_credentials=True`.
- **Privilege Boundaries & RBAC**:
  - Strict enforcement of `ORG_ADMIN`, `SUSTAINABILITY_MANAGER`, `FACILITY_MANAGER`, `AUDITOR`, and `VIEWER`.
  - Client cannot alter its own `account_type` or assign itself administrative privileges.
  - Ensure at least one active `ORG_ADMIN` remains in an organization before role downgrade or member deletion.
- **Audit Logging**: All write, update, and delete actions on the emissions ledger must append an immutable entry to `audit_logs` with the executing user ID, timestamp, IP, and state delta.

---

## 6. Phase 2 — Data Ingestion & Emission Factor Integrity Rules
- **Atomic Import Commits**:
  - Ingestion batches must persist atomically inside a single database transaction. Partial commits of dirty row sets are strictly prohibited.
  - Batches in `COMMITTED` status cannot be recommitted or mutated.
- **Duplicate Detection Mandate**:
  - Ingestion validation must perform both intra-file and cross-database duplicate checks on `(organization_id, category, activity_date, quantity, unit, supplier)` before records are committed.
  - Duplicates must produce non-blocking warnings while preserving user autonomy to confirm or reject.
- **Authoritative Provenance & Factor Registry Integrity**:
  - Factor values must never be invented or fabricated. Only official government/institutional publications (India CEA, UK DEFRA, US EPA eGRID) or verified custom factors with published citations are allowed.
  - Every factor record must specify `source_organization`, `publication_year`, and `geography`.
- **Immutable Factor Versioning**:
  - Never mutate active emission factors in-place when calculating historical footprints. Factor adjustments require publishing a new version (e.g. `1.1`, `2.0`) with `effective_from` and `effective_to` dates.
  - Deprecating older versions sets `is_current_version=False` while retaining the audit baseline.
- **Strict Tenant Isolation on Ingestion & Factors**:
  - Custom emission factors and activity records must strictly enforce `organization_id` foreign keys and role-based write gates (`ORG_ADMIN`, `SUSTAINABILITY_MANAGER`, `FACILITY_MANAGER`).
  - Read-only auditors and viewers cannot upload, modify, or commit ingestion batches.

---

## 7. Phase 3 — GHG Protocol Carbon Accounting Engine Invariants
- **Deterministic Decimal Arithmetic**:
  - All calculation math must execute using Python `Decimal` arithmetic with `ROUND_HALF_UP` to prevent floating-point drift.
  - Floating-point arithmetic is strictly prohibited in official inventory accounting.
- **Factor Resolution Rejection Rule**:
  - Emission factor resolution must strictly match category, activity type, geography, and unit compatibility.
  - If no compatible factor exists, the engine MUST raise `FactorResolutionError`. Silently falling back to an unrelated factor (e.g. using generic electricity for fuel combustion) is an audit violation and strictly prohibited.
- **Scope 2 Dual-Reporting Separation Invariant**:
  - Location-Based and Market-Based accounting must generate independent canonical ledger records (`SCOPE_2_LOCATION` and `SCOPE_2_MARKET`).
  - By GHG Protocol Corporate Standard, location-based and market-based totals must NEVER be added together in headline inventory totals.
- **Auditable Lineage & Historical Immutability**:
  - Historical calculation entries in `emissions_ledger` are immutable. They must never be deleted or silently overwritten.
  - Recalculations mark previous records `is_superseded=True`, update `is_official_inventory=False`, link `superseded_by_id`, and record a mandatory `recalculation_reason`.
- **Zero Double-Counting Invariant**:
  - Organizational consolidation must aggregate across distinct activity records. Child unit emissions roll up into company totals without double counting.
  - Equity Share consolidation scales emissions strictly by the unit's documented `equity_percentage`.
- **Official Inventory Verification Filter**:
  - Only `VERIFIED` activity records enter official inventory runs by default. Draft and pending activities remain visible for review but excluded from official reporting.

---

## 8. Phase 4 — Carbon Intelligence & Predictive Analytics Invariants
- **Authority & Ledger Immutability Invariant**:
  - The Phase 3 deterministic emissions ledger (`emissions_ledger`) remains the sole authoritative source of official carbon footprint records.
  - ML algorithms, predictive models, anomaly detectors, and AI recommendations are strictly read-only consumers of verified ledger entries. They must NEVER write to, modify, supersede, or delete rows in `emissions_ledger`.
- **Zero Fabrication & Missing Denominator Mandate**:
  - Never fabricate future predictions or confidence intervals when data is insufficient.
  - Never invent physical denominators (revenue, headcount, facility floor area, production units). If denominators are absent in organizational unit metadata, emissions intensity must be omitted or marked unavailable.
- **Forecasting Data Sufficiency Gate**:
  - If fewer than 3 historical reporting periods exist, predictive models must refuse training and return `INSUFFICIENT_DATA` with explicit explainability notes.
  - Models must be selected through empirical holdout backtesting (MAE and MAPE), never arbitrary preference or unverified claims.
  - Confidence and prediction intervals must be mathematically derived from residual standard errors and forecast horizon expansion.
- **Anomaly Detection Non-Mutation Rule**:
  - Anomalies identified via Z-Score or IQR indicate deviations for review; they must NEVER automatically alter, delete, or reclassify the underlying activity record or ledger entry.
- **Recommendation Transparency & AI Separation**:
  - Recommendations must provide a deterministic calculation basis and explicit assumptions (e.g. baseline emissions × reduction factor).
  - Deterministic recommendations must function completely independently of external AI services.
  - If no external AI provider is configured, the system must not emit simulated or hallucinated AI text. AI must never invent financial savings or verified reduction claims.

---

## 9. Phase 4.1 — Carbon Intelligence Integrity Invariants
- **Scope 2 Explicit Accounting Basis & Non-Summation**:
  - Location-Based (`SCOPE_2_LOCATION`) and Market-Based (`SCOPE_2_MARKET`) entries must NEVER be summed together across any hotspot, trend, forecast, recommendation, or summary calculation.
  - An explicit accounting basis (`scope2_method="LOCATION_BASED"` vs `"MARKET_BASED"`) is mandatory for every intelligence query where Scope 2 contributes to an aggregate.
- **Forecasting Numerical & Statistical Rigor**:
  - Error metrics (MAPE) must dynamically handle zero actuals via WAPE (Weighted Absolute Percentage Error), preventing infinite percentages or zero-division exceptions.
  - Emissions forecasts and prediction interval lower bounds must never be negative ($\ge 0.0\text{ tCO}_2\text{e}$).
  - Prediction intervals must be statistically defensible and model-specific: hyperbolic Student's t distribution intervals for OLS regression, horizon smoothing parameter expansion for Holt's linear trend, and rolling window scaling for Moving Average.
  - Data sufficiency levels (`INSUFFICIENT_DATA`, `LIMITED_DATA`, `SUFFICIENT_DATA`) must be distinguished explicitly; model reliability must never be claimed based solely on period count.
- **Dynamic Cache Invalidation**:
  - Forecast caches must automatically invalidate whenever the underlying verified ledger entry count, maximum ledger update timestamp, distinct reporting periods, or requested Scope 2 accounting basis change.
  - Stale cached predictions must never be served as current after ledger recalculations.
- **Statistical Anomaly Edge Cases**:
  - The anomaly engine must explicitly handle zero baselines (detecting spikes from 0.00 baseline), zero MAD series (using Mean Absolute Deviation from the median per Iglewicz & Hoaglin 1993 with audit explanation), small samples ($Z \le \sqrt{N-1}$), and extreme deviations.
  - Anomalies remain strictly observational flags and must NEVER mutate, update, or supersede official ledger entries.
- **Recommendation Scenario Estimates & Boundary Safeguards**:
  - Decarbonization reduction estimates must be explicitly classified and labeled as `SCENARIO_ESTIMATE`, never presented as measured, verified, or guaranteed savings.
  - Estimated reductions must be validated against applicable baselines and strictly clamped to never exceed 100% of baseline emissions.
  - No emission factors or financial savings may be invented.
- **Historical Physical Intensity Period-Specific Matching**:
  - Physical denominators (headcount, revenue, floor area, production units) must match the exact reporting period of the emissions.
  - Current organizational metadata must never be projected onto historical periods without period-specific evidence.
  - If a period-specific denominator is missing, intensity metrics must be omitted rather than invented.

---

## 10. Phase 5 — Decarbonization Targets & What-If Simulations Invariants
- **Target Tracking & Scope 2 Separation**:
  - Target tracking queries must maintain strict Scope 2 accounting basis separation.
  - Actual progress must be derived deterministically from Phase 3 ledger entries without modifying ledger data.
- **Intervention Eligibility & Overlapping Safeguards**:
  - Interventions require real baseline activity or emissions; reductions cannot exceed 100% of applicable baseline.
  - When multiple interventions affect the same category and unit, reductions compound multiplicatively to prevent double-counting.
- **Financial Projections**:
  - Capital costs, operational savings, and ROI calculations must use explicit user inputs; financial metrics must be omitted when inputs are unavailable.

---

## 11. Phase 6 — Enterprise Sustainability & Compliance Invariants
- **Framework Mapping & Disclosure Separation**:
  - Mapping between internal GHG Scope 1/2/3 accounting categories and ISO 14064-1 or Indian SEBI BRSR categories must remain explicit and verifiable.
  - Prepopulation must read exclusively from authoritative Phase 3 ledger entries and environmental data records without altering historical rows.
- **Audit Evidence & Segregation of Duties**:
  - Uploaded compliance evidence files must record immutable SHA-256 checksums and file size metadata.
  - Users cannot review or approve evidence documents that they personally submitted.
- **Reporting Snapshot Immutability**:
  - Approved reporting snapshots freeze all disclosures and evidence metadata in JSON format and become strictly immutable.
  - Reopening an approved report provisions a new snapshot version (version + 1) with formal audit justification while preserving the prior snapshot intact.




