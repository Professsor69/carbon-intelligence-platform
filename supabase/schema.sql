-- =============================================================================
-- CARBON INTELLIGENCE PLATFORM — SUPABASE POSTGRESQL SCHEMA
-- =============================================================================
-- Complete PostgreSQL schema for Supabase:
-- - Multi-tenant isolation (Organizations & Members)
-- - Activity Sources & Meter Readings
-- - GHG Protocol Emissions Log (Scopes 1, 2, 3)
-- - Emission Factors Library (IPCC, DEFRA, US EPA)
-- - SBTi Carbon Reduction Targets & Baselines
-- - Decarbonisation Scenarios & Marginal Abatement Cost (MACC)
-- - Automated ESG / Compliance Reports (GRI, CSRD, GHG Protocol)
-- - Supabase Row Level Security (RLS) policies for complete tenant security
-- =============================================================================

-- 1. EXTENSIONS
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =============================================================================
-- 2. ORGANIZATIONS (Multi-Tenant Root)
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.organizations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    slug TEXT UNIQUE,
    industry TEXT,
    country TEXT DEFAULT 'United States',
    reporting_currency TEXT DEFAULT 'USD',
    reporting_year_start DATE DEFAULT '2025-01-01',
    reporting_boundaries TEXT DEFAULT 'Operational Control', -- Operational Control, Financial Control, Equity Share
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- 3. ORGANIZATION PROFILES / MEMBERS
--    Links directly to Supabase auth.users
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    organization_id UUID REFERENCES public.organizations(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL,
    email TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'Viewer' CHECK (role IN ('Admin', 'Sustainability Manager', 'Auditor', 'Member', 'Viewer')),
    status TEXT NOT NULL DEFAULT 'Active' CHECK (status IN ('Active', 'Invited', 'Suspended')),
    avatar_url TEXT,
    last_active TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Index profiles for tenant lookups
CREATE INDEX IF NOT EXISTS idx_profiles_org ON public.profiles(organization_id);

-- =============================================================================
-- 4. EMISSION FACTORS LIBRARY
--    Standard emission factors (DEFRA, EPA, IPCC, eGRID)
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.emission_factors (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    category TEXT NOT NULL, -- Electricity, Natural Gas, Diesel, Flight, Freight, Waste
    scope TEXT NOT NULL CHECK (scope IN ('Scope 1', 'Scope 2', 'Scope 3')),
    factor_value NUMERIC(12, 6) NOT NULL, -- e.g. 0.412 kg CO2e per kWh
    unit TEXT NOT NULL, -- kWh, litre, therm, passenger-km, tonne-km
    region TEXT NOT NULL DEFAULT 'Global', -- Global, UK (DEFRA), US (eGRID), EU
    source_database TEXT DEFAULT 'GHG Protocol / DEFRA 2024',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- 5. ACTIVITY SOURCES (Meters, Facilities, Fleets)
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.activity_sources (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id UUID NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    facility TEXT NOT NULL,
    source_type TEXT NOT NULL, -- Electricity, Natural Gas, Fleet Diesel, District Heating, etc.
    scope TEXT NOT NULL CHECK (scope IN ('Scope 1', 'Scope 2', 'Scope 3')),
    meter_id TEXT,
    meter_type TEXT DEFAULT 'Smart Meter', -- Smart Meter, Invoice Import, IoT Sub-meter, Manual
    status TEXT NOT NULL DEFAULT 'Active' CHECK (status IN ('Active', 'Offline', 'Auditing', 'Decommissioned')),
    current_period_usage NUMERIC(14, 2) DEFAULT 0.00,
    unit TEXT NOT NULL, -- MWh, therms, L, miles
    current_emissions_tco2e NUMERIC(12, 2) DEFAULT 0.00,
    emission_factor_id UUID REFERENCES public.emission_factors(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_activity_sources_org ON public.activity_sources(organization_id);

-- =============================================================================
-- 6. EMISSIONS ACTIVITY LOG (Primary Transaction Table)
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.emissions_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id UUID NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    source_id UUID REFERENCES public.activity_sources(id) ON DELETE SET NULL,
    activity_date DATE NOT NULL,
    source_name TEXT NOT NULL,
    category TEXT NOT NULL,
    scope TEXT NOT NULL CHECK (scope IN ('Scope 1', 'Scope 2', 'Scope 3')),
    activity_amount NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    activity_unit TEXT NOT NULL,
    emissions_tco2e NUMERIC(12, 2) NOT NULL,
    status TEXT NOT NULL DEFAULT 'Verified' CHECK (status IN ('Verified', 'Pending', 'Unverified', 'Rejected')),
    data_provider TEXT DEFAULT 'Manual Log', -- Smart Meter API, Xero CSV, Manual
    verified_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_emissions_org_date ON public.emissions_records(organization_id, activity_date);
CREATE INDEX IF NOT EXISTS idx_emissions_scope ON public.emissions_records(organization_id, scope);

-- =============================================================================
-- 7. CARBON TARGETS (SBTi / Net Zero Goals)
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.carbon_targets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id UUID NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    framework TEXT NOT NULL DEFAULT 'SBTi 1.5°C Aligned',
    scope_coverage TEXT NOT NULL DEFAULT 'Scope 1 + Scope 2 (Market-based)',
    baseline_year INTEGER NOT NULL DEFAULT 2019,
    baseline_emissions_tco2e NUMERIC(12, 2) NOT NULL,
    target_year INTEGER NOT NULL DEFAULT 2030,
    target_emissions_tco2e NUMERIC(12, 2) NOT NULL,
    target_reduction_pct NUMERIC(5, 2) NOT NULL,
    current_year_emissions_tco2e NUMERIC(12, 2) DEFAULT 0.00,
    status TEXT NOT NULL DEFAULT 'On Track' CHECK (status IN ('On Track', 'Off Track', 'Achieved', 'At Risk')),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_carbon_targets_org ON public.carbon_targets(organization_id);

-- =============================================================================
-- 8. DECARBONISATION SCENARIOS
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.scenarios (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id UUID NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT,
    category TEXT NOT NULL, -- Clean Energy, Fleet Electrification, Energy Efficiency, Supply Chain
    scope_impact TEXT NOT NULL, -- Scope 1, Scope 2, Scope 3
    annual_reduction_tco2e NUMERIC(12, 2) NOT NULL,
    capex_usd NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    opex_saving_usd NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    payback_years NUMERIC(5, 1) NOT NULL,
    marginal_abatement_cost_per_ton NUMERIC(10, 2), -- USD/tCO2e
    is_enabled BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_scenarios_org ON public.scenarios(organization_id);

-- =============================================================================
-- 9. COMPLIANCE & ESG AUDIT REPORTS
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.compliance_reports (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id UUID NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    report_type TEXT NOT NULL CHECK (report_type IN ('Annual', 'Quarterly', 'Custom', 'Regulatory Filing')),
    standard TEXT NOT NULL DEFAULT 'GHG Protocol Corporate Standard', -- GHG Protocol, CSRD, SEC Climate, GRI
    reporting_period TEXT NOT NULL, -- e.g. FY 2024, Q3 2025
    status TEXT NOT NULL DEFAULT 'Draft' CHECK (status IN ('Published', 'Draft', 'Archived', 'Under Review')),
    total_emissions_tco2e NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    yoy_change_pct NUMERIC(5, 2) NOT NULL DEFAULT 0.00,
    scope1_tco2e NUMERIC(12, 2) DEFAULT 0.00,
    scope2_tco2e NUMERIC(12, 2) DEFAULT 0.00,
    scope3_tco2e NUMERIC(12, 2) DEFAULT 0.00,
    file_url TEXT,
    generated_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_reports_org ON public.compliance_reports(organization_id);

-- =============================================================================
-- 10. AI INSIGHTS & ANOMALY DETECTIONS
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.ai_insights (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id UUID NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    severity TEXT NOT NULL CHECK (severity IN ('High', 'Medium', 'Low', 'Info')),
    category TEXT NOT NULL, -- Anomaly, Optimization, SBTi Trajectory, Cost Saving
    impact_tco2e NUMERIC(12, 2),
    financial_impact_usd NUMERIC(14, 2),
    recommended_action TEXT NOT NULL,
    is_resolved BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_insights_org ON public.ai_insights(organization_id);

-- =============================================================================
-- 11. ROW LEVEL SECURITY (RLS) POLICIES
--     Ensures tenant isolation so users only access data in their organization
-- =============================================================================

ALTER TABLE public.organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.activity_sources ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.emissions_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.carbon_targets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.scenarios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.compliance_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_insights ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.emission_factors ENABLE ROW LEVEL SECURITY;

-- Helper function: Get organization_id of current authenticated user
CREATE OR REPLACE FUNCTION public.get_auth_org_id()
RETURNS UUID AS $$
  SELECT organization_id FROM public.profiles WHERE id = auth.uid() LIMIT 1;
$$ LANGUAGE SQL STABLE SECURITY DEFINER;

-- Profiles: Users can view all members in their organization
CREATE POLICY "Users can view members in their organization"
    ON public.profiles FOR SELECT
    USING (organization_id = public.get_auth_org_id() OR id = auth.uid());

CREATE POLICY "Users can update their own profile"
    ON public.profiles FOR UPDATE
    USING (id = auth.uid());

-- Organizations: Read access for organization members
CREATE POLICY "Users can view their own organization"
    ON public.organizations FOR SELECT
    USING (id = public.get_auth_org_id());

CREATE POLICY "Admins can update their organization"
    ON public.organizations FOR UPDATE
    USING (
        id = public.get_auth_org_id() AND
        EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'Admin')
    );

-- Activity Sources RLS
CREATE POLICY "Org members can view activity sources"
    ON public.activity_sources FOR SELECT
    USING (organization_id = public.get_auth_org_id());

CREATE POLICY "Org members can insert activity sources"
    ON public.activity_sources FOR INSERT
    WITH CHECK (organization_id = public.get_auth_org_id());

CREATE POLICY "Org members can update activity sources"
    ON public.activity_sources FOR UPDATE
    USING (organization_id = public.get_auth_org_id());

-- Emissions Records RLS
CREATE POLICY "Org members can view emissions records"
    ON public.emissions_records FOR SELECT
    USING (organization_id = public.get_auth_org_id());

CREATE POLICY "Org members can insert emissions records"
    ON public.emissions_records FOR INSERT
    WITH CHECK (organization_id = public.get_auth_org_id());

CREATE POLICY "Org members can update emissions records"
    ON public.emissions_records FOR UPDATE
    USING (organization_id = public.get_auth_org_id());

-- Carbon Targets RLS
CREATE POLICY "Org members can view carbon targets"
    ON public.carbon_targets FOR SELECT
    USING (organization_id = public.get_auth_org_id());

CREATE POLICY "Org members can manage carbon targets"
    ON public.carbon_targets FOR ALL
    USING (organization_id = public.get_auth_org_id());

-- Scenarios RLS
CREATE POLICY "Org members can view scenarios"
    ON public.scenarios FOR SELECT
    USING (organization_id = public.get_auth_org_id());

CREATE POLICY "Org members can manage scenarios"
    ON public.scenarios FOR ALL
    USING (organization_id = public.get_auth_org_id());

-- Compliance Reports RLS
CREATE POLICY "Org members can view reports"
    ON public.compliance_reports FOR SELECT
    USING (organization_id = public.get_auth_org_id());

CREATE POLICY "Org members can create reports"
    ON public.compliance_reports FOR ALL
    USING (organization_id = public.get_auth_org_id());

-- AI Insights RLS
CREATE POLICY "Org members can view AI insights"
    ON public.ai_insights FOR SELECT
    USING (organization_id = public.get_auth_org_id());

-- Emission Factors Library: Readable by all authenticated users
CREATE POLICY "Public read for emission factors"
    ON public.emission_factors FOR SELECT
    TO authenticated
    USING (true);
