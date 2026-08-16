# System Specifications
## Multi-Scale Carbon Intelligence Platform
### Phase 1 — Requirements Gathering & Analysis

---

**Document ID:** CIP-P1-SYS-004  
**Version:** 1.0  
**Date:** 2026-08-16  
**Status:** 🟢 Approved & Frozen  

---

## 1. Introduction

This document provides detailed module-level system specifications for the key functional modules of the Multi-Scale Carbon Intelligence Platform. These specifications bridge the gap between high-level requirements and Phase 2 architecture design, defining precise behaviors, data models, algorithms, and interface contracts for each module.

---

## 2. Carbon Scope Classification Engine — Specification

### 2.1 Overview

The Carbon Scope Classification Engine is the foundational calculation module responsible for converting raw activity data into standardized CO₂-equivalent emissions, categorized by GHG Protocol scope.

### 2.2 Scope Definitions

| Scope | GHG Protocol Definition | Examples in This System |
|-------|------------------------|------------------------|
| **Scope 1** | Direct GHG emissions from sources owned or controlled by the organization | Company vehicle fleets, on-site fuel combustion, refrigerant leakage |
| **Scope 2** | Indirect GHG emissions from purchased electricity, steam, heat, or cooling | Electricity consumed by offices, data centers, lab equipment |
| **Scope 3** | All other indirect emissions in the value chain (upstream & downstream) | Employee commuting, business travel, purchased goods, waste disposal, software server emissions |

### 2.3 Calculation Engine Specification

```
CO₂e Emission = Activity_Data × Emission_Factor × GWP_Factor

Where:
  Activity_Data   = Quantity of activity (km driven, kWh consumed, kg waste)
  Emission_Factor = kgCO₂e per unit of activity (sourced from IPCC/EPA/DEFRA)
  GWP_Factor      = Global Warming Potential (100-year horizon, AR6 values)
                    CO₂ = 1, CH₄ = 27.9, N₂O = 273
```

### 2.4 Emission Factor Database Structure

| Field | Type | Description |
|-------|------|-------------|
| factor_id | UUID | Unique identifier |
| activity_category | String | e.g., "transportation.passenger_vehicle.petrol" |
| scope | Enum (1, 2, 3) | GHG Protocol scope |
| emission_factor | Decimal | kgCO₂e per unit |
| unit | String | e.g., "km", "kWh", "kg" |
| source | String | IPCC AR6, EPA 2024, DEFRA 2024 |
| region | String | "Global", "IN", "US", "EU" |
| valid_from | Date | When this factor became effective |
| valid_to | Date | When this factor was superseded (null if current) |

### 2.5 Supported Activity Categories (Initial Release — Minimum 50)

**Transportation (Scope 1 & 3):**
- Passenger car (petrol, diesel, electric, hybrid) — per km
- Motorcycle — per km
- Domestic flight — per km per passenger
- International flight — per km per passenger
- Public bus — per km
- Metro/Rail — per km
- Freight truck — per tonne-km

**Energy (Scope 1 & 2):**
- Grid electricity — per kWh (regionalized)
- Natural gas combustion — per cubic meter
- Diesel generator — per liter
- LPG — per kg

**Waste (Scope 3):**
- General waste to landfill — per kg
- Organic waste to landfill — per kg
- Recycled materials (offset factor) — per kg
- Wastewater treatment — per cubic meter

**Food & Diet (Scope 3):**
- Beef consumption — per kg
- Poultry — per kg
- Dairy — per kg
- Plant-based diet average — per meal

**IT Infrastructure (Scope 2 & 3):**
- Data center electricity by region — per kWh
- Cloud compute (per vCPU-hour by provider and region)
- Network data transfer — per GB

### 2.6 Confidence Scoring

Each emission record shall receive a confidence score (0.0–1.0) based on:

| Factor | Weight | Description |
|--------|--------|-------------|
| Data completeness | 40% | All required fields provided |
| Emission factor specificity | 30% | Regional vs. global factor |
| Data recency | 20% | Activity data within 24h = high; older = lower |
| Source reliability | 10% | Primary measurement vs. estimate |

---

## 3. Hotspot Detection Module — Specification

### 3.1 Overview

The Hotspot Detection Module continuously analyzes emission data streams to identify high-emission sources, detect anomalies, and issue real-time alerts.

### 3.2 Hotspot Identification Algorithm

**Step 1 — Ranking:**  
For each entity (user/department/location), compute the emission contribution percentage of each activity category over the selected time window (7/30/90 days). Rank categories by contribution descending.

**Step 2 — Top-N Identification:**  
Flag the top 5 categories contributing the highest percentage of total emissions as "hotspots."

**Step 3 — Trend Analysis:**  
For each hotspot, compute the 30-day trend slope (linear regression over daily totals). Classify as:
- 🔴 **Worsening** — slope > +5% per week
- 🟡 **Stable** — slope between -5% and +5% per week
- 🟢 **Improving** — slope < -5% per week

### 3.3 Anomaly Detection Specification

**Method:** Modified Z-Score (Iglewicz-Hoaglin method) for outlier detection in time-series emission data.

```
Modified Z-Score = 0.6745 × (xi - median(X)) / MAD(X)
Anomaly threshold: |Modified Z-Score| > 3.5
```

**Trigger Conditions:**
- Single-day emission > 3.5 standard deviations from 30-day rolling mean
- Weekly total > 2x the 12-week rolling average

### 3.4 Alert System Specification

| Alert Level | Condition | Delivery Channel | Response Time |
|-------------|-----------|-----------------|---------------|
| 🔴 Critical | Emission spike > 5x normal, threshold exceeded by > 200% | In-app + Email + SMS | Immediate |
| 🟠 Warning | Emission spike 2-5x normal, threshold exceeded by 50–200% | In-app + Email | Within 5 minutes |
| 🟡 Info | Consistent upward trend detected, approaching threshold | In-app | Daily digest |

### 3.5 Alert Configuration

Each user/admin can configure:
- Emission threshold limits per scope or category
- Alert channels (in-app, email, SMS)
- Alert quiet hours (no alerts during configured periods)
- Minimum time between repeated alerts (cooldown period)

---

## 4. Financial Cost Correlation Module — Specification

### 4.1 Overview

This module converts emission quantities into monetary equivalents using live carbon market pricing, enabling financial decision-making around carbon reduction.

### 4.2 Carbon Pricing Data Sources

| Source | Market Type | Update Frequency | Currency |
|--------|-------------|-----------------|---------|
| EU ETS (European Emission Trading System) | Compliance | Real-time (during trading hours) | EUR/tCO₂e |
| California Cap-and-Trade (CARB) | Compliance | Daily | USD/tCO₂e |
| UK ETS | Compliance | Real-time | GBP/tCO₂e |
| Voluntary Carbon Market Average | Voluntary | Daily | USD/tCO₂e |

### 4.3 Cost Calculation Formula

```
Carbon_Cost = Emission_tCO2e × Carbon_Price_per_tCO2e × FX_Rate

Where:
  Emission_tCO2e          = Total emissions in metric tonnes CO₂e
  Carbon_Price_per_tCO2e  = Current market price from selected pricing source
  FX_Rate                 = Exchange rate to user's configured currency
```

### 4.4 Shadow Pricing

Enterprise users may configure an internal shadow carbon price for financial planning purposes. Shadow prices are stored separately and do not affect GHG inventory calculations.

### 4.5 ROI Analysis Module

For each proposed initiative in the recommendation engine:
```
ROI_Period_Years = Capital_Cost / (Annual_Emission_Reduction_tCO2e × Carbon_Price)
NPV = Σ (Annual_Savings / (1 + Discount_Rate)^Year) - Capital_Cost
```

---

## 5. AI-Driven Recommendations Engine — Specification

### 5.1 Overview

The AI Recommendations Engine analyzes user/enterprise emission profiles and generates ranked, actionable recommendations using machine learning models and rule-based expert systems.

### 5.2 System Architecture

```
┌─────────────────────────────────────────────────────────┐
│               AI RECOMMENDATIONS ENGINE                 │
│                                                         │
│  ┌─────────────────┐    ┌──────────────────────────┐   │
│  │ Emission Profile │    │   ML Forecasting Model   │   │
│  │ Analyzer        │    │   (LSTM / Prophet)        │   │
│  └────────┬────────┘    └────────────┬─────────────┘   │
│           │                          │                  │
│           ▼                          ▼                  │
│  ┌─────────────────────────────────────────────────┐   │
│  │           Recommendation Generator              │   │
│  │  Rule Engine + Collaborative Filtering          │   │
│  └────────────────────┬────────────────────────────┘   │
│                        │                                │
│                        ▼                                │
│  ┌─────────────────────────────────────────────────┐   │
│  │           Recommendation Ranker                  │   │
│  │  Ranked by: Impact, Feasibility, Cost            │   │
│  └─────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
```

### 5.3 Forecasting Model Specification

| Parameter | Specification |
|-----------|--------------|
| Model Type | LSTM (Long Short-Term Memory) + Facebook Prophet ensemble |
| Training Data | Minimum 90 days of historical emission data required |
| Forecast Horizons | 3 months, 6 months, 12 months |
| Confidence Intervals | 80% and 95% confidence bands |
| Retraining Schedule | Monthly (automated, triggered by scheduler) |
| Input Features | Historical emissions, weather data (optional), activity categories, seasonality |

### 5.4 Recommendation Categories

| Category | Examples |
|----------|---------|
| **Transportation** | Switch to EV, use public transit, car-pool program, reduce flight frequency |
| **Energy** | Switch to renewable tariff, install LED lighting, optimize HVAC scheduling |
| **Procurement** | Switch to low-carbon suppliers, reduce single-use materials |
| **IT Infrastructure** | Migrate workloads to lower-carbon cloud regions, consolidate servers |
| **Behavioral** | Remote work days, dietary changes, reduced waste |

### 5.5 Recommendation Scoring

Each recommendation is scored across three dimensions:

```
Composite_Score = (0.5 × Impact_Score) + (0.3 × Feasibility_Score) + (0.2 × Cost_Score)

Where:
  Impact_Score      = Projected CO₂e reduction / User's total emissions (0–1)
  Feasibility_Score = Ease of implementation, rated 1–5 by rule engine
  Cost_Score        = Financial attractiveness (ROI period inverted, normalized)
```

---

## 6. What-If Scenario Simulator — Specification

### 6.1 Overview

The What-If Simulator provides an interactive interface for users to model hypothetical emission scenarios before committing to real-world changes.

### 6.2 Scenario Model Specification

A scenario is defined as a set of parameter overrides applied to the user's current emission profile:

```json
{
  "scenario_id": "uuid",
  "name": "Switch to EV + Renewable Energy",
  "base_period": "last_12_months",
  "modifications": [
    {
      "activity_category": "transportation.passenger_vehicle.petrol",
      "override_type": "replace",
      "replacement_category": "transportation.passenger_vehicle.electric",
      "effective_from": "2027-01-01"
    },
    {
      "activity_category": "energy.grid_electricity",
      "override_type": "multiply_factor",
      "factor": 0.05,
      "note": "Switching to 95% renewable tariff (residual grid mix)"
    }
  ]
}
```

### 6.3 Simulator Output

For each scenario, the system shall compute and display:

| Output Metric | Description |
|--------------|-------------|
| Baseline Emissions | Current annual emissions (tCO₂e/year) |
| Projected Emissions | Estimated annual emissions under the scenario |
| Reduction Quantity | Absolute reduction (tCO₂e/year) |
| Reduction Percentage | % reduction from baseline |
| Financial Saving | Annual cost saving at current carbon price |
| Break-even Period | Years to recover investment (if capital cost is input) |
| Assumptions | All methodology assumptions made transparent |

### 6.4 Built-In Scenario Templates

| Template ID | Name | Description |
|-------------|------|-------------|
| SCEN-001 | EV Switch | Replace all petrol/diesel vehicle trips with equivalent EV trips |
| SCEN-002 | Renewable Energy | Switch to 100% renewable electricity tariff |
| SCEN-003 | Work From Home | Reduce commuting by X days per week |
| SCEN-004 | Plant-Based Diet | Shift diet from meat-heavy to plant-based |
| SCEN-005 | Zero Business Travel | Eliminate all flights, replace with video conferencing |
| SCEN-006 | Green Supplier | Switch top 3 suppliers to low-carbon alternatives |
| SCEN-007 | Server Consolidation | Reduce server count by X% through virtualization |

---

## 7. Software Infrastructure Carbon Module — Specification

### 7.1 Data Collection Architecture

```
┌──────────────────────────────────────────────────┐
│           INFRASTRUCTURE AGENTS                  │
│  ┌─────────────┐  ┌─────────────┐  ┌──────────┐ │
│  │  Node Agent │  │  K8s Agent  │  │Cloud SDK │ │
│  │ (per server)│  │ (per cluster│  │ (AWS/GCP)│ │
│  └──────┬──────┘  └──────┬──────┘  └─────┬────┘ │
└─────────┼────────────────┼───────────────┼───────┘
          │                │               │
          ▼                ▼               ▼
┌──────────────────────────────────────────────────┐
│           METRICS INGESTION API                  │
│  (OTLP / Prometheus Remote Write compatible)     │
└────────────────────────┬─────────────────────────┘
                         │
                         ▼
┌──────────────────────────────────────────────────┐
│           CARBON CALCULATION ENGINE              │
│  Watts = CPU_util × TDP + Memory_Watts + ...     │
│  kWh = Watts × Hours / 1000                      │
│  CO₂e = kWh × Region_Carbon_Intensity            │
└──────────────────────────────────────────────────┘
```

### 7.2 Server-Level Carbon Calculation

```
Power_Watts = (CPU_Util/100 × CPU_TDP) + (RAM_GB_Used × 0.375) + (Storage_IO_W) + (Network_IO_W)
Energy_kWh  = Power_Watts × Hours / 1000
CO2e_kg     = Energy_kWh × Grid_Intensity_gCO2_kWh / 1000
```

### 7.3 Cloud Region Carbon Intensity Reference Data

| Provider | Region | Avg Carbon Intensity (gCO₂/kWh) | Source |
|----------|--------|---------------------------------|--------|
| AWS | us-east-1 | 415 | US EPA eGRID |
| AWS | eu-west-1 | 316 | IEA 2024 |
| AWS | ap-south-1 | 708 | CEA India |
| GCP | us-central1 | 494 | US EPA eGRID |
| GCP | europe-west1 | 144 | Belgium grid |
| Azure | eastus | 381 | US EPA eGRID |

---

## 8. Revision History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2026-08-16 | Project Team | Initial system specifications — all key modules specified |

---

*This document is part of the Phase 1 Requirements Package. System specifications are frozen as of v1.0.*
