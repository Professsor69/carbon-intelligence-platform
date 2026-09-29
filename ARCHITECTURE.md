# Carbon Intelligence Platform — Architecture

## 1. System Topology Overview

```
                      +---------------------------------------+
                      |       Flutter Client Application      |
                      |   (Web / Desktop / Tablet / Mobile)   |
                      +---------------------------------------+
                                          |
                                          | HTTPS / REST (JWT Bearer)
                                          v
                      +---------------------------------------+
                      |         FastAPI Backend Core          |
                      | (Pydantic v2 / SQLAlchemy / Security) |
                      +---------------------------------------+
                             |                         |
              SQLAlchemy ORM |                         | Auth Verification /
                             v                         | JWKS Token Hooks
                      +---------------------------------------+
                      |     PostgreSQL Database (Supabase)    |
                      |   (Users, Profiles, Orgs, Workspaces) |
                      +---------------------------------------+
```

## 2. Flutter Architecture (Feature-First)

```
lib/
├── app/
│   ├── app.dart                   # Root MaterialApp with theme & router
│   ├── routes.dart                # GoRouter route declarations & guards
│   └── observers.dart             # Navigation & lifecycle logging
├── core/
│   ├── api/
│   │   ├── api_client.dart        # Dio configuration & interceptors
│   │   ├── api_endpoints.dart     # Centralized backend URL mappings
│   │   └── api_exceptions.dart    # Structured API exception handling
│   ├── storage/
│   │   └── secure_storage.dart    # Token storage abstraction
│   ├── theme/
│   │   ├── colors.dart            # Primary forest green, neutrals, semantic
│   │   ├── typography.dart        # Inter font hierarchy & weights
│   │   ├── spacing.dart           # Standard 4/8pt spacing constants
│   │   └── app_theme.dart         # ThemeData builder with light/dark tokens
│   └── utils/
│       ├── responsive.dart        # Breakpoint definitions & screen helpers
│       └── validators.dart        # Email, password, domain validation
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── auth_api.dart      # Remote authentication endpoints
│   │   │   └── auth_repository.dart
│   │   ├── models/
│   │   │   ├── user_model.dart
│   │   │   ├── auth_tokens.dart
│   │   │   └── registration_requests.dart
│   │   ├── presentation/
│   │   │   ├── controllers/       # Riverpod Auth State Notifiers
│   │   │   ├── pages/
│   │   │   │   ├── login_page.dart
│   │   │   │   ├── personal_signup_page.dart
│   │   │   │   ├── enterprise_signup_page.dart
│   │   │   │   └── forgot_password_page.dart
│   │   │   └── widgets/
│   │   │       ├── auth_branding_panel.dart
│   │   │       ├── account_type_switch.dart
│   │   │       └── social_auth_button.dart
│   ├── personal/
│   │   ├── data/
│   │   │   └── personal_api.dart              # Dio endpoints for activities & emissions
│   │   ├── models/
│   │   │   ├── activity_model.dart            # PersonalActivity, ActivityCreate, ActivityUpdate
│   │   │   └── carbon_models.dart             # CarbonToday, CarbonHistory, CarbonBreakdown, EmissionFactor
│   │   ├── providers/
│   │   │   └── personal_dashboard_controller.dart # Riverpod state notifier for dashboard & CRUD
│   │   └── presentation/
│   │       ├── pages/
│   │       │   └── personal_dashboard_page.dart   # Responsive personal dashboard view
│   │       └── widgets/
│   │           ├── kpi_summary_cards.dart         # 4-card metric overview
│   │           ├── historical_chart_card.dart     # Canvas trend chart (7D/30D)
│   │           ├── carbon_breakdown_card.dart     # Proportional category breakdown
│   │           ├── activity_history_card.dart     # Ledger with edit/delete triggers
│   │           └── add_activity_dialog.dart       # Responsive modal for Transport & Electricity
│   └── enterprise/
│       └── presentation/pages/enterprise_dashboard_page.dart
└── shared/
    └── widgets/
        ├── ci_button.dart
        ├── ci_text_field.dart
        ├── ci_toggle.dart
        ├── ci_card.dart
        ├── ci_auth_layout.dart
        └── ci_responsive_container.dart
```

## 3. FastAPI Backend Architecture

```
backend/
├── app/
│   ├── core/
│   │   ├── config.py              # pydantic_settings environment management
│   │   ├── database.py            # SQLAlchemy async/sync engine & sessionmaker
│   │   ├── security.py            # Password hashing (argon2/bcrypt) & JWT handling
│   │   └── exceptions.py          # HTTP exception handlers
│   ├── models/
│   │   ├── base.py                # Base declarative model with UUID & timestamps
│   │   ├── user.py                # User entity
│   │   ├── personal_profile.py    # Personal profile entity
│   │   ├── organization.py        # Enterprise organization & membership
│   │   ├── workspace.py           # Organization workspaces & invitations
│   │   ├── emission_factor.py     # EmissionFactor table (DEFRA/EPA/IEA factors)
│   │   └── personal_activity.py   # PersonalActivity log table
│   ├── schemas/
│   │   ├── auth.py                # Login, Register, Tokens, Reset schemas
│   │   ├── user.py                # User & profile responses
│   │   ├── organization.py        # Org, workspace, member schemas
│   │   └── personal.py            # Activity, breakdown, historical schemas
│   ├── repositories/
│   │   ├── user_repository.py
│   │   └── org_repository.py
│   ├── services/
│   │   ├── auth_service.py        # Business logic for login/registration
│   │   ├── org_service.py         # Multi-tenant scoping & invite logic
│   │   └── personal_service.py    # Authoritative carbon emission calculations & queries
│   └── api/
│       ├── deps.py                # get_db, get_current_user, role_checker
│       └── v1/
│           ├── router.py          # Master v1 aggregator
│           ├── auth.py            # Auth endpoints
│           ├── users.py           # User endpoints
│           ├── organizations.py   # Organization & workspace endpoints
│           └── personal.py        # Personal activities & carbon metrics endpoints
├── alembic/                       # Database migration scripts
├── main.py                        # FastAPI entrypoint, CORS, exception handlers
├── requirements.txt
└── Dockerfile
```

## 4. Database Architecture & Multi-Tenancy

### Entity Relationship Model
- **`users`**: Unique email, hashed password, Supabase auth UUID, active status, system timestamps.
- **`personal_profiles`**: 1-to-1 with `users`. First/last name, country, city, occupation, sustainability goals.
- **`organizations`**: Enterprise tenant. Name, slug, website, industry, size, tier, settings.
- **`organization_members`**: Link between `users` and `organizations`.
- **`workspaces`**: Logical sites/facilities/divisions within an organization.
- **`invitations`**: Pending enterprise invitations with role, token, expiry.
- **`emission_factors`**: Standardized carbon emission factors per activity type and unit (e.g. car: 0.171 kg CO₂e/km, electricity: 0.385 kg CO₂e/kWh). Indexed on category and activity_type.
- **`personal_activities`**: Individual user carbon emission ledger entries.
  - Foreign key: `user_id` -> `users.id`, `emission_factor_id` -> `emission_factors.id`.
  - Attributes: `activity_date`, `category`, `activity_type`, `amount`, `unit`, `calculated_emissions_kg`, `metadata` (JSONB).
  - Composite indexes: `(user_id, activity_date)`, `user_id`, `activity_date`.

## 5. Calculation Architecture

- **Authoritative Backend**: `emissions = amount × emission_factor`. Calculated in `personal_service.py`. Flutter never computes or sends emissions.
- **Emission Factor Resolution**: Looked up from active `emission_factors` database records matching category + activity_type.
- **Extensible Schema**: Designed for future categories (diet, home heating, air travel) via database-driven factors without system rewrites.

## 6. Security & Authorization

- **Zero-Trust Frontend**: Client does not declare user role or privileges; role is strictly derived from verified session tokens in DB.
- **Ownership Verification**: All `/api/v1/personal/*` endpoints strictly bind `user_id` to `current_user.id`. Cross-user access is impossible.
- **Cryptographic Security**: Passwords hashed with Bcrypt/Argon2. JWTs signed with HMAC-SHA256 or asymmetric keys with configurable expiry.
- **CORS & Headers**: Strict CORS origin whitelisting; security headers on all FastAPI responses.
- **Environment Isolation**: No credentials in code repository; `.env` validation via Pydantic settings.
