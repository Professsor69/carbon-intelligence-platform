# Carbon Intelligence Platform — Project Memory & Technical Log

## Status: Phase 2 — Personal Carbon Intelligence (User Story 1 Complete)
- **Completed Milestone**: User Story 1 — Tracking Personal Carbon Emissions
- **Primary Visual Reference**: Figma Design System (`https://www.figma.com/design/8HsukjdtiTRpvf47Ei0Ufv/Carbon-Platform`) with Forest Green `#1B3826` tokens.
- **Core Technology Decisions**:
  - Flutter frontend with Riverpod, GoRouter, Dio, and responsive breakpoint design.
  - Python FastAPI backend with Pydantic v2, SQLAlchemy ORM, Alembic migrations, Bcrypt password hashing, and JWT tokens.
  - Database-driven emission calculation architecture (`emission_factors` table with DEFRA/EPA/IEA factors).
  - PostgreSQL / Supabase schema for activities, emission factors, and user data isolation.

## Completed Tasks
- [x] Initialized core documentation: `PRD.md`, `ARCHITECTURE.md`, `RULES.md`, `PHASES.md`, `DESIGN.md`, `MEMORY.md`.
- [x] Verified environment runtimes: Flutter 3.41.6, Dart 3.11.4, Python 3.14.3.
- [x] Implemented FastAPI backend application with modular architecture (`core`, `models`, `schemas`, `services`, `api/v1`).
- [x] Implemented database layer with SQLAlchemy models and Alembic migrations:
  - `f30f99ed1590_initial_schema.py`: Base users, profiles, organizations.
  - `4d2eeda98b7c_add_emission_factors_and_activities.py`: `emission_factors` and `personal_activities`.
- [x] Implemented backend test suite with Pytest covering all auth, RBAC routes, and personal carbon calculations with tenant isolation (100% passing: 7/7 tests).
- [x] Built Flutter design system matching reference image and Figma specs (`CIColors`, `CITypography`, `CISpacing`, `CITheme`, `CIAuthLayout`, `CIButton`, `CITextField`, `CIToggle`, `CICard`).
- [x] Implemented authentication UI (`LoginPage`, `PersonalSignupPage`, `EnterpriseSignupPage`, `ForgotPasswordPage`).
- [x] Implemented User Story 1: Tracking Personal Carbon Emissions:
  - [x] Backend `personal_service.py` with authoritative formula `emissions = amount × factor`.
  - [x] Endpoints for activities CRUD, `/carbon/today`, `/carbon/history` (7D/30D), `/carbon/breakdown`, `/emission-factors`.
  - [x] Flutter data layer: `personal_api.dart`, `activity_model.dart`, `carbon_models.dart`.
  - [x] Riverpod controller: `personal_dashboard_controller.dart`.
  - [x] Personal Dashboard components: `KPISummaryCards`, `HistoricalChartCard` (canvas line/area with hover), `CarbonBreakdownCard` (proportional bar), `ActivityHistoryCard` (ledger with edit & confirmation delete), and `AddActivityDialog` (supports Car, Motorcycle, Bus, Train, Metro, Bicycle, Walking, and Electricity).
  - [x] Responsive layout with zero overflow verified across 1440x900, 1024x768, 768x1024, and 390x844.
  - [x] Full automated test suite passes: 8/8 Flutter tests and 7/7 Pytest tests.

## Current State
Phase 2 / User Story 1 (Tracking Personal Carbon Emissions) is completely built end-to-end, validated, and operational. Ready for subsequent personal features (carbon goals, predictive footprint, recommendations) or enterprise scopes.

