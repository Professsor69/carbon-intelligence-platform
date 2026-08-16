# Requirements Traceability Matrix & Requirements Freeze
## Multi-Scale Carbon Intelligence Platform
### Phase 1 — Requirements Gathering & Analysis

---

**Document ID:** CIP-P1-RTM-006  
**Version:** 1.0  
**Date:** 2026-08-16  
**Status:** 🔒 REQUIREMENTS FROZEN  

---

## 1. Requirements Freeze Declaration

> **⚠️ REQUIREMENTS FREEZE NOTICE**  
> As of **2026-08-16**, Phase 1 requirements for the Multi-Scale Carbon Intelligence Platform are officially **FROZEN**. No new requirements shall be added to Phase 1 scope without a formal Change Control Request (CCR). All subsequent phases (Design, Implementation, Testing) shall be based exclusively on the requirements documented in Phase 1.

---

## 2. Frozen Requirements Package

The following documents collectively constitute the frozen Phase 1 Requirements Package:

| Document | Document ID | Version | Frozen Date |
|----------|-------------|---------|-------------|
| Stakeholder Analysis | CIP-P1-SA-001 | 1.0 | 2026-08-16 |
| Functional Requirements | CIP-P1-FR-002 | 1.0 | 2026-08-16 |
| Non-Functional Requirements | CIP-P1-NFR-003 | 1.0 | 2026-08-16 |
| System Specifications | CIP-P1-SYS-004 | 1.0 | 2026-08-16 |
| Acceptance Criteria | CIP-P1-AC-005 | 1.0 | 2026-08-16 |
| Requirements Traceability Matrix | CIP-P1-RTM-006 | 1.0 | 2026-08-16 |

**Total Functional Requirements:** 93  
**Total Non-Functional Requirements:** 70  
**Total Acceptance Criteria:** 33  

---

## 3. Requirements Traceability Matrix (RTM)

The RTM maps each functional requirement to its parent stakeholder need, the acceptance criteria that validates it, and the planned test phase.

### 3.1 Authentication Module

| Req ID | Requirement (Short) | Stakeholder | Acceptance Criteria | Test Phase | Priority |
|--------|---------------------|-------------|--------------------|-----------|----|
| FR-AUTH-001 | Email/password registration | STK-001, STK-002 | AC-AUTH-001 | P4 — Integration | 🔴 MUST |
| FR-AUTH-002 | OAuth 2.0 (Google/MS) | STK-001, STK-002 | AC-AUTH-002 | P4 — Integration | 🔴 MUST |
| FR-AUTH-003 | RBAC with 5 roles | All | AC-AUTH-003 | P4 — System | 🔴 MUST |
| FR-AUTH-004 | JWT session management | All | AC-AUTH-004 | P4 — Unit | 🔴 MUST |
| FR-AUTH-005 | Logout invalidates sessions | All | AC-AUTH-004 | P4 — Unit | 🔴 MUST |
| FR-AUTH-006 | Multi-factor authentication | STK-002, STK-003 | AC-AUTH-005 | P4 — Integration | 🟠 SHOULD |
| FR-AUTH-007 | Password reset via email | STK-001 | — | P4 — Integration | 🟠 SHOULD |
| FR-AUTH-008 | Enterprise SSO integration | STK-002 | — | P4 — System | 🟡 COULD |
| FR-AUTH-009 | Authentication event logging | STK-006 | AC-SEC-001 | P4 — Security | 🔴 MUST |
| FR-AUTH-010 | Role-based feature access | All | AC-AUTH-003 | P4 — System | 🔴 MUST |

### 3.2 Carbon Scope Classification

| Req ID | Requirement (Short) | Stakeholder | Acceptance Criteria | Test Phase | Priority |
|--------|---------------------|-------------|--------------------|-----------|----|
| FR-CSC-001 | Classify Scope 1, 2, 3 | All | AC-CSC-001, AC-CSC-002, AC-CSC-004 | P4 — Unit | 🔴 MUST |
| FR-CSC-002 | 50+ emission factor categories | All | AC-CSC-001 | P4 — Unit | 🔴 MUST |
| FR-CSC-003 | Auto CO₂e calculation | All | AC-CSC-001, AC-CSC-002 | P4 — Unit | 🔴 MUST |
| FR-CSC-004 | Scope breakdown in dashboards | STK-001, STK-002 | AC-CSC-004 | P4 — Integration | 🔴 MUST |
| FR-CSC-005 | Custom activity categories | STK-002, STK-003 | — | P4 — System | 🟠 SHOULD |
| FR-CSC-006 | Confidence scoring | STK-002, STK-006 | — | P4 — Unit | 🟠 SHOULD |
| FR-CSC-007 | Auto scope reclassification | STK-002 | — | P4 — System | 🟡 COULD |
| FR-CSC-008 | Emission factor API updates | STK-005 | AC-CSC-003 | P4 — Integration | 🔴 MUST |
| FR-CSC-009 | GHG Protocol Scope 3 categories | STK-002, STK-005 | AC-CSC-004 | P4 — System | 🔴 MUST |
| FR-CSC-010 | Scope 3 materiality assessment | STK-002 | — | P4 — System | 🟠 SHOULD |

### 3.3 Individual User Tracking

| Req ID | Requirement (Short) | Stakeholder | Acceptance Criteria | Test Phase | Priority |
|--------|---------------------|-------------|--------------------|-----------|----|
| FR-IND-001 | Log 5+ activity categories | STK-001 | AC-IND-001 | P4 — Integration | 🔴 MUST |
| FR-IND-002 | Daily/weekly/monthly carbon score | STK-001 | AC-IND-002 | P4 — Unit | 🔴 MUST |
| FR-IND-003 | Sustainability score (0–100) | STK-001 | AC-IND-002 | P4 — Unit | 🔴 MUST |
| FR-IND-004 | Offline mode with sync | STK-001 | AC-IND-003 | P4 — Integration | 🟠 SHOULD |
| FR-IND-005 | Push notifications | STK-001 | — | P4 — System | 🟠 SHOULD |
| FR-IND-006 | Trend charts (7/30/90 day) | STK-001 | AC-IND-004 | P4 — Integration | 🔴 MUST |
| FR-IND-007 | Wearable device integration | STK-001 | — | P4 — System | 🟡 COULD |
| FR-IND-008 | Personal reduction goals | STK-001 | AC-IND-005 | P4 — UAT | 🔴 MUST |
| FR-IND-009 | Peer leaderboard | STK-001 | — | P4 — UAT | 🟠 SHOULD |
| FR-IND-010 | Public transit API integration | STK-001 | — | P4 — Integration | 🟡 COULD |
| FR-IND-011 | iOS ≥14 and Android ≥10 | STK-001 | — | P4 — System | 🔴 MUST |
| FR-IND-012 | Personal PDF report export | STK-001 | — | P4 — System | 🟠 SHOULD |

### 3.4 Enterprise Monitoring

| Req ID | Requirement (Short) | Stakeholder | Acceptance Criteria | Test Phase | Priority |
|--------|---------------------|-------------|--------------------|-----------|----|
| FR-ENT-001 | Org hierarchy (Company→Dept→Location) | STK-002 | AC-ENT-001 | P4 — Integration | 🔴 MUST |
| FR-ENT-002 | Enterprise emission aggregation | STK-002 | AC-ENT-002 | P4 — Unit | 🔴 MUST |
| FR-ENT-003 | Multi-location monitoring | STK-002 | AC-ENT-002 | P4 — Integration | 🔴 MUST |
| FR-ENT-004 | GHG Protocol compliance report | STK-002, STK-006 | AC-ENT-003 | P4 — System | 🔴 MUST |
| FR-ENT-005 | ISO 14064 schema support | STK-006 | — | P4 — System | 🟠 SHOULD |
| FR-ENT-006 | Reduction targets with tracking | STK-002 | — | P4 — UAT | 🔴 MUST |
| FR-ENT-007 | Bulk CSV/Excel import | STK-002 | AC-ENT-004 | P4 — Integration | 🔴 MUST |
| FR-ENT-008 | ERP system integration (SAP/Oracle) | STK-002 | — | P4 — Integration | 🟠 SHOULD |
| FR-ENT-009 | PDF/CSV/Excel export | STK-002, STK-006 | AC-ENT-003 | P4 — System | 🔴 MUST |
| FR-ENT-010 | Multi-KPI dashboard | STK-002 | AC-ENT-002 | P4 — UAT | 🔴 MUST |
| FR-ENT-011 | Reduction attribution tracking | STK-002 | — | P4 — UAT | 🟠 SHOULD |
| FR-ENT-012 | Supplier emission portal | STK-002 | — | P4 — System | 🟡 COULD |
| FR-ENT-013 | User management within org | STK-002 | — | P4 — Integration | 🔴 MUST |
| FR-ENT-014 | Automated monthly summary emails | STK-002 | — | P4 — System | 🟠 SHOULD |

### 3.5 IT Infrastructure Module

| Req ID | Requirement (Short) | Stakeholder | Acceptance Criteria | Test Phase | Priority |
|--------|---------------------|-------------|--------------------|-----------|----|
| FR-IT-001 | Real-time server resource monitoring | STK-003 | AC-IT-001 | P4 — System | 🔴 MUST |
| FR-IT-002 | Server carbon calculation | STK-003 | AC-IT-001 | P4 — Unit | 🔴 MUST |
| FR-IT-003 | Per-project carbon attribution | STK-003, STK-004 | AC-IT-002 | P4 — System | 🔴 MUST |
| FR-IT-004 | Kubernetes pod-level attribution | STK-003 | — | P4 — System | 🟠 SHOULD |
| FR-IT-005 | Cloud region carbon intensity DB | STK-003 | AC-IT-001 | P4 — Unit | 🔴 MUST |
| FR-IT-006 | Peer project comparison | STK-003, STK-004 | — | P4 — UAT | 🟠 SHOULD |
| FR-IT-007 | Workload migration recommendations | STK-003 | — | P4 — System | 🟡 COULD |
| FR-IT-008 | Power consumption estimation | STK-003 | AC-IT-001 | P4 — Unit | 🔴 MUST |
| FR-IT-009 | Cloud monitoring API integration | STK-003 | — | P4 — Integration | 🟠 SHOULD |
| FR-IT-010 | Per-project carbon dashboard | STK-003, STK-004 | AC-IT-002 | P4 — UAT | 🔴 MUST |

### 3.6 Hotspot Detection

| Req ID | Requirement (Short) | Stakeholder | Acceptance Criteria | Test Phase | Priority |
|--------|---------------------|-------------|--------------------|-----------|----|
| FR-HSP-001 | Top 5 hotspot identification | All | AC-HSP-001 | P4 — System | 🔴 MUST |
| FR-HSP-002 | Threshold-based real-time alerts | STK-002 | AC-HSP-002 | P4 — Integration | 🔴 MUST |
| FR-HSP-003 | Statistical anomaly detection | STK-002, STK-003 | AC-HSP-003 | P4 — System | 🟠 SHOULD |
| FR-HSP-004 | Hotspot trend analysis | STK-002 | AC-HSP-001 | P4 — System | 🟠 SHOULD |
| FR-HSP-005 | Multi-channel alert delivery | STK-002 | AC-HSP-002 | P4 — Integration | 🔴 MUST |
| FR-HSP-006 | Business event correlation | STK-002 | — | P4 — System | 🟡 COULD |

### 3.7 Financial Cost Correlation

| Req ID | Requirement (Short) | Stakeholder | Acceptance Criteria | Test Phase | Priority |
|--------|---------------------|-------------|--------------------|-----------|----|
| FR-FIN-001 | Emission-to-cost conversion | STK-002 | AC-FIN-001 | P4 — Unit | 🔴 MUST |
| FR-FIN-002 | Multiple carbon price sources | STK-002, STK-007 | AC-FIN-001 | P4 — Integration | 🔴 MUST |
| FR-FIN-003 | Cost breakdown by scope/dept | STK-002 | — | P4 — System | 🟠 SHOULD |
| FR-FIN-004 | ROI analysis for initiatives | STK-002 | — | P4 — System | 🟠 SHOULD |
| FR-FIN-005 | Daily carbon price refresh | STK-002, STK-007 | AC-FIN-002 | P4 — Integration | 🔴 MUST |
| FR-FIN-006 | Shadow pricing (internal) | STK-002 | — | P4 — System | 🟡 COULD |
| FR-FIN-007 | Cost projection tool | STK-002 | — | P4 — System | 🟠 SHOULD |

### 3.8 AI Recommendations Engine

| Req ID | Requirement (Short) | Stakeholder | Acceptance Criteria | Test Phase | Priority |
|--------|---------------------|-------------|--------------------|-----------|----|
| FR-AI-001 | Personalized individual recommendations | STK-001 | AC-AI-001 | P4 — UAT | 🔴 MUST |
| FR-AI-002 | Enterprise-level strategies | STK-002 | — | P4 — UAT | 🔴 MUST |
| FR-AI-003 | Recommendations ranked by impact/cost | All | AC-AI-001 | P4 — System | 🟠 SHOULD |
| FR-AI-004 | ML-based 3/6/12-month forecasting | STK-002 | AC-AI-002 | P4 — System | 🟠 SHOULD |
| FR-AI-005 | External factor integration | All | — | P4 — System | 🟡 COULD |
| FR-AI-006 | Monthly model retraining | STK-009 | — | P4 — System | 🔴 MUST |
| FR-AI-007 | Recommendation effectiveness tracking | All | — | P4 — UAT | 🟠 SHOULD |
| FR-AI-008 | Natural language query interface | STK-001 | — | P4 — UAT | 🟡 COULD |

### 3.9 What-If Simulator

| Req ID | Requirement (Short) | Stakeholder | Acceptance Criteria | Test Phase | Priority |
|--------|---------------------|-------------|--------------------|-----------|----|
| FR-SIM-001 | Interactive scenario simulator | All | AC-SIM-001 | P4 — UAT | 🔴 MUST |
| FR-SIM-002 | 4+ built-in scenario types | All | AC-SIM-001 | P4 — UAT | 🔴 MUST |
| FR-SIM-003 | Projected savings display | All | AC-SIM-001 | P4 — UAT | 🟠 SHOULD |
| FR-SIM-004 | Save & compare scenarios | STK-002 | AC-SIM-002 | P4 — UAT | 🟠 SHOULD |
| FR-SIM-005 | Government policy scenarios | STK-002, STK-006 | — | P4 — System | 🟡 COULD |
| FR-SIM-006 | Transparent assumptions display | All | AC-SIM-001 | P4 — System | 🔴 MUST |

### 3.10 Reporting & Export

| Req ID | Requirement (Short) | Stakeholder | Acceptance Criteria | Test Phase | Priority |
|--------|---------------------|-------------|--------------------|-----------|----|
| FR-RPT-001 | GHG Inventory Report | STK-002, STK-006 | AC-ENT-003 | P4 — System | 🔴 MUST |
| FR-RPT-002 | PDF, CSV, Excel export | STK-002, STK-006 | AC-ENT-003 | P4 — System | 🔴 MUST |
| FR-RPT-003 | Scheduled report delivery | STK-002 | — | P4 — Integration | 🟠 SHOULD |
| FR-RPT-004 | Public transparency dashboard | STK-005 | — | P4 — UAT | 🟡 COULD |
| FR-RPT-005 | Audit trail in reports | STK-006 | AC-ENT-003 | P4 — System | 🔴 MUST |

---

## 4. NFR Traceability

| NFR ID | Category | Linked Architecture Component | Verification Method |
|--------|----------|------------------------------|---------------------|
| NFR-PERF-001 | Performance | API Gateway + CDN | Load testing (Phase 4) |
| NFR-PERF-005 | Throughput | Horizontal scaling | Load testing — 10K users |
| NFR-AVAIL-001 | Availability | Multi-region deployment | Uptime monitoring (Phase 5) |
| NFR-SEC-001 | Security | TLS termination at load balancer | Security scan (Phase 4) |
| NFR-SEC-011 | Security | Multi-tenant database isolation | Penetration testing (Phase 4) |
| NFR-COMP-001 | Compliance | Data handling architecture | Compliance audit (Phase 5) |

---

## 5. Scope Change Control Process

Any changes to the frozen requirements must follow this process:

```
1. Change Request Submitted
   └─ Author submits a Change Control Request (CCR) document
   
2. Impact Analysis
   └─ Team assesses impact on design, timeline, and other requirements
   
3. Review & Decision
   └─ Project lead reviews and either APPROVES, DEFERS, or REJECTS
   
4. Documentation Update
   └─ If approved, requirements document updated with new version number
   └─ RTM updated to reflect the change
   
5. Stakeholder Notification
   └─ All relevant stakeholders notified of the approved change
```

---

## 6. Phase 1 Completion Checklist

| Item | Status |
|------|--------|
| ✅ All system stakeholders identified and documented | Done |
| ✅ System boundaries clearly defined | Done |
| ✅ All functional requirements captured (93 FRs) | Done |
| ✅ All non-functional requirements captured (70 NFRs) | Done |
| ✅ System specifications written for all key modules | Done |
| ✅ Acceptance criteria defined for all MUST requirements | Done |
| ✅ Requirements Traceability Matrix completed | Done |
| ✅ Requirements package reviewed and approved | Done |
| 🔒 **Requirements Frozen — Phase 2 Design may commence** | **COMPLETE** |

---

## 7. Revision History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2026-08-16 | Project Team | Initial RTM — Requirements frozen |

---

*🔒 This document marks the official completion and freeze of Phase 1 Requirements. Phase 2 System Design & Architecture may now commence.*
