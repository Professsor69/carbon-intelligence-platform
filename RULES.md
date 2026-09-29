# Carbon Intelligence Platform — Development Rules & Guardrails

## 1. General Engineering Principles
- **No Mocking or Hardcoding**: Never write dummy successful logins, hardcoded user credentials, or fake responses. All auth operations must touch the live API endpoints or return clear, graceful validation errors.
- **Fail Fast & Explicitly**: Validate all inputs at the boundary using Pydantic on FastAPI and strong validators on Flutter.
- **Preserve Documentation Integrity**: Update the 6 core markdown documents (`PRD.md`, `ARCHITECTURE.md`, `RULES.md`, `PHASES.md`, `DESIGN.md`, `MEMORY.md`) whenever architectural invariants shift.

## 2. Frontend (Flutter) Rules
- **Pixel Restraint**: Strictly mirror the reference enterprise visual language. No colorful rainbows, no cartoonish gradients, no oversized cards, and no excessive border radiuses (keep to 6px-8px).
- **Responsive Layout**: Never use hardcoded screen widths (e.g. `width: 1440`). Always wrap responsive views with `LayoutBuilder` / `MediaQuery` or helper breakpoints. Mobile screens must NEVER overflow horizontally.
- **State Separation**: State belongs in Riverpod Notifiers/Providers, never embedded directly in giant StatefulWidget state trees.
- **Safe Tokens**: Tokens and keys must be handled in secure storage, never printed to console in production or hardcoded in dart files.
- **Clickable Links**: Follow workspace guidelines for symbols and file links.

## 3. Backend (FastAPI) Rules
- **Layer Separation**:
  - Route handlers (`api/v1/`) ONLY handle HTTP request parsing, dependency injection, and status codes.
  - Services (`services/`) orchestrate business logic and transactions.
  - Repositories (`repositories/`) or ORM queries handle database operations.
  - Models (`models/`) define the persistent schema.
  - Schemas (`schemas/`) validate incoming payloads and format outgoing responses.
- **Zero-Trust Roles & Tenancy**: The backend validates user roles and data ownership through database lookups on the authenticated user ID. The client never supplies its own role or acts on behalf of another user ID.
- **Authoritative Carbon Calculations**: Flutter must NEVER calculate or hardcode carbon emissions or emission factors. Calculations (`amount × emission_factor`) are strictly executed on the backend within `personal_service.py` using authoritative factors seeded from DEFRA/EPA/IEA.
- **Emission Factor Database System**: All emission factors reside in the `emission_factors` table with source, region, unit, and validity dates to allow multi-regional and future temporal updates without code refactoring.
- **Database Migrations**: Always use Alembic migrations for database schema changes.

## 4. Git & Secrets Rules
- `.env` files must NEVER be committed to Git.
- Always provide a comprehensive, documented `.env.example`.
- Supabase service role keys must only live on the backend, never in the Flutter client.
