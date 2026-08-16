# Acceptance Criteria Baseline
## Multi-Scale Carbon Intelligence Platform
### Phase 1 — Requirements Gathering & Analysis

---

**Document ID:** CIP-P1-AC-005  
**Version:** 1.0  
**Date:** 2026-08-16  
**Status:** 🟢 Approved & Frozen  

---

## 1. Introduction

This document defines the baseline acceptance criteria for the Multi-Scale Carbon Intelligence Platform. Each acceptance criterion is mapped to one or more functional/non-functional requirements. Criteria are written in Given-When-Then (GWT) format to enable direct translation into automated test cases during Phase 4 (Integration & Testing).

---

## 2. Authentication & Access Control — Acceptance Criteria

### AC-AUTH-001: User Registration
**Maps to:** FR-AUTH-001

> **Given** an unregistered user on the registration page  
> **When** they submit a valid email address and password (minimum 8 characters, at least 1 uppercase, 1 number)  
> **Then** a new account shall be created, a verification email shall be sent, and the user shall see a success confirmation message

### AC-AUTH-002: OAuth Login
**Maps to:** FR-AUTH-002

> **Given** a user who selects "Sign in with Google"  
> **When** they authenticate successfully with their Google account  
> **Then** they shall be logged in and directed to their role-appropriate dashboard, with their Google profile information pre-populated

### AC-AUTH-003: Role-Based Access Enforcement
**Maps to:** FR-AUTH-003, FR-AUTH-010

> **Given** an Individual User (role: `user`) who is authenticated  
> **When** they attempt to access the Enterprise Admin dashboard URL directly  
> **Then** they shall receive a 403 Forbidden response and be shown an "Access Denied" page

### AC-AUTH-004: Session Expiry
**Maps to:** FR-AUTH-004

> **Given** an authenticated user whose JWT token has expired  
> **When** they make any API request  
> **Then** the system shall return a 401 Unauthorized response and redirect the user to the login page

### AC-AUTH-005: Multi-Factor Authentication
**Maps to:** FR-AUTH-006

> **Given** a user with MFA enabled  
> **When** they enter correct email/password credentials  
> **Then** the system shall prompt for an OTP code before granting access, and reject any invalid or expired OTP codes

---

## 3. Carbon Scope Classification — Acceptance Criteria

### AC-CSC-001: Scope 1 Calculation
**Maps to:** FR-CSC-001, FR-CSC-003

> **Given** a user logs 100 km of petrol car travel  
> **When** the calculation engine processes this record  
> **Then** the emission shall be classified as Scope 1, calculated as `100 km × 0.192 kgCO₂e/km = 19.2 kgCO₂e` (using DEFRA 2024 petrol car factor), and displayed in the Scope 1 dashboard section

### AC-CSC-002: Scope 2 Calculation
**Maps to:** FR-CSC-001, FR-CSC-003

> **Given** an enterprise records 10,000 kWh of grid electricity consumption in India  
> **When** the system calculates the emission  
> **Then** it shall be classified as Scope 2, calculated using the India grid intensity factor (708 gCO₂/kWh), resulting in 7,080 kgCO₂e (7.08 tCO₂e)

### AC-CSC-003: Emission Factor Update
**Maps to:** FR-CSC-008

> **Given** a system administrator triggers an emission factor database refresh via the admin panel  
> **When** the update completes  
> **Then** all future calculations shall use the new factors, existing historical records shall retain the factor used at time of entry, and the update shall be logged in the audit trail

### AC-CSC-004: Scope Breakdown Display
**Maps to:** FR-CSC-004

> **Given** an enterprise user views their annual emission dashboard  
> **When** the dashboard loads  
> **Then** it shall display three distinct panels showing Scope 1, Scope 2, and Scope 3 totals in tCO₂e, with percentage of total for each scope, and a combined total

---

## 4. Individual Carbon Tracking — Acceptance Criteria

### AC-IND-001: Activity Logging
**Maps to:** FR-IND-001

> **Given** an individual user on the mobile app activity log screen  
> **When** they select "Transportation" > "Car" > "Petrol" and enter 25 km  
> **Then** the system shall calculate and display the emission (4.8 kgCO₂e), save the record, and update the daily total in real time

### AC-IND-002: Daily Carbon Score
**Maps to:** FR-IND-002, FR-IND-003

> **Given** an individual user has logged all activities for the day  
> **When** they view their home dashboard  
> **Then** they shall see their total daily carbon footprint in kgCO₂e, their sustainability score (0–100) based on comparison to national average, and a color indicator (green/yellow/red) for their performance

### AC-IND-003: Offline Data Sync
**Maps to:** FR-IND-004

> **Given** an individual user is in offline mode and logs 3 activities  
> **When** their device reconnects to the internet  
> **Then** all 3 offline activities shall automatically sync to the server within 60 seconds, without requiring any user action

### AC-IND-004: Trend Charts
**Maps to:** FR-IND-006

> **Given** a user with at least 30 days of activity history  
> **When** they navigate to the trends section  
> **Then** they shall see a line chart displaying daily carbon totals for the last 30 days, with a 7-day rolling average overlay

### AC-IND-005: Reduction Goal Tracking
**Maps to:** FR-IND-008

> **Given** a user sets a monthly carbon reduction goal (e.g., "reduce by 20% vs last month")  
> **When** they view their dashboard  
> **Then** they shall see a progress indicator showing current % progress toward their goal and an estimated trajectory

---

## 5. Enterprise Monitoring — Acceptance Criteria

### AC-ENT-001: Organizational Hierarchy
**Maps to:** FR-ENT-001

> **Given** an enterprise admin sets up their organization  
> **When** they create the hierarchy: Company → "North Division" → "IT Department" → "London Office"  
> **Then** the system shall save this structure and all subsequently logged emissions in "London Office" shall aggregate upward through all parent levels

### AC-ENT-002: Multi-Location Dashboard
**Maps to:** FR-ENT-003

> **Given** an enterprise with emissions logged across 5 office locations  
> **When** an enterprise admin views the multi-location dashboard  
> **Then** they shall see a sortable table showing total tCO₂e per location, a map visualization of locations with emission intensity color-coding, and totals summing to the enterprise total

### AC-ENT-003: GHG Protocol Compliance Report
**Maps to:** FR-ENT-004

> **Given** an enterprise admin generates an annual GHG Inventory Report  
> **When** the report is exported as PDF  
> **Then** it shall contain: reporting organization details, reporting period, Scope 1/2/3 totals, methodology description, emission factor sources, and comply with the GHG Protocol Corporate Standard template structure

### AC-ENT-004: Bulk Data Import
**Maps to:** FR-ENT-007

> **Given** an enterprise admin uploads a CSV file with 10,000 historical emission records  
> **When** the import job completes  
> **Then** valid records shall be imported and visible in the dashboard, invalid records shall be listed in an error report with row numbers and error descriptions, and no invalid records shall be silently discarded

---

## 6. IT Infrastructure Module — Acceptance Criteria

### AC-IT-001: Server Carbon Calculation
**Maps to:** FR-IT-001, FR-IT-002

> **Given** a server running at 70% CPU utilization (TDP: 150W) with 32GB RAM used, consuming regional grid electricity at 415 gCO₂/kWh  
> **When** the carbon engine processes 1 hour of metrics  
> **Then** the energy consumption shall be calculated as approximately 0.117 kWh and the carbon emission as approximately 48.6 gCO₂

### AC-IT-002: Project Attribution
**Maps to:** FR-IT-003

> **Given** a server hosts 3 software projects consuming different shares of CPU  
> **When** the carbon attribution module runs  
> **Then** each project shall be attributed carbon proportional to its CPU/memory share, summing to the server's total carbon

---

## 7. Hotspot Detection — Acceptance Criteria

### AC-HSP-001: Top Hotspot Identification
**Maps to:** FR-HSP-001

> **Given** a user has 30+ days of emission data across 10 activity categories  
> **When** they view the Hotspot Analysis dashboard  
> **Then** the system shall display the top 5 categories ranked by emission contribution, each showing: category name, total CO₂e, % of total, and 30-day trend (improving/stable/worsening)

### AC-HSP-002: Threshold Alert
**Maps to:** FR-HSP-002, FR-HSP-005

> **Given** an enterprise admin has set a monthly electricity emission alert at 50 tCO₂e  
> **When** the current month's electricity emissions exceed 50 tCO₂e  
> **Then** an alert email shall be sent to the configured recipients within 5 minutes, and an in-app notification shall appear on the next dashboard refresh

### AC-HSP-003: Anomaly Detection
**Maps to:** FR-HSP-003

> **Given** a user's daily transportation emissions are consistently ~5 kgCO₂e for 30 days  
> **When** they log a day with 35 kgCO₂e transportation emissions (anomaly)  
> **Then** the system shall flag this as an anomaly in the emission log, and the user shall receive a notification highlighting the unusual spike

---

## 8. Financial Cost Correlation — Acceptance Criteria

### AC-FIN-001: Emission-to-Cost Conversion
**Maps to:** FR-FIN-001

> **Given** an enterprise's monthly Scope 2 emissions are 100 tCO₂e and the current EU ETS carbon price is €60/tCO₂e  
> **When** they view the financial impact dashboard  
> **Then** the system shall display the financial equivalent as €6,000, with the carbon price source (EU ETS) and last-updated timestamp clearly shown

### AC-FIN-002: Daily Price Refresh
**Maps to:** FR-FIN-005

> **Given** the carbon price data feed is operational  
> **When** the daily price update job runs  
> **Then** the new prices shall be reflected in all financial calculations within 1 hour of the update

---

## 9. AI Recommendations — Acceptance Criteria

### AC-AI-001: Personalized Recommendations
**Maps to:** FR-AI-001

> **Given** an individual user with 90 days of activity data where transportation accounts for 65% of emissions  
> **When** they navigate to the Recommendations section  
> **Then** at least 3 of the top 5 recommendations shall be transportation-related, each showing: recommendation text, estimated CO₂e saving per year, effort level (Low/Medium/High), and estimated cost

### AC-AI-002: Forecast Accuracy
**Maps to:** FR-AI-004

> **Given** the AI forecasting model is trained on at least 90 days of emission data  
> **When** a 3-month forecast is generated  
> **Then** the forecast shall include confidence intervals, and the baseline forecast value shall be displayed alongside a trend direction indicator

---

## 10. What-If Simulator — Acceptance Criteria

### AC-SIM-001: EV Switch Scenario
**Maps to:** FR-SIM-001, FR-SIM-002

> **Given** an individual user who drives a petrol car 15,000 km/year (baseline: 2,880 kgCO₂e)  
> **When** they run the "Switch to EV" scenario  
> **Then** the simulator shall calculate the projected emission under EV usage (using grid electricity factor for the user's region), display the CO₂e reduction, and show the financial saving based on current carbon price

### AC-SIM-002: Scenario Comparison
**Maps to:** FR-SIM-004

> **Given** an enterprise admin who has saved 3 scenarios  
> **When** they navigate to the Scenario Comparison view  
> **Then** they shall see a table and bar chart comparing all 3 scenarios by: baseline emissions, projected emissions, reduction %, and estimated cost saving

---

## 11. Performance Acceptance Criteria

### AC-PERF-001: Dashboard Load Time
**Maps to:** NFR-PERF-001

> **Given** the platform is under normal load (up to 5,000 concurrent users)  
> **When** a user navigates to the main dashboard  
> **Then** the page shall be fully interactive within 2 seconds (measured at 95th percentile)

### AC-PERF-002: Concurrent Users
**Maps to:** NFR-PERF-005

> **Given** a load test simulating 10,000 concurrent active user sessions  
> **When** each session performs typical user actions (logging activity, viewing dashboard)  
> **Then** the average API response time shall remain below 500ms and no errors shall occur due to capacity constraints

---

## 12. Security Acceptance Criteria

### AC-SEC-001: Data Encryption in Transit
**Maps to:** NFR-SEC-001

> **Given** any API communication between client and server  
> **When** a security scan is performed  
> **Then** all connections shall use TLS 1.2 or higher, and no plaintext HTTP connections shall be accepted

### AC-SEC-002: Cross-Tenant Isolation
**Maps to:** NFR-SEC-011

> **Given** an authenticated enterprise admin for Company A  
> **When** they make any API request for emission data  
> **Then** only data belonging to Company A shall be returned; all other enterprise data shall be completely inaccessible regardless of the request parameters used

---

## 13. Acceptance Criteria Summary

| Module | Total AC | MUST Pass (Critical) |
|--------|----------|---------------------|
| Authentication | 5 | 5 |
| Carbon Scope Classification | 4 | 4 |
| Individual Tracking | 5 | 5 |
| Enterprise Monitoring | 4 | 4 |
| IT Infrastructure | 2 | 2 |
| Hotspot Detection | 3 | 3 |
| Financial Correlation | 2 | 2 |
| AI Recommendations | 2 | 2 |
| What-If Simulator | 2 | 2 |
| Performance | 2 | 2 |
| Security | 2 | 2 |
| **TOTAL** | **33** | **33** |

---

## 14. Test Phase Mapping

| Acceptance Criteria | Test Phase |
|---------------------|-----------|
| AC-AUTH-* | Phase 4 — Unit + Integration Testing |
| AC-CSC-* | Phase 4 — Unit Testing + System Testing |
| AC-IND-* | Phase 4 — Integration + UAT |
| AC-ENT-* | Phase 4 — Integration + UAT |
| AC-IT-* | Phase 4 — System Testing |
| AC-HSP-* | Phase 4 — System Testing |
| AC-FIN-* | Phase 4 — Integration Testing |
| AC-AI-* | Phase 4 — System Testing |
| AC-SIM-* | Phase 4 — UAT |
| AC-PERF-* | Phase 4 — Performance Testing |
| AC-SEC-* | Phase 4 — Security Testing |

---

## 15. Revision History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2026-08-16 | Project Team | Initial document — 33 acceptance criteria defined & frozen |

---

*This document is part of the Phase 1 Requirements Package. Acceptance criteria baseline is frozen as of v1.0.*
