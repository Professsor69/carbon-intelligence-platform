# Carbon Intelligence Platform — Enterprise Product Requirement Document (PRD)

## 1. Executive Summary & Product Direction
Carbon Intelligence is an enterprise-grade carbon accounting, decarbonization intelligence, and regulatory compliance platform. The platform enables organizations—from mid-market enterprises to complex multinational conglomerates—to measure, report, forecast, and reduce greenhouse gas (GHG) emissions across Scopes 1, 2, and 3.

**Core Strategic Direction:**
- **Enterprise-First Focus**: Dedicated enterprise product focus covering operational control, equity share, and financial boundaries.
- **Personal Functionality Preserved**: Existing personal carbon tracking capabilities (User Story 1 / personal transport & electricity) are preserved as a non-breaking foundation without prioritizing its redesign.
- **Configurable Organizational Hierarchy**:
  - *Simple Structure*: Company → Department → Employees.
  - *Advanced Structure*: Company → Subsidiary → Facility/Location → Department → Operational Team.
- **Multi-Modal Data Ingestion**: Manual ledger entry, bulk CSV upload, structured Excel (.xlsx) import, and external API/meter integrations.
- **Global Accounting with India-Specific Leadership**:
  - Global emission databases (IPCC AR6, UK DEFRA, US EPA GHG Emission Factors Hub, IEA).
  - Indian emission factors: Central Electricity Authority (CEA) CO₂ Baseline Database for the Indian Power Sector, MoEFCC, and CPCB guidelines.
  - Regulatory reporting for Indian BRSR (Business Responsibility and Sustainability Reporting - Core & Comprehensive for top 1,000 listed entities under SEBI) alongside global standards.
- **Hybrid Intelligence Architecture**:
  - *Deterministic Calculations*: Math-first, auditable formula execution (`emissions = activity_data × emission_factor × GWP`) strictly aligned with the GHG Protocol Corporate Standard.
  - *Machine Learning Predictions*: Time-series forecasting for emissions trajectories, seasonal demand variances, and automated telemetry anomaly detection.
  - *AI-Generated Insights*: Contextual decarbonization recommendations, Marginal Abatement Cost Curve (MACC) prioritization, and automated regulatory narrative generation.
- **Zero-Demo Architecture**: Complete elimination of demo fallbacks, fabricated organizations ("Acme Corporation"), hardcoded metrics, and authentication bypasses.

---

## 2. Regulatory & Accounting Frameworks

| Framework | Scope & Application | Compliance Mandate |
| :--- | :--- | :--- |
| **GHG Protocol Corporate Standard** | Foundation for all corporate inventory calculations | Scope 1 (Direct), Scope 2 (Location-based & Market-based), Scope 3 (15 Upstream & Downstream Categories) |
| **ISO 14064-1:2018** | Specification with guidance for quantification and reporting | Direct emissions, indirect from imported energy, indirect from transport, products used, and other sources |
| **SEBI BRSR / BRSR Core (India)** | Mandatory for top 1,000 listed entities in India | Principle 6 (Environment): Energy consumption, Scope 1 & 2 GHG footprint, water withdrawal, green supply chain disclosures |
| **SBTi (Science Based Targets)** | Net-zero and near-term 1.5°C trajectory tracking | Absolute contraction and Sectoral Decarbonization Approach (SDA) milestones |
| **EU CSRD / ESRS E1** | European sustainability reporting standard | Climate change adaptation, mitigation, energy mix, and internal carbon pricing |

---

## 3. Configurable Organization Hierarchy

### 3.1 Simple Hierarchy
Tailored for single-entity corporations, startups, and agile enterprises:
```
Organization (Company)
 └── Department (e.g., Engineering, Operations, Logistics, Facilities)
      └── Members / Employees (Role-assigned users)
```

### 3.2 Advanced Conglomerate Hierarchy
Tailored for multi-entity holdings, joint ventures, and international corporate groups:
```
Organization (Parent Holding / Group)
 └── Subsidiary (Legal Corporate Entity)
      └── Facility / Location (Physical Plant, Warehouse, HQ Campus, Colocation DC)
           └── Department (Operational Division)
                └── Team / Cost Center (Operational Workgroup)
                     └── Members / Employees (With scoped access permissions)
```
- **Consolidation Approaches**: Support for *Operational Control* (100% of emissions where entity has authority), *Financial Control*, and *Equity Share* (% proportional accounting).

---

## 4. Enterprise Feature Modules

### 4.1 Enterprise Overview & Executive Command Center
- **Aggregated Emissions KPIs**: Total footprint (tCO₂e), YoY delta, Scope 1/2/3 breakdown, emission intensity per revenue/employee.
- **Entity & Facility Switcher**: Real-time filtering across the entire organization hierarchy.
- **Live Carbon Liability**: Real-time financial liability calculated against regional carbon pricing mechanisms (EU ETS, UK ETS, India CCTS, California Cap-and-Trade).

### 4.2 Organization & Hierarchy Management
- **Entity CRUD & Hierarchy Builder**: Dynamic tree creation for subsidiaries, facilities, locations, and departments.
- **Role-Based Access Control (RBAC)**:
  - `GLOBAL_ADMIN`: Full multi-tenant configuration, billing, and system settings.
  - `ORG_ADMIN`: Organization-wide access, user invitation, boundary settings.
  - `SUSTAINABILITY_MANAGER`: Activity data verification, emission factor mapping, report generation.
  - `FACILITY_MANAGER`: Data entry and meter management for assigned physical sites only.
  - `AUDITOR`: Immutable, read-only audit log inspection and calculation verification.
  - `VIEWER`: Read-only dashboard visualization.

### 4.3 Carbon Accounting Engine (Scopes 1, 2, 3)
- **Scope 1 (Direct Emissions)**:
  - Stationary Combustion: Boilers, furnaces, gas turbines, diesel backup generators.
  - Mobile Combustion: Commercial vehicle fleets, corporate jets, ground handling equipment.
  - Fugitive Emissions: Refrigeration equipment leaks, HVAC chiller top-ups, fire suppression systems.
  - Process Emissions: Industrial chemical transformations, cement clinker calcination.
- **Scope 2 (Indirect Emissions from Purchased Energy)**:
  - Dual-Reporting Support: Both *Location-Based* (grid average factors) and *Market-Based* (contractual instruments: PPAs, EACs, RECs).
  - Purchased electricity, district steam, chilled water, and thermal cooling.
- **Scope 3 (Value Chain - 15 Categories)**:
  - Cat 1: Purchased Goods & Services (spend-based & hybrid supplier activity data).
  - Cat 2: Capital Goods.
  - Cat 3: Fuel- and Energy-Related Activities (not included in Scope 1 or 2).
  - Cat 4: Upstream Transportation & Distribution (tonne-km modal accounting).
  - Cat 5: Waste Generated in Operations.
  - Cat 6: Business Travel (air, rail, hotel stays).
  - Cat 7: Employee Commuting (teleworking, transit surveys).
  - Cat 8–15: Downstream processing, use of sold products, end-of-life, franchises, investments.

### 4.4 Data Ingestion & Management Pipeline
- **Manual Data Entry**: Validated transactional forms with unit conversion, emission factor preview, and receipt/invoice attachment.
- **Bulk CSV Ingestion**: High-throughput CSV parser with dynamic header mapping, validation error reporting, and row-level rejection.
- **Structured Excel Ingestion**: Multi-tab `.xlsx` file ingestion supporting enterprise ERP export templates.
- **Data Validation & Deduplication**: Hash checks, range sanity checks, unit reconciliation, and anomaly flags before committing to the immutable ledger.

### 4.5 Intelligence & Predictive Modeling
- **Deterministic Calculation Engine**: Strict mathematical ledger with complete factor provenance and calculation audit trail.
- **ML Trajectory Forecasting**: ARIMA / Prophet time-series forecasting predicting emissions 12–36 months forward based on operational cadence and seasonality.
- **Telemetry Anomaly Detection**: Unsupervised isolation forest detecting abnormal spikes in meter telemetry or facility power draw.
- **AI Decarbonization Assistant**: Contextual reduction playbooks ranked by Marginal Abatement Cost (USD / tCO₂e saved) and operational feasibility.

### 4.6 Financial Carbon Analysis & What-If Simulations
- **Carbon Price Indexing**: Daily market index integration (EU ETS, UK ETS, India Carbon Credit Trading Scheme - CCTS, US Voluntary Carbon Markets).
- **Shadow Carbon Pricing**: Configurable internal carbon pricing for enterprise capital expenditure (CAPEX) evaluations.
- **What-If Scenario Sandbox**: Interactive simulation modeling the emissions and financial payback of decarbonization initiatives (e.g., 100% solar PPA, fleet electrification, heat pump retrofit).

### 4.7 Regulatory Reports & Compliance
- **Indian BRSR Core & Comprehensive**: Automated generation of Principle 6 disclosures, energy intensity ratios, and Scope 1 & 2 tables formatted to SEBI taxonomy.
- **GHG Protocol Corporate Inventory Report**: Complete corporate accounting report ready for independent third-party assurance.
- **ISO 14064-1 Compliance Statement**: Verification statement structuring emissions across 6 categories.
- **Export Formats**: Multi-page PDF report generation with audit signatures and CSV/Excel raw ledger export.

---

## 5. Non-Functional Requirements & System Guarantees
- **Auditability**: Every calculated emission record must reference the specific calculation formula, emission factor ID, factor version, source database, and user timestamp.
- **Multi-Tenant Isolation**: Strict tenant isolation enforced at the database layer (organization foreign keys and Row Level Security / ORM tenant scoping). Zero cross-tenant data leakage.
- **Performance**:
  - Dashboard analytics render within < 1.5 seconds.
  - Hotspot analysis and ranking for 50+ departments execute in < 2.0 seconds.
  - Bulk ingestion of 10,000+ records processes in < 15 seconds.
- **Security**:
  - JWT tokens signed with cryptographically random secrets loaded from environment variables.
  - Zero hardcoded fallback credentials or demo accounts.
  - Strict CORS origin whitelisting (no `allow_origins=["*"]` with credentials).
  - Rate limiting on authentication and ingestion endpoints.
