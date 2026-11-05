import uuid
import pytest
from fastapi.testclient import TestClient
from main import app

client = TestClient(app)


def test_health_check():
    response = client.get("/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "healthy"


def test_personal_registration_and_login():
    unique_id = str(uuid.uuid4())[:8]
    email = f"ecotester_{unique_id}@personal.org"
    reg_payload = {
        "first_name": "Jane",
        "last_name": "Green",
        "email": email,
        "password": "SecurePassword123!",
        "confirm_password": "SecurePassword123!",
        "country": "United Kingdom",
        "city": "London",
        "occupation": "Climate Scientist",
        "sustainability_goals": "Reduce household emissions by 30% in 2026",
    }
    # Register
    res = client.post("/api/v1/auth/register/personal", json=reg_payload)
    assert res.status_code == 201
    data = res.json()
    assert "access_token" in data
    assert "refresh_token" in data
    assert data["user"]["email"] == email
    assert data["user"]["account_type"] == "personal"
    assert data["user"]["personal_profile"]["first_name"] == "Jane"

    # Login
    login_payload = {
        "email": email,
        "password": "SecurePassword123!",
        "account_type": "personal",
    }
    login_res = client.post("/api/v1/auth/login", json=login_payload)
    assert login_res.status_code == 200
    login_data = login_res.json()
    token = login_data["access_token"]
    assert token

    # Protected me endpoint
    headers = {"Authorization": f"Bearer {token}"}
    me_res = client.get("/api/v1/auth/me", headers=headers)
    assert me_res.status_code == 200
    me_data = me_res.json()
    assert me_data["email"] == email
    assert me_data["personal_profile"]["city"] == "London"


def test_enterprise_registration_and_rbac():
    unique_id = str(uuid.uuid4())[:8]
    email = f"cso_{unique_id}@greentech-corp.com"
    ent_payload = {
        "full_name": "Marcus Vance",
        "work_email": email,
        "phone": "+14155550199",
        "password": "EnterprisePassword2026!",
        "confirm_password": "EnterprisePassword2026!",
        "organization_name": "GreenTech Global Enterprises",
        "website": "https://greentech-corp.com",
        "industry": "Clean Technology",
        "country": "United States",
        "organization_size": "500-1000",
        "sustainability_objectives": "Reach Net Zero Scope 1 & 2 by 2030",
        "carbon_accounting_needs": "Complete Scope 1, 2, 3 inventory and SBTi tracking",
        "reporting_frameworks": "GHG Protocol, CSRD, SEC ESG",
        "workspace_name": "San Francisco Tech Campus",
        "invite_emails": ["analyst1@greentech-corp.com", "analyst2@greentech-corp.com"],
    }
    # Register enterprise
    res = client.post("/api/v1/auth/register/enterprise", json=ent_payload)
    assert res.status_code == 201
    data = res.json()
    assert "access_token" in data
    assert data["user"]["account_type"] == "enterprise"
    assert len(data["user"]["memberships"]) == 1
    assert data["user"]["memberships"][0]["role"] in ("ORG_ADMIN", "ADMIN")
    org_id = data["user"]["memberships"][0]["organization_id"]

    token = data["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # Fetch organization details
    org_res = client.get(f"/api/v1/organizations/{org_id}", headers=headers)
    assert org_res.status_code == 200
    org_data = org_res.json()
    assert org_data["name"] == "GreenTech Global Enterprises"
    assert len(org_data["workspaces"]) >= 1
    assert org_data["workspaces"][0]["name"] == "San Francisco Tech Campus"

    # List members
    members_res = client.get(f"/api/v1/organizations/{org_id}/members", headers=headers)
    assert members_res.status_code == 200
    members = members_res.json()
    assert len(members) == 1
    assert members[0]["role"] in ("ORG_ADMIN", "ADMIN")


def test_invalid_login_credentials():
    login_payload = {
        "email": "nonexistent@test.com",
        "password": "WrongPassword!",
    }
    res = client.post("/api/v1/auth/login", json=login_payload)
    assert res.status_code == 401
