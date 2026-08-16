# Stakeholder Analysis
## Multi-Scale Carbon Intelligence Platform
### Phase 1 — Requirements Gathering & Analysis

---

**Document ID:** CIP-P1-SA-001  
**Version:** 1.0  
**Date:** 2026-08-16  
**Status:** 🟢 Approved & Frozen  

---

## 1. Purpose

This document identifies and analyzes all stakeholders of the Multi-Scale Carbon Intelligence Platform. It defines their roles, interests, influence levels, and requirements to establish clear system boundaries and ensure the platform meets the needs of all relevant parties.

---

## 2. Stakeholder Identification Summary

| Stakeholder ID | Stakeholder Group | Category | Influence Level | Interest Level |
|---------------|-------------------|----------|-----------------|----------------|
| STK-001 | Individual Users | Primary | Medium | High |
| STK-002 | Enterprise Administrators | Primary | High | High |
| STK-003 | IT Infrastructure Teams | Primary | High | High |
| STK-004 | Lab Operators | Primary | Medium | High |
| STK-005 | Environmental Organizations | External | Low | High |
| STK-006 | Regulatory Bodies | External | High | Medium |
| STK-007 | Carbon Credit Marketplaces | External | Medium | Medium |
| STK-008 | Cloud Service Providers | External | Medium | Low |
| STK-009 | Project Development Team | Internal | High | High |

---

## 3. Detailed Stakeholder Profiles

### STK-001 — Individual Users

| Attribute | Detail |
|-----------|--------|
| **Description** | End-users who track their personal carbon footprint through daily habits |
| **Examples** | Commuters, household members, students, professionals |
| **Primary Goals** | Track daily carbon emissions from commuting, energy use, food, and waste |
| **System Interactions** | Mobile application (iOS/Android) — primary interface |
| **Key Needs** | Simple UI, personalized sustainability score, AI recommendations, offline support |
| **Pain Points** | Complex data entry, lack of actionable insights, no progress tracking |
| **Success Criteria** | Measurable reduction in personal carbon footprint over time |

**Tracked Activities:**
- 🚗 Transportation & commuting (car, public transit, flights)
- ⚡ Home energy consumption (electricity, gas, heating)
- 🗑️ Waste generation and recycling behavior
- 🍔 Dietary choices and food sourcing
- 🛍️ Consumer purchases and product lifecycle

---

### STK-002 — Enterprise Administrators

| Attribute | Detail |
|-----------|--------|
| **Description** | Corporate managers responsible for organizational carbon reporting and sustainability |
| **Examples** | Sustainability officers, ESG managers, facility managers, C-suite executives |
| **Primary Goals** | Monitor, report, and reduce enterprise-wide carbon emissions across all locations |
| **System Interactions** | Enterprise Web Portal — primary interface |
| **Key Needs** | Multi-location dashboards, compliance reports, department-level attribution |
| **Pain Points** | Fragmented data sources, manual reporting, lack of real-time visibility |
| **Success Criteria** | Compliance with GHG Protocol standards, reduced scope 1/2/3 emissions |

**Key Requirements:**
- Multi-site emission aggregation and comparison
- Automated regulatory compliance report generation (GHG Protocol, ISO 14064)
- Departmental carbon attribution and budget allocation
- Executive-level KPI dashboards
- Export to PDF, Excel, and CSV formats

---

### STK-003 — IT Infrastructure Teams

| Attribute | Detail |
|-----------|--------|
| **Description** | DevOps and infrastructure engineers responsible for server and software workloads |
| **Examples** | Cloud architects, server admins, DevOps engineers, platform engineers |
| **Primary Goals** | Track and optimize the carbon footprint of software systems and server infrastructure |
| **System Interactions** | Infrastructure Carbon Dashboard — specialized module |
| **Key Needs** | Real-time server resource monitoring, per-project attribution, energy efficiency metrics |
| **Pain Points** | No visibility into energy cost of software workloads, no per-service attribution |
| **Success Criteria** | Accurate carbon attribution per software project/service with optimization recommendations |

**Tracked Metrics:**
- CPU utilization per server/VM
- Memory consumption and storage I/O
- Network bandwidth energy cost
- Cloud region carbon intensity
- Container/pod-level carbon attribution

---

### STK-004 — Lab Operators

| Attribute | Detail |
|-----------|--------|
| **Description** | Academic or research lab managers overseeing physical lab environments |
| **Examples** | University lab supervisors, research facility managers, testing center operators |
| **Primary Goals** | Track and report carbon footprint of physical lab operations |
| **System Interactions** | Lab Carbon Module within the Enterprise Web Portal |
| **Key Needs** | Equipment energy monitoring, HVAC tracking, peer project comparison |
| **Pain Points** | Manual energy logging, no standardized lab carbon metric |
| **Success Criteria** | Accurate lab-level carbon inventory with peer benchmarking |

---

### STK-005 — External Environmental Organizations

| Attribute | Detail |
|-----------|--------|
| **Description** | NGOs, environmental agencies, and green certification bodies |
| **Examples** | WWF, CDP (Carbon Disclosure Project), Green-e, local environmental agencies |
| **Primary Goals** | Validate environmental claims and promote transparent carbon reporting |
| **System Interactions** | API data feeds and public carbon registry exports |
| **Key Needs** | Standardized emission factor databases, audit trails, data export |
| **Pain Points** | Inconsistent reporting standards, lack of third-party verifiability |
| **Success Criteria** | Platform outputs align with GHG Protocol and ISO 14064 standards |

---

### STK-006 — Regulatory Bodies

| Attribute | Detail |
|-----------|--------|
| **Description** | Government agencies enforcing environmental laws and carbon regulations |
| **Examples** | EPA (US), CPCB (India), EU Environment Agency |
| **Primary Goals** | Ensure enterprises comply with national/international carbon reporting mandates |
| **System Interactions** | Compliance report exports and regulatory data submissions |
| **Key Needs** | Standardized reporting formats, audit-ready documentation, data integrity |
| **Pain Points** | Inconsistent private sector reporting, lack of verifiable data sources |
| **Success Criteria** | Platform-generated reports meet all current regulatory requirements |

---

### STK-007 — Carbon Credit Marketplaces

| Attribute | Detail |
|-----------|--------|
| **Description** | Organizations operating carbon credit trading and offset markets |
| **Examples** | Verra, Gold Standard, Climate Action Reserve |
| **Primary Goals** | Provide accurate carbon pricing data and verify offset transactions |
| **System Interactions** | Real-time API integration for carbon credit pricing data |
| **Key Needs** | Accurate emission quantification for offset calculation, market price feeds |
| **Success Criteria** | Platform financial correlation module uses live, verified carbon pricing |

---

### STK-008 — Cloud Service Providers

| Attribute | Detail |
|-----------|--------|
| **Description** | Cloud infrastructure providers hosting the platform |
| **Examples** | AWS, Google Cloud Platform, Microsoft Azure |
| **Primary Goals** | Provide reliable, scalable hosting infrastructure |
| **System Interactions** | Infrastructure layer — not a system user |
| **Key Needs** | Clear SLA requirements, scalability specifications |
| **Success Criteria** | Platform maintains 99.9% uptime SLA |

---

### STK-009 — Project Development Team

| Attribute | Detail |
|-----------|--------|
| **Description** | Engineers, designers, and managers building the platform |
| **Key Needs** | Clear requirements, approved architecture, well-defined scope |
| **Success Criteria** | Deliver all phases on schedule with full requirement coverage |

---

## 4. Stakeholder Influence-Interest Matrix

```
HIGH INTEREST
    │
    │  STK-005            STK-001  STK-002
    │  STK-004            STK-003  STK-009
    │                     STK-006
    │
    │  STK-007            STK-008
    │
LOW INTEREST
    └──────────────────────────────────────
       LOW INFLUENCE         HIGH INFLUENCE
```

| Quadrant | Stakeholders | Strategy |
|----------|-------------|----------|
| **Manage Closely** (High Influence, High Interest) | STK-001, STK-002, STK-003, STK-006, STK-009 | Regular engagement, detailed requirement sessions |
| **Keep Satisfied** (High Influence, Low Interest) | STK-008 | Meet SLA commitments, periodic updates |
| **Keep Informed** (Low Influence, High Interest) | STK-004, STK-005, STK-007 | Documentation access, periodic demos |
| **Monitor** (Low Influence, Low Interest) | — | Minimal engagement |

---

## 5. System Boundary Definition

### 5.1 In-Scope System Boundaries

The platform **includes** the following within its system boundary:

✅ Personal carbon tracking via mobile application  
✅ Enterprise carbon monitoring via web portal  
✅ IT infrastructure carbon attribution module  
✅ Lab operations carbon tracking module  
✅ AI-powered recommendation and forecasting engine  
✅ What-if scenario simulation tools  
✅ Financial cost correlation (carbon-to-money)  
✅ Real-time alerting and notification system  
✅ Regulatory compliance report generation  
✅ Role-Based Access Control (RBAC) & authentication  
✅ Carbon scope classification (Scopes 1, 2, 3)  

### 5.2 Out-of-Scope System Boundaries

The platform **excludes** the following from its initial scope:

❌ Direct carbon credit trading or marketplace transactions  
❌ Physical IoT sensor hardware procurement or installation  
❌ Third-party auditing or carbon offset certification  
❌ Financial advisory or investment services  
❌ Legal compliance guidance (platform provides data only)  

### 5.3 External System Interfaces

| External System | Interface Type | Data Exchanged | Direction |
|----------------|----------------|----------------|-----------|
| Carbon Credit Market APIs | REST API | Carbon pricing data | Inbound |
| GHG Emission Factor Databases | REST API | Emission coefficients | Inbound |
| IoT Sensor Gateways (optional) | MQTT | Real-time energy readings | Inbound |
| Cloud Provider APIs | SDK | Server resource metrics | Inbound |
| Email/SMS Gateway | REST API | Alerts & notifications | Outbound |
| Regulatory Reporting Portals | File Export | CSV/PDF compliance reports | Outbound |

---

## 6. Communication Plan

| Stakeholder | Communication Type | Frequency | Channel |
|------------|-------------------|-----------|---------|
| Individual Users | User research sessions, beta testing | Monthly | App surveys, interviews |
| Enterprise Admins | Requirement workshops, UAT | Weekly (Phase 1) | Video calls, documentation |
| IT Infrastructure Teams | Technical review sessions | Bi-weekly | Slack/Teams, documentation |
| Environmental Organizations | Standards alignment review | Per phase | Email, reports |
| Regulatory Bodies | Compliance review | Per release | Formal documentation |

---

## 7. Revision History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2026-08-16 | Project Team | Initial document — approved & frozen |

---

*This document is part of the Phase 1 Requirements Package. All stakeholder definitions are frozen pending Phase 2 architecture design.*
