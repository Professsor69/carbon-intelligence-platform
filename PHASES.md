# Carbon Intelligence Platform — Implementation Phases

## Phase 1: Foundation & Identity (Current Scope)
- [x] Documentation & architectural guardrails (`PRD.md`, `ARCHITECTURE.md`, `RULES.md`, `PHASES.md`, `DESIGN.md`, `MEMORY.md`).
- [x] Backend foundation: FastAPI structure, SQLAlchemy models (`User`, `PersonalProfile`, `Organization`, `OrganizationMember`, `Workspace`, `Invitation`), Alembic setup, Pydantic schemas.
- [x] Authentication API: registration (personal & enterprise), password hashing, JWT login, token refresh, `/me` profile introspection.
- [x] Flutter enterprise design system: typography, deep forest green palette, reusable widgets (`CIButton`, `CITextField`, `CIToggle`, `CICard`, `CIAuthLayout`).
- [x] Authentication UI:
  - Responsive split login page matching reference image (left deep forest branding + right crisp white form).
  - Personal 2-step onboarding flow.
  - Enterprise 4-step onboarding flow.
  - Forgot password & reset flow.
  - Google OAuth trigger architecture.
- [x] Frontend-Backend integration: Dio HTTP client, secure token storage, Riverpod auth state notifier, GoRouter navigation guards.
- [x] Post-login landing shells (Personal & Enterprise).

## Phase 2: Personal Carbon Intelligence (Active — User Story 1 Complete)
- [x] **User Story 1: Tracking Personal Carbon Emissions (End-to-End)**:
  - [x] Database: `emission_factors` table with DEFRA/EPA/IEA factors & `personal_activities` table with composite indexes.
  - [x] Backend: Authoritative calculation service (`personal_service.py`) for Transportation & Electricity.
  - [x] API Routes: `/api/v1/personal/activities` (CRUD), `/carbon/today`, `/carbon/history` (7D/30D), `/carbon/breakdown`, `/emission-factors`.
  - [x] Flutter Models & Data Layer: `PersonalApi`, `PersonalActivity`, `CarbonToday`, `CarbonHistory`, `CarbonBreakdown`.
  - [x] Personal Dashboard UI (Figma Aligned):
    - [x] Today's total carbon footprint + 7-day avg + MTD + reduction KPI cards.
    - [x] Interactive historical carbon line/area chart (7-day / 30-day toggle).
    - [x] Category breakdown stacked bar with percentage contributions.
    - [x] Activity ledger with edit modal and confirmation-protected delete.
    - [x] Add/Edit Activity modal supporting Transportation modes (Car, Motorcycle, Bus, Train, Metro, Bicycle, Walking) and Electricity (kWh).
    - [x] Zero mock data: 100% database-persisted values.
  - [x] Responsive layout across Desktop (1440x900), Tablet (1024x768, 768x1024), and Mobile (390x844).
  - [x] Security: Zero-trust tenant isolation preventing cross-user activity access.
- [ ] Personal carbon budget goal-setting & streak tracking.
- [ ] Personalized decarbonization action cards.
- [ ] Predictive footprint projections based on recurring habits.

## Phase 3: Enterprise Accounting & Scopes (Future)
- Scope 1 direct combustion tracking (facilities, fleet).
- Scope 2 indirect energy tracking (location-based and market-based grid factors).
- Scope 3 value chain tracking (15 GHG Protocol categories).
- Multi-facility / site workspace scoping.

## Phase 4: Hotspots, Forecasting & Scenarios (Future)
- Anomaly detection on telemetry and utility bills.
- Scenario sandbox (e.g. 50% solar transition, EV fleet conversion).
- Historical trends and marginal abatement cost curve (MACC).

## Phase 5: AI Recommendations & Decarbonization Pathways (Future)
- LLM-assisted ESG policy review.
- Automated vendor sustainability recommendations.
- Science-Based Targets initiative (SBTi) trajectory auditor.

## Phase 6: Compliance Reporting & Integration (Future)
- Automated report exports for GHG Protocol, CSRD / ESRS, SEC ESG, CDP.
- ERP & utility provider webhooks (SAP, Oracle, utility smart meters).

## Phase 7: Production Hardening & Global Scale (Future)
- Multi-region database replication, Redis caching tier, rate limiting, and pentesting.
