# 🌿 Carbon Intelligence Platform

<div align="center">

![Carbon Intelligence Platform](https://img.shields.io/badge/Carbon%20Intelligence-Platform-2ea44f?style=for-the-badge&logo=leaf&logoColor=white)
![Build Status](https://img.shields.io/badge/Build-Passing-brightgreen?style=for-the-badge&logo=githubactions&logoColor=white)
![FastAPI](https://img.shields.io/badge/Backend-FastAPI%20%7C%20Python%203.11+-009688?style=for-the-badge&logo=fastapi&logoColor=white)
![Flutter](https://img.shields.io/badge/Frontend-Flutter%203.x%20Web%20%26%20Mobile-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![GHG Protocol](https://img.shields.io/badge/Standard-GHG%20Protocol%20Compliant-blue?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)

**An enterprise-grade, AI-driven carbon intelligence platform for measuring, analyzing, and reducing greenhouse gas emissions across individuals, multi-facility enterprises, and software infrastructure.**

[🌍 Overview](#-overview) • [📸 Visual Feature Showcase](#-visual-feature-showcase) • [✨ Core Features](#-core-features) • [🏗️ Architecture](#️-architecture) • [🚀 Getting Started](#-getting-started) • [📡 API Reference](#-api-reference) • [🧪 Testing](#-testing)

</div>

---

## 🌍 Overview

The **Carbon Intelligence Platform** bridges individual climate responsibility and corporate decarbonization. Built on the **GHG Protocol Corporate Standard**, the platform transforms raw activity telemetry into verifiable carbon accounting, financial liability forecasting, hotspot mitigation, and actionable net-zero roadmaps.

### Platform Scales & Target Stakeholders

| Scale | Target Users | Focus & Capabilities |
| :--- | :--- | :--- |
| 🧑 **Individual** | Everyday Citizens & Employees | Daily habit tracking, personal carbon footprint, scoring, and tailored reduction initiatives |
| 🏢 **Enterprise** | Sustainability Directors & CFOs | Multi-tenant tenant hierarchy, Scope 1/2/3 accounting, ledger audit trails, and financial liability correlation |
| 💻 **Software Infrastructure** | Cloud Architects & DevOps Teams | Per-workload cloud carbon attribution, energy consumption tracking, and lab infrastructure monitoring |

---

## 📸 Visual Feature Showcase

### 🧑 Part 1: Personal Carbon Intelligence Platform

#### 1. Personal Sustainability Overview & Dynamic 0–100 Scoring
An interactive personal carbon intelligence overview displaying live footprint tracking across Scope 1 (Direct - Transport), Scope 2 (Indirect - Electricity), and Scope 3 (Value Chain - Public Transit). Includes an automated 0–100 Personal Sustainability Score with 4-pillar evaluation (US-09-P) and personalized AI-driven reduction recommendations (EV transition, transit substitution, carpooling, and active mobility).

<div align="center">
  <img src="docs/screenshots/personal_overview.png" alt="Personal Sustainability Overview & Scoring" width="90%" style="border-radius: 8px; box-shadow: 0 4px 12px rgba(0,0,0,0.15);" />
  <p><em>Figure 1: Personal carbon intelligence overview, dynamic sustainability index (0–100), and AI-driven reduction recommendations.</em></p>
</div>

---

#### 2. Scope-Level Emissions Tracking & Historical Attribution
Granular emissions accounting categorizing emissions across Scopes 1, 2, and 3 with year-over-year percentage shifts (-4.5% YoY), highest category isolation (Car Commute / Travel at 3.91 kg CO₂e), 100% data completeness audit, and a paginated activity records log with CSV and PDF export capabilities.

<div align="center">
  <img src="docs/screenshots/personal_emissions.png" alt="Personal Emissions Tracking & Scope Breakdown" width="90%" style="border-radius: 8px; box-shadow: 0 4px 12px rgba(0,0,0,0.15);" />
  <p><em>Figure 2: Granular emissions ledger across Scopes 1, 2 & 3 with activity filters and reporting.</em></p>
</div>

---

#### 3. Activity & Emission Sources Management with Utility Ingestion
Comprehensive emission sources management across Electricity, Transportation, Fleet, Public Transit, Natural Gas, and Waste. Features drag-and-drop CSV utility data import with interactive column mapping previews, as well as pre-configured direct enterprise API integrations (SAP ERP Utility Link, Salesforce Net Zero).

<div align="center">
  <img src="docs/screenshots/personal_activity_sources.png" alt="Activity & Emission Sources Management" width="90%" style="border-radius: 8px; box-shadow: 0 4px 12px rgba(0,0,0,0.15);" />
  <p><em>Figure 3: Activity source management, consumption logging, and CSV / ERP utility import pipeline.</em></p>
</div>

---

#### 4. Real-Time What-If Scenario Simulation & ROI Sandbox (US-06-P)
Interactive lifestyle adjustment simulator allowing users to model environmental and financial returns in real time without altering historical activity records (AC-06-05). Configurable sliders for daily car driving distance, vehicle fuel efficiency, fuel type, public transit adoption, and active mobility dynamically project annual avoided emissions (2.39 tonnes CO₂e/yr) and estimated financial savings ($1,109/yr across fuel, power, and shadow carbon value).

<div align="center">
  <img src="docs/screenshots/personal_what_if_scenarios.png" alt="What-If Scenario Simulation & ROI Sandbox" width="90%" style="border-radius: 8px; box-shadow: 0 4px 12px rgba(0,0,0,0.15);" />
  <p><em>Figure 4: Real-time What-If scenario sandbox with configurable lifestyle levers and sub-second financial ROI recalculation.</em></p>
</div>

---

#### 5. Financial Carbon Costs & Operational Exposure (US-01 / US-02)
Correlating historical monthly corporate and personal carbon emissions with regional carbon taxation, ETS prices, and energy surcharges. Features real-time carbon liability calculation ($636,939 total liability, $78.20/t effective EU/global carbon price), high-precision correlation modeling (r = 0.989 direct exposure), What-If cost mitigation projections ($127,388 annual savings), and focus-period expense breakdowns.

<div align="center">
  <img src="docs/screenshots/financial_carbon_costs.png" alt="Financial Carbon Costs & Operational Exposure" width="90%" style="border-radius: 8px; box-shadow: 0 4px 12px rgba(0,0,0,0.15);" />
  <p><em>Figure 5: Financial liability correlation curve, effective carbon price tracking, and operational cost exposure.</em></p>
</div>

---

#### 6. Reduction Attribution Tracking & Behavioral AI Insights (US-10-P)
Verifiable before-and-after emissions attribution isolating real lifestyle adjustments using paired pre/post period normalization. Tracks verified active initiatives (-8.4 kg CO₂e saved/day, 27.5% average footprint drop) including plant-forward dietary shifts, public transit commuting, and renewable home energy retrofits.

<div align="center">
  <img src="docs/screenshots/personal_reduction_attribution.png" alt="Reduction Attribution Tracking & AI Insights" width="90%" style="border-radius: 8px; box-shadow: 0 4px 12px rgba(0,0,0,0.15);" />
  <p><em>Figure 6: Verified reduction attribution tracking, initiative timelines, and normalized trend analysis.</em></p>
</div>

---

### 🏢 Part 2: Enterprise Carbon Suite & Infrastructure

#### 7. Enterprise Operational Activity Ingestion & Canonical Provenance (Phase 2)
Multi-tenant operational activity pipeline supporting high-throughput CSV/Excel uploads and manual operational entries. Automatically normalizes heterogeneous physical units (e.g. m³ of natural gas to canonical liters, metric weights, flight kilometers) and provides immutable audit provenance, reviewer sign-off workflows, and verified ledger transition.

<div align="center">
  <img src="docs/screenshots/enterprise_activity_ingestion.png" alt="Enterprise Operational Activity Ingestion" width="90%" style="border-radius: 8px; box-shadow: 0 4px 12px rgba(0,0,0,0.15);" />
  <p><em>Figure 7: Enterprise data ingestion pipeline with automated unit normalization, verified records, and audit status.</em></p>
</div>

---

#### 8. Decarbonization Strategy & Science-Aligned Targets (Phase 5)
Enterprise target management suite aligned with GHG Protocol corporate standards and SBTi pathways. Features active target monitoring (e.g. 2030 Climate Net-50 Goal, -50% reduction pledge), real-time Target Achievement Tracking (2026), verified historical performance breakdown by Scope 1, Scope 2 Location, and Scope 3, and deterministic intervention modeling.

<div align="center">
  <img src="docs/screenshots/enterprise_decarbonization_strategy.png" alt="Decarbonization Strategy & Targets" width="90%" style="border-radius: 8px; box-shadow: 0 4px 12px rgba(0,0,0,0.15);" />
  <p><em>Figure 8: Corporate decarbonization roadmap, Target Achievement Tracker, and multi-scope progress breakdown.</em></p>
</div>

---

#### 9. Software Infrastructure Carbon Footprint (US-04)
Dedicated cloud and on-premise compute footprint accounting engine. Computes server emissions using dynamic SPECpower utilization curves, memory power draw, and cloud provider PUE averages (AWS: 1.15, GCP: 1.10, Azure: 1.18). Delivers compute vs. memory/storage breakdowns (69% compute, 31% memory/storage), daily energy consumption metrics (0.4 kWh/d), and monthly annualized carbon trajectory forecasts.

<div align="center">
  <img src="docs/screenshots/enterprise_software_footprint.png" alt="Software Infrastructure Carbon Footprint" width="90%" style="border-radius: 8px; box-shadow: 0 4px 12px rgba(0,0,0,0.15);" />
  <p><em>Figure 9: Cloud and compute infrastructure carbon measurement (US-04) with SPECpower curves and monthly trajectory.</em></p>
</div>

---

## ✨ Core Features

### 🔬 GHG Scope 1, 2 & 3 Classification Engine
- **Automated Activity Scope Categorization**: Normalizes inputs across energy consumption, fuel combustion, refrigerant loss, business travel, commuting, logistics, and material procurement.
- **Scope 2 Dual-Reporting**: Calculates emissions using both Location-Based (regional grid emission intensity) and Market-Based (supplier contractual instruments & RECs) methodologies.
- **Authoritative Factor Registry**: Pre-seeded with official emission factors (EPA, DEFRA, IEA, IPCC AR6) featuring immutable factor versioning and GWP conversion.

### 🔥 Emission Hotspot Detection & Anomaly Alerts
- **AI-Driven Hotspot Identification**: Flags the top-contributing operational facilities, cost centers, or activity categories.
- **Real-Time Anomaly Detection**: Highlights spikes exceeding baseline standard deviations.
- **Trend Forecasting**: ML time-series forecasting to predict impending carbon budget breaches.

### 💰 Financial Liability & Carbon Pricing Correlation
- **Carbon-to-Currency Translation**: Converts gross metric tons of CO₂ equivalent into monetary liability using live carbon market pricing (EU ETS, California CCA, Voluntary Carbon Credits).
- **Cost Attribution**: Allocates financial climate risk across business units, subsidiaries, and facilities.
- **CapEx ROI Modeling**: Quantifies payback periods for energy efficiency and renewable procurement investments.

### 🔮 What-If Scenario Modeling & Decarbonization Strategies
- **Scenario Comparison**: Side-by-side analysis of business-as-usual (BAU) versus aggressive decarbonization policies.
- **Green Switch Simulations**: Quantifies the exact abatement impact of fleet electrification, on-site solar, and HVAC optimization.
- **Progress Tracking**: Tracks progress toward Net Zero 2030 / 2050 targets.

### 💻 Software Infrastructure Footprint Engine
- **Compute Carbon Tracking**: Converts server CPU, memory, and storage utilization into energy kilowatt-hours and localized tCO₂e.
- **Per-Project Attribution**: Attributes software operational carbon footprint down to individual workloads, lab environments, and software repositories.

---

## 🏗️ Architecture

```
┌────────────────────────────────────────────────────────────────────────┐
│                        PRESENTATION LAYER                              │
│  ┌──────────────────────────────┐    ┌──────────────────────────────┐  │
│  │   Flutter Web Application    │    │   Flutter Mobile App         │  │
│  │   (Riverpod, GoRouter, Dio)  │    │   (iOS & Android Universal)  │  │
│  └──────────────┬───────────────┘    └──────────────┬───────────────┘  │
└─────────────────┼───────────────────────────────────┼──────────────────┘
                  │                                   │
                  ▼                                   ▼
┌────────────────────────────────────────────────────────────────────────┐
│                        API GATEWAY / ROUTING                           │
│  • FastAPI REST Engine with Dynamic Cross-Origin (CORS) Isolation      │
│  • Dual-path routing (/organizations/activities & /{org_id}/activities) │
│  • JWT / Bearer Token Session Validation & Auto-Provisioning RBAC      │
└─────────────────────────────────┬──────────────────────────────────────┘
                                  │
                                  ▼
┌────────────────────────────────────────────────────────────────────────┐
│                         CORE BUSINESS ENGINES                          │
│  ┌────────────────────────┐  ┌──────────────────────────────────────┐  │
│  │ Carbon Accounting      │  │ Financial Correlation                │  │
│  │ (GHG Protocol Ledger)  │  │ (Carbon Credit Pricing & Liabilities)│  │
│  └────────────────────────┘  └──────────────────────────────────────┘  │
│  ┌────────────────────────┐  ┌──────────────────────────────────────┐  │
│  │ Ingestion & Validation │  │ Decarbonization & What-If            │  │
│  │ (Tabular CSV/XLSX)     │  │ (Policy Simulation & Roadmaps)       │  │
│  └────────────────────────┘  └──────────────────────────────────────┘  │
│  ┌────────────────────────┐  ┌──────────────────────────────────────┐  │
│  │ Software Footprint     │  │ AI Forecasting & Recommendation      │  │
│  │ (Compute & Lab Telemetry)││ (Hotspot Detection & Anomaly Alerts) │  │
│  └────────────────────────┘  └──────────────────────────────────────┘  │
└─────────────────────────────────┬──────────────────────────────────────┘
                                  │
                                  ▼
┌────────────────────────────────────────────────────────────────────────┐
│                         DATA PERSISTENCE                               │
│  • Relational Store: SQLite (Development) / PostgreSQL 15+ (Production)│
│  • Schema Migrations: Alembic Version Control                          │
│  • Canonical Audit Trail & Historical Provenance Records               │
└────────────────────────────────────────────────────────────────────────┘
```

---

## 📁 Repository Structure

```
carbon-intelligence-platform/
├── backend/                              # FastAPI Backend Application
│   ├── app/
│   │   ├── api/v1/                       # Version 1 API Endpoints
│   │   │   ├── activities.py             # Operational activity recording & listing
│   │   │   ├── ingestion.py              # File parsing, validation & batch commit
│   │   │   ├── accounting.py             # GHG Protocol accounting engine
│   │   │   ├── intelligence.py           # Emissions analytics & scope drill-downs
│   │   │   ├── strategy.py               # Decarbonization scenarios & roadmaps
│   │   │   ├── software_footprint.py     # Compute & server carbon tracking
│   │   │   ├── financial.py              # Financial liability & credit pricing
│   │   │   ├── hotspots.py               # Hotspot detection & ML forecasting
│   │   │   ├── personal.py               # Personal footprint tracking & habits
│   │   │   ├── auth.py                   # User authentication & token refresh
│   │   │   └── router.py                 # Central APIRouter registry
│   │   ├── core/                         # Database connection, CORS, and settings
│   │   ├── models/                       # SQLAlchemy Database Entity Models
│   │   ├── schemas/                      # Pydantic Request & Response Models
│   │   └── services/                     # Business logic & computation engines
│   ├── tests/                            # Comprehensive Pytest Test Suites
│   ├── main.py                           # Application startup & background scheduler
│   └── requirements.txt                  # Python dependencies
│
├── frontend/                             # Flutter Web & Mobile Client
│   ├── lib/
│   │   ├── app/                          # App routes & global configuration
│   │   ├── core/                         # API Client, storage, theme & utilities
│   │   ├── features/
│   │   │   ├── auth/                     # Login, registration & authentication
│   │   │   ├── personal/                 # Personal dashboard, habits & scoring
│   │   │   ├── enterprise/               # Enterprise suite tabs, views & dialogs
│   │   │   └── ai_recommendations/       # AI reduction recommendations
│   │   └── shared/                       # Reusable UI component library
│   ├── web/                              # Web entrypoint & manifest
│   ├── pubspec.yaml                      # Flutter dependencies
│   └── serve_no_cache.py                 # Local server with zero-cache HTTP headers
│
└── docs/                                 # Platform Specifications & Assets
    ├── screenshots/                      # High-resolution feature showcase screenshots
    │   ├── personal_overview.png         # Personal sustainability overview & score
    │   ├── personal_emissions.png        # Scope 1, 2 & 3 emissions breakdown
    │   ├── personal_activity_sources.png # Activity logging & utility data ingestion
    │   ├── personal_what_if_scenarios.png# What-If scenario simulation sandbox
    │   ├── financial_carbon_costs.png    # Financial carbon liability & correlation
    │   ├── personal_reduction_attribution.png # Attribution tracking & AI insights
    │   ├── enterprise_activity_ingestion.png # Operational activity ingestion & audit
    │   ├── enterprise_decarbonization_strategy.png # Decarbonization strategy & targets
    │   └── enterprise_software_footprint.png # Software compute footprint (US-04)
    └── phase-1-requirements/             # Functional & system specifications
```

---

## 🚀 Getting Started

### Prerequisites

- **Python**: $\ge 3.10$
- **Node.js**: $\ge 18.x$ *(Optional for web utilities)*
- **Flutter SDK**: $\ge 3.10$ *(Only required if compiling frontend from source)*
- **Database**: SQLite (built-in default) or PostgreSQL $\ge 15$

---

### Step 1: Start the Backend API (FastAPI)

```bash
# Navigate to backend directory
cd backend

# Install dependencies
pip install -r requirements.txt

# Run database table initialization and start the API server
python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

- **Health Endpoint**: `http://localhost:8000/health`
- **Interactive Swagger Docs**: `http://localhost:8000/api/v1/docs`
- **ReDoc Documentation**: `http://localhost:8000/api/v1/redoc`

*Note: Database tables, initial emission factors, and baseline regional benchmarks initialize automatically on first startup.*

---

### Step 2: Start the Web Dashboard (Frontend)

#### Option A: Instant Launch (Zero Flutter installation required)
Using the pre-compiled web build located at `frontend/build/web`:

```bash
# Navigate to frontend directory
cd frontend

# Serve with zero-cache HTTP headers
python serve_no_cache.py 3000 build/web
```

#### Option B: Compile from Flutter Source
```bash
# Navigate to frontend directory
cd frontend

# Fetch dependencies
flutter pub get

# Build production web bundle
flutter build web

# Or run directly in Chrome
flutter run -d chrome --web-port 3000
```

---

### Step 3: Access the Live Platform

Once both services are running, open your web browser:

| View | Direct URL | Description |
| :--- | :--- | :--- |
| **Enterprise Suite** | [`http://localhost:3000/#/enterprise/dashboard`](http://localhost:3000/#/enterprise/dashboard) | Corporate accounting, ingestion, and decarbonization |
| **Personal Dashboard** | [`http://localhost:3000/#/personal/dashboard`](http://localhost:3000/#/personal/dashboard) | Personal footprint tracker, scoring, and habit logging |
| **Authentication** | [`http://localhost:3000/#/login`](http://localhost:3000/#/login) | Tenant and individual account sign-in |
| **Interactive API** | [`http://localhost:8000/api/v1/docs`](http://localhost:8000/api/v1/docs) | OpenAPI Swagger specification and interactive explorer |

---

## 📡 API Reference

The platform provides a fully documented REST API. Below is a summary of primary endpoints:

### Authentication & Tenant Management
| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `POST` | `/api/v1/auth/login` | Authenticate with email and password |
| `POST` | `/api/v1/auth/register/enterprise` | Register enterprise user and create corporate tenant |
| `POST` | `/api/v1/auth/register/personal` | Register individual consumer user |
| `GET` | `/api/v1/auth/me` | Fetch current session and tenant memberships |

### Activity Ingestion & Ledger Recording
| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `POST` | `/api/v1/organizations/activities` | Record manual operational activity entry |
| `GET` | `/api/v1/organizations/activities` | List tenant normalized activity records |
| `POST` | `/api/v1/organizations/ingestion/upload` | Upload CSV / XLSX activity batch for ingestion |
| `POST` | `/api/v1/organizations/ingestion/{batch_id}/validate` | Validate columns and preview normalized data |
| `POST` | `/api/v1/organizations/ingestion/{batch_id}/commit` | Commit batch to canonical ActivityRecord entities |

### Carbon Accounting & Financial Correlation
| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/api/v1/organizations/{org_id}/accounting/summary` | Aggregate Scope 1, 2, 3 carbon footprint summary |
| `GET` | `/api/v1/organizations/{org_id}/accounting/scope2` | Location vs. Market-based Scope 2 comparisons |
| `GET` | `/api/v1/organizations/{org_id}/accounting/ledger` | Detailed double-entry emissions ledger |
| `GET` | `/api/v1/enterprise/financial/correlation` | Financial liability translation from emissions |
| `GET` | `/api/v1/enterprise/financial/carbon-prices` | Live benchmark carbon credit market pricing |

### Strategy & Software Footprint
| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `POST` | `/api/v1/organizations/{org_id}/strategy/scenarios` | Create interactive what-if decarbonization policy |
| `GET` | `/api/v1/organizations/{org_id}/strategy/roadmap` | Net-zero reduction roadmap and milestone tracking |
| `GET` | `/api/v1/organizations/{org_id}/software-footprint` | Compute carbon measurements per software resource |

---

## 🧪 Testing

The platform maintains an automated test suite verifying compliance, accounting calculations, authentication, and API endpoints.

```bash
# Run all backend test suites
cd backend
pytest -v

# Run specific functional phase tests
pytest tests/test_phase2_data_ingestion_and_factors.py -v
pytest tests/test_phase3_ghg_accounting_engine.py -v
pytest tests/test_financial_correlation.py -v
```

---

## 🔒 Security & Data Integrity

- **Tenant Isolation**: Multi-tenant authorization ensures activity records and financial liabilities are strictly scoped to the authenticated organization.
- **Audit Trails**: Ingested entries maintain immutable source provenance, raw row references, and verification timestamps.
- **CORS Configuration**: Configured to support modern local development ports, browser origins, and mobile clients with explicit credential handling.
- **Safe Authentication**: Access tokens are signed using standard algorithms with automatic rotation via refresh tokens.

---

## 👥 Authors & Acknowledgments

- **Carbon Intelligence Platform Core Team**
- Compliant with standards established by the **GHG Protocol (WRI & WBCSD)** and the **Intergovernmental Panel on Climate Change (IPCC)**.

---

<div align="center">

**🌱 Empowering data-driven climate action — from everyday habits to enterprise net-zero.**

</div>
