# Carbon Intelligence Platform — Product Requirement Document (PRD)

## 1. Product Vision
Carbon Intelligence is an enterprise-grade and personal carbon accounting, reduction, and intelligence platform. It bridges individual action with enterprise-level compliance, emissions auditing (Scope 1, Scope 2, Scope 3), predictive modeling, and AI-powered decarbonization pathways.

## 2. Target Users & Archetypes

### A. Personal Users
- **Eco-conscious Consumers & Individuals**: Track personal footprint (travel, home energy, consumption, food), set personal carbon budgets, test what-if scenarios, and achieve net-zero lifestyle targets.
- **Enterprise Employees**: Engage in workplace sustainability challenges, log commute emissions, and view team sustainability scores.

### B. Enterprise Users
- **Chief Sustainability Officers (CSO) & ESG Leads**: Oversee corporate emissions, carbon accounting across scopes 1, 2, 3, audit compliance, target-setting (SBTi), and ESG board reporting.
- **Sustainability Managers / Carbon Accountants**: Day-to-day data entry, activity logs, supplier engagement, emission factor mapping, anomaly resolution.
- **Operations & Facility Managers**: Site-specific resource management, facility energy audit, hotspot identification.
- **Auditors & Assurance Partners**: Read-only, immutable verifiable audit logs and methodology tracking.

## 3. Scope of Platforms

### Personal Platform (Future / Foundation Now)
- Tracking & breakdown (Electricity, Transport, Food, Shopping)
- Goal setting & reduction roadmaps
- Predictive footprint forecasting & what-if simulator
- Recommendations & action checklists

### Enterprise Platform (Future / Foundation Now)
- Multi-organization & multi-workspace hierarchy
- Scope 1 (Direct emissions: combustion, fleet, fugitive)
- Scope 2 (Indirect emissions: purchased electricity, steam, cooling)
- Scope 3 (Value chain: upstream supply chain, business travel, logistics)
- Departmental & site breakdown
- Emission hotspots detection & alerts
- Science-based target tracking & scenario forecasting
- Audit-ready reporting (GHG Protocol, CSRD, SEC, CDP)

## 4. Current Scope (Phase 1 Target)
1. Robust multi-tenant authentication architecture (Personal vs. Enterprise).
2. Account onboarding flows:
   - Personal onboarding (2-step: credentials, profile & sustainability goals).
   - Enterprise onboarding (4-step: credentials, organization profile, carbon goals, workspace setup).
3. Secure JWT session management with Supabase Auth integration + FastAPI backend.
4. Relational data modeling (PostgreSQL / Supabase) with clean migration path via Alembic.
5. High-fidelity responsive Flutter web/desktop/mobile client matching the reference enterprise visual language.
6. Unified user entity without account duplication.
7. Role-based access control (RBAC): `ADMIN`, `SUSTAINABILITY_MANAGER`, `ANALYST`, `VIEWER`.
8. Secure communication layer (Dio + interceptors) with error boundary and routing.

## 5. User Story 1 — Tracking Personal Carbon Emissions (Completed)
- **Goal**: Enable environmentally conscious individuals to track daily transportation and household electricity emissions with authoritative backend emission calculations and visual intelligence.
- **Implemented Scope**:
  - **Authoritative Calculations**: `emissions = amount × emission_factor` computed strictly by FastAPI backend based on database-driven `emission_factors` table (DEFRA/EPA/IEA factors).
  - **Supported Activities**:
    - Transportation: Car (gasoline/diesel/EV), Motorcycle, Bus, Train, Metro, Bicycle (zero carbon), Walking (zero carbon) (km).
    - Electricity: Household electricity consumption (kWh).
  - **Personal Dashboard UI (Figma Aligned)**:
    - 4 Key Metric KPIs: Today's Emissions (kg CO₂e), 7-Day Average, Month-to-Date, Reduction Target status.
    - Historical Canvas Chart: 7-Day and 30-Day emission trend line/area chart with hover interaction and summary stats.
    - Category Breakdown: Proportional stacked breakdown bar, percentage share, and total emissions.
    - Activity Ledger: Chronological activity list with category badges, amounts, computed emissions, edit, and confirmation-protected deletion.
    - Add/Edit Activity Modal: Responsive dialog with category switching, real-time estimate preview, and input validation.
  - **Security & Tenancy**: Authenticated session mapping directly to user activities; strict multi-user data isolation.
  - **Responsive Layout**: Validated across Desktop (1440x900), Laptop (1280x800), Tablet (1024x768, 768x1024), and Mobile (390x844, 430x932).

## 6. Success Criteria
- Pixel-perfect alignment with the enterprise green/white split design system on desktop.
- Flawless responsiveness across Mobile (390-430px), Tablet (768-1024px), Laptop/Desktop (1280-1440px+).
- Zero mock/fake auth or data bypass: real FastAPI endpoints, typed schemas, validation, hashed passwords, JWT issuance.
- Strict security boundaries: frontend does not dictate roles, organization tenancy, or emission factors.
