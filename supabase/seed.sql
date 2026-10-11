-- =============================================================================
-- CARBON INTELLIGENCE PLATFORM — SUPABASE SEED DATA (FIGMA DEMO DATASET)
-- =============================================================================
-- Demonstrates the complete Acme Corporation dataset matching the Figma designs:
-- - 1 Organization (Acme Corporation)
-- - 5 Team Members (Sarah Chen, David Miller, Elena Rostova, Marcus Vance, Priya Patel)
-- - Standard IPCC / DEFRA Emission Factors
-- - 7 Primary Activity Sources (Meters, Boilers, Fleets)
-- - 10 Emissions Log Records (Scopes 1, 2, 3)
-- - 1 SBTi 1.5°C Carbon Target (2019 baseline 13,980 -> 2030 target 8,108 tCO2e)
-- - 4 Decarbonisation Scenarios (-5,900 tCO2e potential)
-- - 3 Compliance & ESG Audit Reports
-- - 3 AI Diagnosis & Hotspot Insights
-- =============================================================================

DO $$
DECLARE
    org_id UUID := 'a0000000-0000-0000-0000-000000000001';
    sarah_id UUID := 'b0000000-0000-0000-0000-000000000001';
    source_hq UUID := 'c0000000-0000-0000-0000-000000000001';
    source_plant UUID := 'c0000000-0000-0000-0000-000000000002';
    source_fleet UUID := 'c0000000-0000-0000-0000-000000000003';
    source_dc UUID := 'c0000000-0000-0000-0000-000000000004';
    source_london UUID := 'c0000000-0000-0000-0000-000000000005';
BEGIN

    -- 1. CLEAN EXISTING DEMO DATA IF RE-RUNNING
    DELETE FROM public.ai_insights WHERE organization_id = org_id;
    DELETE FROM public.compliance_reports WHERE organization_id = org_id;
    DELETE FROM public.scenarios WHERE organization_id = org_id;
    DELETE FROM public.carbon_targets WHERE organization_id = org_id;
    DELETE FROM public.emissions_records WHERE organization_id = org_id;
    DELETE FROM public.activity_sources WHERE organization_id = org_id;
    DELETE FROM public.profiles WHERE organization_id = org_id;
    DELETE FROM public.organizations WHERE id = org_id;

    -- 2. CREATE DEMO ORGANIZATION
    INSERT INTO public.organizations (
        id, name, slug, industry, country, reporting_currency, reporting_year_start, reporting_boundaries
    ) VALUES (
        org_id,
        'Acme Corporation',
        'acme-corp',
        'Manufacturing & Technology',
        'United Kingdom',
        'USD',
        '2025-01-01',
        'Operational Control'
    );

    -- 3. CREATE DEMO PROFILES
    -- Note: When using Supabase Auth in production, profiles link to auth.users(id).
    -- For standalone SQL testing, these entries establish the team members.
    INSERT INTO public.profiles (
        id, organization_id, full_name, email, role, status
    ) VALUES
    (sarah_id, org_id, 'Sarah Chen', 'sarah.chen@acme.corp', 'Admin', 'Active'),
    ('b0000000-0000-0000-0000-000000000002', org_id, 'David Miller', 'd.miller@acme.corp', 'Sustainability Manager', 'Active'),
    ('b0000000-0000-0000-0000-000000000003', org_id, 'Elena Rostova', 'e.rostova@audits.org', 'Auditor', 'Active'),
    ('b0000000-0000-0000-0000-000000000004', org_id, 'Marcus Vance', 'm.vance@acme.corp', 'Viewer', 'Active'),
    ('b0000000-0000-0000-0000-000000000005', org_id, 'Priya Patel', 'p.patel@acme.corp', 'Member', 'Invited')
    ON CONFLICT (id) DO UPDATE SET
        full_name = EXCLUDED.full_name,
        role = EXCLUDED.role;

    -- 4. SEED EMISSION FACTORS
    INSERT INTO public.emission_factors (id, name, category, scope, factor_value, unit, region, source_database)
    VALUES
    ('d0000000-0000-0000-0000-000000000001', 'UK National Grid Average 2024', 'Electricity', 'Scope 2', 0.207100, 'kWh', 'UK', 'DEFRA 2024'),
    ('d0000000-0000-0000-0000-000000000002', 'Natural Gas (Gross CV)', 'Natural Gas', 'Scope 1', 0.182900, 'kWh', 'UK', 'DEFRA 2024'),
    ('d0000000-0000-0000-0000-000000000003', 'Diesel 100% Mineral Petrol', 'Diesel', 'Scope 1', 2.687500, 'L', 'UK', 'DEFRA 2024'),
    ('d0000000-0000-0000-0000-000000000004', 'Air Freight Long Haul (>3,700km)', 'Freight', 'Scope 3', 0.602000, 'tonne-km', 'Global', 'GHG Protocol'),
    ('d0000000-0000-0000-0000-000000000005', 'Commercial Air Travel Domestic', 'Travel', 'Scope 3', 0.245800, 'passenger-km', 'Global', 'ICAO 2024')
    ON CONFLICT (id) DO NOTHING;

    -- 5. SEED ACTIVITY SOURCES (Matches Screenshot 1 & 2)
    INSERT INTO public.activity_sources (
        id, organization_id, name, facility, source_type, scope, meter_id, status, current_period_usage, unit, current_emissions_tco2e
    ) VALUES
    (source_hq, org_id, 'HQ Building Electricity', 'Headquarters Campus, Building A', 'Electricity', 'Scope 2', 'MTR-E-101', 'Active', 1240.00, 'MWh', 4120.00),
    (source_plant, org_id, 'Manufacturing Plant A Natural Gas', 'Plant A (Industrial Park)', 'Natural Gas', 'Scope 1', 'MTR-G-204', 'Active', 820.00, 'MWh', 3240.00),
    (source_fleet, org_id, 'Vehicle Fleet Fleet Diesel', 'Central Logistics Depot', 'Fleet Diesel', 'Scope 1', 'FLT-D-009', 'Active', 340.00, 'MWh', 1850.00),
    (source_dc, org_id, 'Data Center East Electricity', 'Ashburn Data Center', 'Electricity', 'Scope 2', 'MTR-DC-01', 'Active', 620.00, 'MWh', 1420.00),
    (source_london, org_id, 'Regional Office London Electricity', 'London Canary Wharf', 'Electricity', 'Scope 2', 'MTR-LD-05', 'Active', 180.00, 'MWh', 380.00),
    ('c0000000-0000-0000-0000-000000000006', org_id, 'Logistics Air Freight', 'Supply Chain Tier 1', 'Air Freight', 'Scope 3', 'SC-LOG-8', 'Active', 450.00, 'tonne-km', 980.00),
    ('c0000000-0000-0000-0000-000000000007', org_id, 'Employee Business Travel', 'Global Operations', 'Commercial Flights', 'Scope 3', 'SC-TRV-12', 'Active', 290.00, 'passenger-km', 857.00);

    -- 6. SEED EMISSIONS RECORDS LOG (Matches Table in Emissions Tab)
    INSERT INTO public.emissions_records (
        organization_id, source_id, activity_date, source_name, category, scope, activity_amount, activity_unit, emissions_tco2e, status
    ) VALUES
    (org_id, source_hq, '2025-08-15', 'HQ Building Electricity', 'Electricity', 'Scope 2', 63.4, 'MWh', 210.4, 'Verified'),
    (org_id, source_plant, '2025-08-12', 'Manufacturing Plant A Natural Gas', 'Natural Gas', 'Scope 1', 42.1, 'MWh', 165.2, 'Verified'),
    (org_id, source_fleet, '2025-08-10', 'Vehicle Fleet Fleet Diesel', 'Diesel', 'Scope 1', 28.5, 'L', 88.1, 'Verified'),
    (org_id, source_dc, '2025-07-28', 'Data Center East Electricity', 'Electricity', 'Scope 2', 58.2, 'MWh', 192.5, 'Pending'),
    (org_id, source_london, '2025-07-25', 'Regional Office London Electricity', 'Electricity', 'Scope 2', 12.8, 'MWh', 42.3, 'Verified'),
    (org_id, source_hq, '2025-06-30', 'HQ Building Electricity', 'Electricity', 'Scope 2', 61.8, 'MWh', 205.1, 'Verified'),
    (org_id, source_fleet, '2025-06-22', 'Vehicle Fleet Fleet Diesel', 'Diesel', 'Scope 1', 30.2, 'L', 94.3, 'Unverified'),
    (org_id, source_dc, '2025-05-31', 'Data Center West Electricity', 'Electricity', 'Scope 2', 34.6, 'MWh', 115.0, 'Verified'),
    (org_id, source_plant, '2025-05-18', 'Manufacturing Plant A Natural Gas', 'Natural Gas', 'Scope 1', 40.2, 'MWh', 158.0, 'Verified'),
    (org_id, source_hq, '2025-04-30', 'HQ Building Electricity', 'Electricity', 'Scope 2', 59.9, 'MWh', 198.2, 'Verified');

    -- 7. SEED CARBON TARGETS (Matches Targets Tab)
    INSERT INTO public.carbon_targets (
        organization_id, framework, scope_coverage, baseline_year, baseline_emissions_tco2e, target_year, target_emissions_tco2e, target_reduction_pct, current_year_emissions_tco2e, status
    ) VALUES (
        org_id,
        'SBTi 1.5°C Aligned',
        'Scope 1 + Scope 2 (Market-based)',
        2019,
        13980.00,
        2030,
        8108.00,
        42.00,
        12847.00,
        'On Track'
    );

    -- 8. SEED DECARBONISATION SCENARIOS (Matches Scenarios Tab)
    INSERT INTO public.scenarios (
        organization_id, title, description, category, scope_impact, annual_reduction_tco2e, capex_usd, opex_saving_usd, payback_years, marginal_abatement_cost_per_ton, is_enabled
    ) VALUES
    (org_id, '100% On-site & PPA Renewable Energy', 'Replace grid electricity with on-site solar PV and green power purchase agreements.', 'Clean Energy', 'Scope 2', 2800.00, 420000.00, 95000.00, 4.4, -33.92, TRUE),
    (org_id, 'Commercial EV Fleet Transition', 'Electrify 85% of regional delivery vans and passenger fleet vehicles with Level 2 charging.', 'Fleet Electrification', 'Scope 1', 1200.00, 680000.00, 110000.00, 6.2, 56.67, TRUE),
    (org_id, 'HVAC AI Optimization & Heat Pumps', 'Deploy smart IoT thermostat scheduling and replace aging gas boilers with air-source heat pumps.', 'Energy Efficiency', 'Scope 1', 1100.00, 190000.00, 62000.00, 3.1, -18.18, TRUE),
    (org_id, 'Low-Carbon Supply Chain Procurement', 'Mandate supplier climate disclosures and shift freight volume to low-carbon rail logistics.', 'Supply Chain', 'Scope 3', 800.00, 50000.00, 15000.00, 3.3, 12.50, TRUE);

    -- 9. SEED COMPLIANCE REPORTS (Matches Reports Tab)
    INSERT INTO public.compliance_reports (
        organization_id, title, report_type, standard, reporting_period, status, total_emissions_tco2e, yoy_change_pct, scope1_tco2e, scope2_tco2e, scope3_tco2e
    ) VALUES
    (org_id, 'FY2024 GHG Protocol Corporate Standard', 'Annual', 'GHG Protocol Corporate Standard', 'Jan 2024 – Dec 2024', 'Published', 12847.00, -8.20, 5090.00, 5920.00, 1837.00),
    (org_id, 'Q3 2025 Scope 1 & 2 Progress Audit', 'Quarterly', 'ISO 14064-1 Audit Standard', 'Jul 2025 – Sep 2025', 'Published', 3120.00, -6.40, 1240.00, 1880.00, 0.00),
    (org_id, 'SBTi Validation & Science Based Targets Filing', 'Custom', 'SBTi Net-Zero Standard', '2019 – 2030 Roadmap', 'Draft', 12847.00, -8.20, 5090.00, 5920.00, 1837.00);

    -- 10. SEED AI INSIGHTS & ANOMALY HOTSPOTS (Matches Insights Tab)
    INSERT INTO public.ai_insights (
        organization_id, title, severity, category, impact_tco2e, financial_impact_usd, recommended_action
    ) VALUES
    (org_id, 'Unusually high weekend HVAC draw at HQ Building', 'High', 'Anomaly', 45.00, 8200.00, 'Automate weekend temperature setbacks to avoid 45 tCO2e of unnecessary baseline energy draw.'),
    (org_id, 'Solar PPA tariff renegotiation window open', 'Medium', 'Optimization', 380.00, 38000.00, 'Lock in 10-year off-site solar contract before Q4 rate escalation, saving $38,000 annually.'),
    (org_id, 'Fleet diesel consumption up 14% on Midwest corridor', 'Medium', 'Anomaly', 28.00, 5400.00, 'Audit route dispatch and idle times; pilot electric delivery vehicles on short-haul city routes.');

END $$;
