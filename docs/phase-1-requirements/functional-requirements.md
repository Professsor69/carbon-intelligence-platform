# Functional Requirements Specification
## Multi-Scale Carbon Intelligence Platform
### Phase 1 — Requirements Gathering & Analysis

---

**Document ID:** CIP-P1-FR-002  
**Version:** 1.0  
**Date:** 2026-08-16  
**Status:** 🟢 Approved & Frozen  

---

## 1. Introduction

This document defines all functional requirements for the Multi-Scale Carbon Intelligence Platform. Requirements are organized by system module and follow the format: each requirement has a unique ID, priority (Must/Should/Could/Won't — MoSCoW), and a clear verifiable statement.

### Priority Legend

| Priority | Meaning |
|----------|---------|
| 🔴 **MUST** | Mandatory — system cannot operate without this |
| 🟠 **SHOULD** | High priority — should be included unless significant constraints |
| 🟡 **COULD** | Desirable — included if time and resources permit |
| ⚪ **WON'T** | Explicitly excluded from this release |

---

## 2. Authentication & Access Control Module

| Req ID | Priority | Requirement Statement |
|--------|----------|----------------------|
| FR-AUTH-001 | 🔴 MUST | The system shall provide secure user registration with email/password authentication |
| FR-AUTH-002 | 🔴 MUST | The system shall support OAuth 2.0 login via Google and Microsoft accounts |
| FR-AUTH-003 | 🔴 MUST | The system shall implement Role-Based Access Control (RBAC) with at minimum: Individual User, Enterprise Admin, IT Admin, Lab Operator, and Super Admin roles |
| FR-AUTH-004 | 🔴 MUST | The system shall enforce JWT-based session management with configurable token expiry |
| FR-AUTH-005 | 🔴 MUST | The system shall invalidate sessions upon logout across all active devices |
| FR-AUTH-006 | 🟠 SHOULD | The system shall support multi-factor authentication (MFA) via TOTP or SMS OTP |
| FR-AUTH-007 | 🟠 SHOULD | The system shall provide password reset functionality via verified email |
| FR-AUTH-008 | 🟡 COULD | The system shall support Single Sign-On (SSO) integration for enterprise environments |
| FR-AUTH-009 | 🔴 MUST | The system shall log all authentication events (login, logout, failed attempts) with timestamps and IP addresses |
| FR-AUTH-010 | 🔴 MUST | The system shall restrict access to features strictly based on the authenticated user's assigned role |

---

## 3. Carbon Scope Classification Module

| Req ID | Priority | Requirement Statement |
|--------|----------|----------------------|
| FR-CSC-001 | 🔴 MUST | The system shall classify all recorded emissions into GHG Protocol categories: Scope 1 (direct), Scope 2 (indirect — energy), and Scope 3 (indirect — value chain) |
| FR-CSC-002 | 🔴 MUST | The system shall provide a database of emission factors for at least 50 activity categories, referenced from IPCC, EPA, and DEFRA databases |
| FR-CSC-003 | 🔴 MUST | The system shall automatically calculate CO₂-equivalent (CO₂e) values for all recorded activities |
| FR-CSC-004 | 🔴 MUST | The system shall display a breakdown of emissions by Scope 1, Scope 2, and Scope 3 in all dashboards |
| FR-CSC-005 | 🟠 SHOULD | The system shall allow administrators to define custom activity categories with custom emission factors |
| FR-CSC-006 | 🟠 SHOULD | The system shall tag each emission record with a confidence score based on data completeness |
| FR-CSC-007 | 🟡 COULD | The system shall support automatic scope reclassification when source data is updated |
| FR-CSC-008 | 🔴 MUST | The system shall allow emission factors to be updated from external standard databases via API |
| FR-CSC-009 | 🔴 MUST | The system shall support the following Scope 3 categories as per GHG Protocol: purchased goods, business travel, employee commuting, and waste disposal |
| FR-CSC-010 | 🟠 SHOULD | The system shall generate a Scope 3 materiality assessment report highlighting the most significant categories |

---

## 4. Individual User — Personal Carbon Tracking Module

| Req ID | Priority | Requirement Statement |
|--------|----------|----------------------|
| FR-IND-001 | 🔴 MUST | The mobile application shall allow individual users to log daily activities across at least 5 categories: transportation, energy, food, waste, and shopping |
| FR-IND-002 | 🔴 MUST | The system shall compute and display a personalized daily, weekly, and monthly carbon footprint score in kg CO₂e |
| FR-IND-003 | 🔴 MUST | The system shall display a sustainability score (0–100) for each individual user based on their emission trends relative to national averages |
| FR-IND-004 | 🟠 SHOULD | The mobile application shall support offline data entry with automatic sync upon reconnection |
| FR-IND-005 | 🟠 SHOULD | The system shall send push notifications for daily activity logging reminders |
| FR-IND-006 | 🔴 MUST | The system shall display trend charts (7-day, 30-day, 90-day) of personal carbon footprint |
| FR-IND-007 | 🟡 COULD | The system shall allow users to connect to wearable devices or fitness apps for automatic activity import |
| FR-IND-008 | 🔴 MUST | The system shall allow users to set personal carbon reduction goals with milestone tracking |
| FR-IND-009 | 🟠 SHOULD | The system shall provide a leaderboard comparing user scores against anonymous peer groups |
| FR-IND-010 | 🟡 COULD | The system shall integrate with public transit APIs for automatic commute carbon calculation |
| FR-IND-011 | 🔴 MUST | The mobile app shall be available on iOS (≥ 14) and Android (≥ 10) platforms |
| FR-IND-012 | 🟠 SHOULD | The system shall allow users to export their personal carbon report as PDF |

---

## 5. Enterprise Carbon Monitoring Module

| Req ID | Priority | Requirement Statement |
|--------|----------|----------------------|
| FR-ENT-001 | 🔴 MUST | The enterprise web portal shall support organizational hierarchy setup: Company → Divisions → Departments → Locations |
| FR-ENT-002 | 🔴 MUST | The system shall aggregate and display total carbon emissions for the entire enterprise and per organizational unit |
| FR-ENT-003 | 🔴 MUST | The system shall support multi-location carbon monitoring with per-site emission breakdowns |
| FR-ENT-004 | 🔴 MUST | The system shall generate compliance reports aligned with GHG Protocol Corporate Standard |
| FR-ENT-005 | 🟠 SHOULD | The system shall support ISO 14064 data schema for compliance reporting |
| FR-ENT-006 | 🔴 MUST | The system shall allow enterprises to define emission reduction targets with year-over-year progress tracking |
| FR-ENT-007 | 🔴 MUST | The system shall support bulk data import from CSV/Excel files for historical emission data |
| FR-ENT-008 | 🟠 SHOULD | The system shall integrate with ERP systems (SAP, Oracle) via API for automated activity data ingestion |
| FR-ENT-009 | 🔴 MUST | Reports shall be exportable in PDF, CSV, and Excel formats |
| FR-ENT-010 | 🔴 MUST | The system shall provide a multi-KPI dashboard showing emission intensity, YoY change, and target gap |
| FR-ENT-011 | 🟠 SHOULD | The system shall support reduction attribution tracking — linking specific initiatives to measurable emission reductions |
| FR-ENT-012 | 🟡 COULD | The system shall provide a supplier emission tracking portal for Scope 3 value chain data collection |
| FR-ENT-013 | 🔴 MUST | Enterprise admins shall be able to invite and manage users within their organization |
| FR-ENT-014 | 🟠 SHOULD | The system shall send automated monthly carbon summary reports to designated enterprise stakeholders |

---

## 6. IT Infrastructure Carbon Module

| Req ID | Priority | Requirement Statement |
|--------|----------|----------------------|
| FR-IT-001 | 🔴 MUST | The system shall monitor CPU, memory, storage I/O, and network bandwidth consumption per server/VM in real time |
| FR-IT-002 | 🔴 MUST | The system shall calculate the carbon footprint of each server based on energy consumption and regional carbon intensity of the power grid |
| FR-IT-003 | 🔴 MUST | The system shall attribute carbon emissions to individual software projects or services running on monitored infrastructure |
| FR-IT-004 | 🟠 SHOULD | The system shall integrate with Kubernetes clusters to provide pod-level and namespace-level carbon attribution |
| FR-IT-005 | 🔴 MUST | The system shall maintain a database of cloud region carbon intensities (gCO₂/kWh) for major cloud providers |
| FR-IT-006 | 🟠 SHOULD | The system shall provide a peer software project comparison dashboard |
| FR-IT-007 | 🟡 COULD | The system shall recommend server consolidation or workload migration to lower-carbon regions |
| FR-IT-008 | 🔴 MUST | The system shall provide a real-time power consumption estimate (in kWh) alongside carbon estimates |
| FR-IT-009 | 🟠 SHOULD | The system shall support integration with AWS CloudWatch, Azure Monitor, and GCP Cloud Monitoring APIs |
| FR-IT-010 | 🔴 MUST | The system shall display a per-project carbon footprint dashboard accessible to IT admins |

---

## 7. Lab Operations Carbon Module

| Req ID | Priority | Requirement Statement |
|--------|----------|----------------------|
| FR-LAB-001 | 🔴 MUST | The system shall allow lab operators to register physical lab equipment with energy consumption ratings |
| FR-LAB-002 | 🔴 MUST | The system shall calculate lab operational carbon footprint based on equipment usage hours and energy mix |
| FR-LAB-003 | 🟠 SHOULD | The system shall track HVAC and building energy usage attributed to lab spaces |
| FR-LAB-004 | 🔴 MUST | The system shall provide a lab carbon dashboard with monthly emission summaries |
| FR-LAB-005 | 🟡 COULD | The system shall support peer lab benchmarking by sharing anonymized carbon data across participating institutions |
| FR-LAB-006 | 🟠 SHOULD | The system shall generate a per-project carbon report for software projects running in the lab environment |

---

## 8. Hotspot Detection Module

| Req ID | Priority | Requirement Statement |
|--------|----------|----------------------|
| FR-HSP-001 | 🔴 MUST | The system shall automatically identify the top 5 highest-emission activities/sources for each entity (user, department, enterprise) |
| FR-HSP-002 | 🔴 MUST | The system shall generate real-time alerts when emissions from any source exceed configurable threshold limits |
| FR-HSP-003 | 🟠 SHOULD | The system shall detect anomalous emission spikes using statistical outlier detection |
| FR-HSP-004 | 🟠 SHOULD | The system shall display hotspot trends over time, showing whether identified hotspots are improving or worsening |
| FR-HSP-005 | 🔴 MUST | Hotspot alerts shall be delivered via in-app notifications, email, and optionally SMS |
| FR-HSP-006 | 🟡 COULD | The system shall correlate hotspots with business events (e.g., product launches, seasonal demand) using external calendar data |

---

## 9. Financial Cost Correlation Module

| Req ID | Priority | Requirement Statement |
|--------|----------|----------------------|
| FR-FIN-001 | 🔴 MUST | The system shall convert all emission quantities to estimated financial cost using live carbon credit pricing |
| FR-FIN-002 | 🔴 MUST | The system shall support multiple carbon price sources including EU ETS, California Cap-and-Trade, and voluntary markets |
| FR-FIN-003 | 🟠 SHOULD | The system shall display a financial cost breakdown per scope, department, location, and activity type |
| FR-FIN-004 | 🟠 SHOULD | The system shall provide ROI analysis for proposed carbon reduction initiatives |
| FR-FIN-005 | 🔴 MUST | Carbon price data shall be refreshed at a minimum daily frequency |
| FR-FIN-006 | 🟡 COULD | The system shall allow users to set custom internal carbon prices (shadow pricing) for internal financial planning |
| FR-FIN-007 | 🟠 SHOULD | The system shall include a cost projection tool estimating future carbon costs under different emission trajectories |

---

## 10. AI-Driven Recommendations Engine

| Req ID | Priority | Requirement Statement |
|--------|----------|----------------------|
| FR-AI-001 | 🔴 MUST | The system shall generate personalized, actionable carbon reduction recommendations for individual users based on their emission profile |
| FR-AI-002 | 🔴 MUST | The system shall generate enterprise-level reduction strategies based on emission hotspot analysis |
| FR-AI-003 | 🟠 SHOULD | Recommendations shall be ranked by expected CO₂e impact and estimated cost/effort |
| FR-AI-004 | 🟠 SHOULD | The system shall use ML forecasting models to predict future emission trends over 3, 6, and 12-month horizons |
| FR-AI-005 | 🟡 COULD | The system shall incorporate external factors (weather, grid mix, market prices) into forecasting models |
| FR-AI-006 | 🔴 MUST | The AI engine shall retrain models on a scheduled basis (minimum monthly) with updated emission data |
| FR-AI-007 | 🟠 SHOULD | The system shall track the effectiveness of implemented recommendations and update future suggestions accordingly |
| FR-AI-008 | 🟡 COULD | The system shall offer a natural language query interface for users to ask carbon-related questions |

---

## 11. What-If Scenario Simulator

| Req ID | Priority | Requirement Statement |
|--------|----------|----------------------|
| FR-SIM-001 | 🔴 MUST | The system shall provide an interactive simulator where users can model the emission impact of hypothetical changes |
| FR-SIM-002 | 🔴 MUST | The simulator shall support at least the following scenario types: switching to EV, adopting renewable energy, changing supplier, reducing business travel |
| FR-SIM-003 | 🟠 SHOULD | The simulator shall display projected emission reductions and financial savings for each scenario |
| FR-SIM-004 | 🟠 SHOULD | Enterprise users shall be able to save, name, and compare multiple simulation scenarios |
| FR-SIM-005 | 🟡 COULD | The simulator shall include government policy scenarios (e.g., carbon tax introduction) |
| FR-SIM-006 | 🔴 MUST | The simulator output shall clearly state the assumptions used in each calculation |

---

## 12. Reporting & Export Module

| Req ID | Priority | Requirement Statement |
|--------|----------|----------------------|
| FR-RPT-001 | 🔴 MUST | The system shall generate a GHG Inventory Report covering Scope 1, 2, and 3 emissions |
| FR-RPT-002 | 🔴 MUST | Reports shall be exportable in PDF, CSV, and Excel (XLSX) formats |
| FR-RPT-003 | 🟠 SHOULD | The system shall support scheduled automatic report generation and email delivery |
| FR-RPT-004 | 🟡 COULD | The system shall provide a public-facing transparency dashboard for enterprises wishing to disclose emission data |
| FR-RPT-005 | 🔴 MUST | All reports shall include audit trails showing data sources, emission factors used, and calculation methodology |

---

## 13. Requirements Summary Statistics

| Module | MUST | SHOULD | COULD | WON'T | Total |
|--------|------|--------|-------|-------|-------|
| Authentication | 6 | 2 | 1 | 0 | 9 |
| Carbon Scope Classification | 6 | 3 | 1 | 0 | 10 |
| Individual Tracking | 5 | 4 | 3 | 0 | 12 |
| Enterprise Monitoring | 7 | 4 | 3 | 0 | 14 |
| IT Infrastructure | 5 | 4 | 1 | 0 | 10 |
| Lab Operations | 3 | 2 | 1 | 0 | 6 |
| Hotspot Detection | 3 | 2 | 1 | 0 | 6 |
| Financial Correlation | 3 | 3 | 1 | 0 | 7 |
| AI Recommendations | 3 | 3 | 2 | 0 | 8 |
| What-If Simulator | 3 | 2 | 1 | 0 | 6 |
| Reporting & Export | 3 | 1 | 1 | 0 | 5 |
| **TOTAL** | **47** | **30** | **16** | **0** | **93** |

---

## 14. Revision History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2026-08-16 | Project Team | Initial document — all 93 requirements captured & frozen |

---

*This document is part of the Phase 1 Requirements Package. Functional requirements are frozen as of v1.0.*
