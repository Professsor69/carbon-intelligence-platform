# Supabase Database Integration Guide

This guide details how the **Carbon Intelligence Platform** integrates with **Supabase** for multi-tenant data storage, PostgreSQL relational schema, Row Level Security (RLS), and sample demonstration datasets.

---

## 1. Quick Setup (In 3 Minutes)

### Step 1: Create a Free Supabase Project
1. Go to [https://supabase.com](https://supabase.com) and log in.
2. Click **New Project**, choose your organization, name it `carbon-intelligence`, and set a strong database password.
3. Select your region (e.g. EU West or US East).

---

### Step 2: Run the Database Schema & Migrations
1. In the Supabase Dashboard, click on **SQL Editor** in the left sidebar.
2. Click **New query**.
3. Open [`supabase/schema.sql`](file:///c:/Users/Kush/Desktop/Kushagra%20desktop/Projects/Carbon%20Intelligence%20Platform/supabase/schema.sql) from this repository, copy the entire contents, paste it into the SQL Editor, and click **Run**.
   - This creates all 10 core tables:
     - `organizations` (Multi-tenant root)
     - `profiles` (Tenant members & role permissions: Admin, Sustainability Manager, Auditor, Viewer, Member)
     - `emission_factors` (GHG Protocol, DEFRA 2024, IPCC standard library)
     - `activity_sources` (Meters, Facilities, Fleets with MWh/therms/L trackers)
     - `emissions_records` (Full Scopes 1, 2, and 3 activity ledger)
     - `carbon_targets` (SBTi 1.5°C targets, baseline year, forecast goals)
     - `scenarios` (Decarbonisation initiatives, Capex, Opex savings, Marginal Abatement Cost)
     - `compliance_reports` (Audit-ready ESG reports: Annual, Quarterly, Custom)
     - `ai_insights` (Hotspot detection, anomaly alerts, energy savings)
   - Enables **Row Level Security (RLS)** policies ensuring strict tenant data isolation.

---

### Step 3: Seed the Demonstration Dataset
1. In the Supabase **SQL Editor**, open another **New query**.
2. Open [`supabase/seed.sql`](file:///c:/Users/Kush/Desktop/Kushagra%20desktop/Projects/Carbon%20Intelligence%20Platform/supabase/seed.sql), paste its contents, and click **Run**.
   - This seeds the complete **Acme Corporation** dataset matching the Figma design specifications:
     - Organization: **Acme Corporation**
     - Primary Admin: **Sarah Chen**
     - Team members: **David Miller**, **Elena Rostova**, **Marcus Vance**, **Priya Patel**
     - 7 Active Emission Sources (HQ Building Meter E-101, Plant A Boiler, Fleet Diesel, Data Center East, London Office, Air Freight, Flights)
     - 10 Verified/Pending emission records
     - SBTi Target: 2019 baseline (13,980 tCO₂e) → 2030 target (8,108 tCO₂e, -42.0%)
     - 4 Decarbonisation scenarios (-5,900 tCO₂e total abatement potential)
     - 3 Published/Draft compliance reports

---

## 2. Environment Variables Configuration

Copy your Supabase Project URL and API keys from **Project Settings > API**:

### Backend (`backend/.env`):
```env
SUPABASE_URL=https://<your-project-id>.supabase.co
SUPABASE_ANON_KEY=<your-anon-key>
SUPABASE_SERVICE_ROLE_KEY=<your-service-role-key>
DATABASE_URL=postgresql://postgres:<your-db-password>@db.<your-project-id>.supabase.co:5432/postgres
```

### Frontend (`frontend/.env` or build arguments):
```env
SUPABASE_URL=https://<your-project-id>.supabase.co
SUPABASE_ANON_KEY=<your-anon-key>
```

---

## 3. Empty State vs. Sample Dataset Architecture

As requested:
- **Clean Empty State by Default**: When a new user logs into the application, all carbon metrics start completely empty:
  - `0.00 tCO₂e` Total Emissions
  - `0 Active Sources`
  - Clean trajectory chart with no synthetic points
  - Empty decarbonisation waterfall chart
  - `0 Records` logged
- **1-Click Sample Dataset Loader**:
  - A quick-toggle pill in the top navigation bar (`Load Sample Dataset`) and within empty views allows anyone to instantly preview the Acme Corp demonstration data or return to the clean empty state with one click.
