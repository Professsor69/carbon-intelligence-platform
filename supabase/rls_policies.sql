-- =============================================================================
-- Supabase PostgreSQL Row Level Security (RLS) Policies
-- Enterprise Foundation - Multi-Tenant Isolation & Role Scoping
-- =============================================================================

-- Enable Row Level Security on core enterprise tables
ALTER TABLE organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE organization_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE organization_units ENABLE ROW LEVEL SECURITY;
ALTER TABLE workspaces ENABLE ROW LEVEL SECURITY;
ALTER TABLE invitations ENABLE ROW LEVEL SECURITY;
ALTER TABLE department_operational_data ENABLE ROW LEVEL SECURITY;

-- -----------------------------------------------------------------------------
-- Helper Functions for Supabase Auth Context
-- -----------------------------------------------------------------------------

-- Extract the active Supabase authenticated user ID
CREATE OR REPLACE FUNCTION auth_user_id()
RETURNS text AS $$
    SELECT coalesce(nullif(current_setting('request.jwt.claim.sub', true), ''), auth.uid()::text);
$$ LANGUAGE sql STABLE;

-- Check if user is an active member of the given organization
CREATE OR REPLACE FUNCTION is_org_member(org_id text)
RETURNS boolean AS $$
    SELECT EXISTS (
        SELECT 1 FROM organization_members
        WHERE organization_id = org_id
          AND user_id = auth_user_id()
          AND is_active = true
    );
$$ LANGUAGE sql SECURITY DEFINER STABLE;

-- Check if user is an ORG_ADMIN of the given organization
CREATE OR REPLACE FUNCTION is_org_admin(org_id text)
RETURNS boolean AS $$
    SELECT EXISTS (
        SELECT 1 FROM organization_members
        WHERE organization_id = org_id
          AND user_id = auth_user_id()
          AND role IN ('ORG_ADMIN', 'ADMIN')
          AND is_active = true
    );
$$ LANGUAGE sql SECURITY DEFINER STABLE;

-- -----------------------------------------------------------------------------
-- 1. Organizations Policies
-- -----------------------------------------------------------------------------

-- Members can view their own organization
CREATE POLICY "org_members_select" ON organizations
    FOR SELECT
    USING (is_org_member(id));

-- Only authorized administrators can update organization details
CREATE POLICY "org_admin_update" ON organizations
    FOR UPDATE
    USING (is_org_admin(id))
    WITH CHECK (is_org_admin(id));

-- Authenticated users can create new organizations
CREATE POLICY "org_auth_insert" ON organizations
    FOR INSERT
    WITH CHECK (auth_user_id() IS NOT NULL);

-- -----------------------------------------------------------------------------
-- 2. Organization Members Policies
-- -----------------------------------------------------------------------------

-- Members can view memberships within their own organization
CREATE POLICY "org_members_view_colleagues" ON organization_members
    FOR SELECT
    USING (is_org_member(organization_id));

-- Only ORG_ADMIN can insert, update or delete members
CREATE POLICY "org_admin_manage_members_insert" ON organization_members
    FOR INSERT
    WITH CHECK (is_org_admin(organization_id));

CREATE POLICY "org_admin_manage_members_update" ON organization_members
    FOR UPDATE
    USING (is_org_admin(organization_id))
    WITH CHECK (is_org_admin(organization_id));

CREATE POLICY "org_admin_manage_members_delete" ON organization_members
    FOR DELETE
    USING (is_org_admin(organization_id));

-- -----------------------------------------------------------------------------
-- 3. Organization Units Policies (Hierarchy)
-- -----------------------------------------------------------------------------

-- Members can read the hierarchy tree of their own organization
CREATE POLICY "org_units_select" ON organization_units
    FOR SELECT
    USING (is_org_member(organization_id));

-- Only ORG_ADMIN can modify organization units
CREATE POLICY "org_units_admin_insert" ON organization_units
    FOR INSERT
    WITH CHECK (is_org_admin(organization_id));

CREATE POLICY "org_units_admin_update" ON organization_units
    FOR UPDATE
    USING (is_org_admin(organization_id))
    WITH CHECK (is_org_admin(organization_id));

CREATE POLICY "org_units_admin_delete" ON organization_units
    FOR DELETE
    USING (is_org_admin(organization_id));

-- -----------------------------------------------------------------------------
-- 4. Workspaces Policies
-- -----------------------------------------------------------------------------

CREATE POLICY "workspaces_member_select" ON workspaces
    FOR SELECT
    USING (is_org_member(organization_id));

CREATE POLICY "workspaces_admin_manage" ON workspaces
    FOR ALL
    USING (is_org_admin(organization_id))
    WITH CHECK (is_org_admin(organization_id));

-- -----------------------------------------------------------------------------
-- 5. Invitations Policies
-- -----------------------------------------------------------------------------

-- Admins can view and create invitations
CREATE POLICY "invitations_admin_all" ON invitations
    FOR ALL
    USING (is_org_admin(organization_id))
    WITH CHECK (is_org_admin(organization_id));

-- -----------------------------------------------------------------------------
-- 6. Enterprise Operational & Emissions Data Policies
-- -----------------------------------------------------------------------------

CREATE POLICY "operational_data_member_select" ON department_operational_data
    FOR SELECT
    USING (is_org_member(organization_id));

CREATE POLICY "operational_data_manager_insert" ON department_operational_data
    FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM organization_members
            WHERE organization_id = department_operational_data.organization_id
              AND user_id = auth_user_id()
              AND role IN ('ORG_ADMIN', 'ADMIN', 'SUSTAINABILITY_MANAGER', 'FACILITY_MANAGER')
              AND is_active = true
        )
    );
