import uuid
import pytest
from datetime import timedelta
from fastapi.testclient import TestClient
from main import app
from app.core.security import create_access_token

client = TestClient(app)


def create_test_user_and_org(structure_type="SIMPLE"):
    """Helper to create a fresh enterprise user and organization."""
    uid = str(uuid.uuid4())[:8]
    email = f"lead_{uid}@corp-{uid}.com"
    payload = {
        "full_name": f"Enterprise Admin {uid}",
        "work_email": email,
        "phone": "+14155550100",
        "password": "StrongPassword123!",
        "confirm_password": "StrongPassword123!",
        "organization_name": f"Enterprise Corp {uid}",
        "website": f"https://corp-{uid}.com",
        "industry": "Clean Tech",
        "country": "India",
        "organization_size": "250-500",
        "sustainability_objectives": "Net Zero 2030",
        "carbon_accounting_needs": "Scope 1, 2, 3",
        "reporting_frameworks": "GHG Protocol",
        "workspace_name": "Headquarters",
        "invite_emails": [],
    }
    res = client.post("/api/v1/auth/register/enterprise", json=payload)
    assert res.status_code == 201, res.text
    data = res.json()
    token = data["access_token"]
    org_id = data["user"]["memberships"][0]["organization_id"]
    headers = {"Authorization": f"Bearer {token}"}

    # If advanced requested, update structure_type
    if structure_type == "ADVANCED":
        up_res = client.patch(
            f"/api/v1/organizations/{org_id}",
            json={"structure_type": "ADVANCED"},
            headers=headers
        )
        assert up_res.status_code == 200, up_res.text

    return {
        "email": email,
        "token": token,
        "headers": headers,
        "org_id": org_id,
        "user_id": data["user"]["id"]
    }


# ---------------------------------------------------------------------------
# 1. Unauthenticated Requests & Demo Bypass Removal
# ---------------------------------------------------------------------------
def test_unauthenticated_requests_rejected():
    """Verify all protected endpoints strictly return HTTP 401 without token."""
    res_me = client.get("/api/v1/auth/me")
    assert res_me.status_code == 401
    assert "detail" in res_me.json()

    res_orgs = client.get("/api/v1/organizations")
    assert res_orgs.status_code == 401

    res_hotspots = client.get("/api/v1/enterprise/hotspots/analysis")
    assert res_hotspots.status_code == 401


def test_invalid_and_expired_tokens_rejected():
    """Verify malformed and expired tokens return HTTP 401."""
    # Malformed token
    res = client.get("/api/v1/auth/me", headers={"Authorization": "Bearer invalid.token.string"})
    assert res.status_code == 401

    # Expired token
    expired_token = create_access_token(
        subject="expired_user_id",
        expires_delta=timedelta(seconds=-3600),
        email="expired@example.com"
    )
    res_exp = client.get("/api/v1/auth/me", headers={"Authorization": f"Bearer {expired_token}"})
    assert res_exp.status_code == 401


# ---------------------------------------------------------------------------
# 2. Authentication: Password Recovery & Logout
# ---------------------------------------------------------------------------
def test_password_recovery_and_logout():
    """Verify password recovery flow and logout."""
    user = create_test_user_and_org()

    # Request password recovery
    res = client.post("/api/v1/auth/forgot-password", json={"email": user["email"]})
    assert res.status_code == 200
    assert "instructions" in res.json()["message"].lower()

    # Logout
    res_logout = client.post("/api/v1/auth/logout", headers=user["headers"])
    assert res_logout.status_code == 200
    assert "logged out" in res_logout.json()["message"].lower()


# ---------------------------------------------------------------------------
# 3. Organization Creation & Simple Hierarchy
# ---------------------------------------------------------------------------
def test_simple_hierarchy_configuration():
    """
    Simple: Company -> Department -> Employees.
    Allows DEPARTMENT units, rejects SUBSIDIARY / LOCATION / TEAM units.
    """
    user = create_test_user_and_org(structure_type="SIMPLE")
    headers = user["headers"]
    org_id = user["org_id"]

    # Creator must have ORG_ADMIN role
    org_res = client.get(f"/api/v1/organizations/{org_id}", headers=headers)
    assert org_res.status_code == 200
    assert org_res.json()["structure_type"] == "SIMPLE"

    # Add a valid DEPARTMENT unit
    dept_res = client.post(
        f"/api/v1/organizations/{org_id}/units",
        json={
            "name": "Research & Development",
            "unit_type": "DEPARTMENT",
            "country": "India",
            "city": "Bengaluru"
        },
        headers=headers
    )
    assert dept_res.status_code == 201
    dept_data = dept_res.json()
    assert dept_data["unit_type"] == "DEPARTMENT"
    assert dept_data["hierarchy_level"] == 1

    # Attempt to add disallowed SUBSIDIARY unit under SIMPLE structure
    sub_res = client.post(
        f"/api/v1/organizations/{org_id}/units",
        json={
            "name": "Disallowed Subsidiary",
            "unit_type": "SUBSIDIARY",
        },
        headers=headers
    )
    assert sub_res.status_code == 400
    assert "only supports" in sub_res.json()["detail"].lower()


# ---------------------------------------------------------------------------
# 4. Advanced Hierarchy Configuration & Tree Building
# ---------------------------------------------------------------------------
def test_advanced_hierarchy_configuration():
    """
    Advanced: Company -> Subsidiary -> Location -> Department -> Team.
    Multi-level parent-child tree.
    """
    user = create_test_user_and_org(structure_type="ADVANCED")
    headers = user["headers"]
    org_id = user["org_id"]

    # 1. Create Subsidiary
    sub_res = client.post(
        f"/api/v1/organizations/{org_id}/units",
        json={"name": "APAC Operations Ltd", "unit_type": "SUBSIDIARY", "country": "Singapore"},
        headers=headers
    )
    assert sub_res.status_code == 201
    sub_id = sub_res.json()["id"]

    # 2. Create Location under Subsidiary
    loc_res = client.post(
        f"/api/v1/organizations/{org_id}/units",
        json={
            "name": "Singapore Innovation Hub",
            "unit_type": "LOCATION",
            "parent_id": sub_id,
            "city": "Singapore"
        },
        headers=headers
    )
    assert loc_res.status_code == 201
    loc_id = loc_res.json()["id"]
    assert loc_res.json()["hierarchy_level"] == 2

    # 3. Create Department under Location
    dept_res = client.post(
        f"/api/v1/organizations/{org_id}/units",
        json={
            "name": "Clean Energy Engineering",
            "unit_type": "DEPARTMENT",
            "parent_id": loc_id,
        },
        headers=headers
    )
    assert dept_res.status_code == 201
    dept_id = dept_res.json()["id"]
    assert dept_res.json()["hierarchy_level"] == 3

    # 4. Create Team under Department
    team_res = client.post(
        f"/api/v1/organizations/{org_id}/units",
        json={
            "name": "Solar Array Modeling Team",
            "unit_type": "TEAM",
            "parent_id": dept_id,
        },
        headers=headers
    )
    assert team_res.status_code == 201
    assert team_res.json()["hierarchy_level"] == 4

    # 5. Fetch full hierarchy tree
    tree_res = client.get(f"/api/v1/organizations/{org_id}/units/tree", headers=headers)
    assert tree_res.status_code == 200
    tree_nodes = tree_res.json()
    assert len(tree_nodes) >= 1

    # Find the APAC Operations node in tree
    apac_node = next((n for n in tree_nodes if n["name"] == "APAC Operations Ltd"), None)
    assert apac_node is not None
    assert len(apac_node["children"]) == 1
    assert apac_node["children"][0]["name"] == "Singapore Innovation Hub"
    assert len(apac_node["children"][0]["children"]) == 1
    assert apac_node["children"][0]["children"][0]["name"] == "Clean Energy Engineering"


# ---------------------------------------------------------------------------
# 5. RBAC & Permissions Enforcement
# ---------------------------------------------------------------------------
def test_rbac_and_invitation_permissions():
    """Verify ORG_ADMIN can invite, VIEWER cannot perform admin actions."""
    admin = create_test_user_and_org()
    admin_headers = admin["headers"]
    org_id = admin["org_id"]

    # 1. Admin invites a VIEWER
    viewer_email = f"viewer_{uuid.uuid4().hex[:6]}@partner.org"
    invite_res = client.post(
        f"/api/v1/organizations/{org_id}/invitations",
        json={"email": viewer_email, "role": "VIEWER"},
        headers=admin_headers
    )
    assert invite_res.status_code == 201

    # Register the viewer user
    v_pwd = "ViewerPassword123!"
    reg_v = client.post(
        "/api/v1/auth/register/personal",
        json={
            "first_name": "Alice",
            "last_name": "Viewer",
            "email": viewer_email,
            "password": v_pwd,
            "confirm_password": v_pwd,
            "country": "India",
            "city": "Mumbai",
            "occupation": "Auditor",
            "sustainability_goals": "Carbon monitoring",
        }
    )
    assert reg_v.status_code == 201
    viewer_token = reg_v.json()["access_token"]
    viewer_headers = {"Authorization": f"Bearer {viewer_token}"}

    # 2. Viewer can view organization details and tree
    view_res = client.get(f"/api/v1/organizations/{org_id}", headers=viewer_headers)
    assert view_res.status_code == 200

    # 3. Viewer attempts to invite another user -> FORBIDDEN (HTTP 403)
    illegal_invite = client.post(
        f"/api/v1/organizations/{org_id}/invitations",
        json={"email": "hacker@evil.com", "role": "ORG_ADMIN"},
        headers=viewer_headers
    )
    assert illegal_invite.status_code == 403
    assert "action requires one of" in illegal_invite.json()["detail"].lower()

    # 4. Viewer attempts to create a unit -> FORBIDDEN (HTTP 403)
    illegal_unit = client.post(
        f"/api/v1/organizations/{org_id}/units",
        json={"name": "Unauthorized Unit", "unit_type": "DEPARTMENT"},
        headers=viewer_headers
    )
    assert illegal_unit.status_code == 403


# ---------------------------------------------------------------------------
# 6. Sole Administrator Protection
# ---------------------------------------------------------------------------
def test_sole_admin_demotion_prevention():
    """Verify an organization cannot demote or remove its sole active administrator."""
    admin = create_test_user_and_org()
    admin_headers = admin["headers"]
    org_id = admin["org_id"]

    # Get admin member ID
    members_res = client.get(f"/api/v1/organizations/{org_id}/members", headers=admin_headers)
    admin_member = members_res.json()[0]
    admin_member_id = admin_member["id"]

    # Attempt to demote sole admin to VIEWER
    demote_res = client.patch(
        f"/api/v1/organizations/{org_id}/members/{admin_member_id}",
        json={"role": "VIEWER"},
        headers=admin_headers
    )
    assert demote_res.status_code == 400
    assert "sole organization administrator" in demote_res.json()["detail"].lower()

    # Attempt to deactivate sole admin
    deactivate_res = client.delete(
        f"/api/v1/organizations/{org_id}/members/{admin_member_id}",
        headers=admin_headers
    )
    assert deactivate_res.status_code == 400
    assert "sole organization administrator" in deactivate_res.json()["detail"].lower()


# ---------------------------------------------------------------------------
# 7. Cross-Tenant Isolation
# ---------------------------------------------------------------------------
def test_cross_tenant_isolation():
    """Verify Org A cannot view, modify or invite into Org B."""
    org_a = create_test_user_and_org()
    org_b = create_test_user_and_org()

    # User A tries to view Org B
    res_view = client.get(f"/api/v1/organizations/{org_b['org_id']}", headers=org_a["headers"])
    assert res_view.status_code == 403
    assert "access denied" in res_view.json()["detail"].lower()

    # User A tries to view Org B units
    res_units = client.get(f"/api/v1/organizations/{org_b['org_id']}/units", headers=org_a["headers"])
    assert res_units.status_code == 403

    # User A tries to invite into Org B
    res_invite = client.post(
        f"/api/v1/organizations/{org_b['org_id']}/invitations",
        json={"email": "intruder@org-a.com", "role": "ORG_ADMIN"},
        headers=org_a["headers"]
    )
    assert res_invite.status_code == 403
