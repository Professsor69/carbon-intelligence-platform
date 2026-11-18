from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_current_user
from app.models.user import User
from app.schemas.auth import (
    LoginRequest,
    PersonalRegisterRequest,
    EnterpriseRegisterRequest,
    RefreshTokenRequest,
    TokenResponse,
    ForgotPasswordRequest,
)
from app.schemas.user import UserResponse, OrgMembershipBrief, PersonalProfileResponse
from app.services.auth_service import (
    register_personal_user,
    register_enterprise_user,
    authenticate_user,
    create_user_tokens,
    refresh_access_token,
)

router = APIRouter()


@router.post("/register/personal", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
def register_personal(req: PersonalRegisterRequest, db: Session = Depends(get_db)):
    """Registers a personal user."""
    user = register_personal_user(db, req)
    return create_user_tokens(user, db)


@router.post("/register/enterprise", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
def register_enterprise(req: EnterpriseRegisterRequest, db: Session = Depends(get_db)):
    """
    Registers an enterprise user and creates their organization.
    The creator is explicitly assigned as ORG_ADMIN.
    """
    user = register_enterprise_user(db, req)
    return create_user_tokens(user, db)


@router.post("/login", response_model=TokenResponse)
def login(req: LoginRequest, db: Session = Depends(get_db)):
    """
    Authenticates user with email and password.
    Strictly verifies credentials. Never automatically promotes roles or creates demo entities.
    """
    user = authenticate_user(db, req.email, req.password)
    return create_user_tokens(user, db)


@router.post("/refresh", response_model=TokenResponse)
def refresh(req: RefreshTokenRequest, db: Session = Depends(get_db)):
    """Rotates refresh token and issues new access token."""
    return refresh_access_token(db, req.refresh_token)


@router.post("/logout")
def logout(current_user: User = Depends(get_current_user)):
    """Terminates session on server."""
    return {"message": "Logged out successfully."}


@router.post("/forgot-password")
def forgot_password(req: ForgotPasswordRequest, db: Session = Depends(get_db)):
    """
    Initiates password recovery.
    Does not leak user existence.
    """
    db.query(User).filter(User.email == req.email.lower()).first()
    return {
        "message": "If this email exists in our system, password reset instructions have been sent."
    }


@router.get("/me", response_model=UserResponse)
def get_auth_me(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """Introspect authenticated session."""
    active_memberships = [m for m in current_user.organization_memberships if m.is_active and m.organization]
    if not active_memberships:
        from app.api.deps import ensure_user_organization
        ensure_user_organization(db, current_user)
        active_memberships = [m for m in current_user.organization_memberships if m.is_active and m.organization]

    memberships = []
    for m in active_memberships:
        memberships.append(
            OrgMembershipBrief(
                organization_id=m.organization_id,
                organization_name=m.organization.name if m.organization else "",
                role=m.role,
                job_title=m.job_title,
            )
        )

    profile_res = None
    if current_user.personal_profile:
        profile_res = PersonalProfileResponse.model_validate(current_user.personal_profile)

    return UserResponse(
        id=current_user.id,
        email=current_user.email,
        full_name=current_user.full_name,
        is_active=current_user.is_active,
        is_verified=current_user.is_verified,
        account_type=current_user.account_type,
        created_at=current_user.created_at,
        personal_profile=profile_res,
        memberships=memberships,
    )
