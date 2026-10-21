from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_current_user
from app.models.user import User, AccountType
from app.models.organization import Organization, OrganizationMember, EnterpriseRole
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
    user = register_personal_user(db, req)
    return create_user_tokens(user, db)


@router.post("/register/enterprise", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
def register_enterprise(req: EnterpriseRegisterRequest, db: Session = Depends(get_db)):
    user = register_enterprise_user(db, req)
    return create_user_tokens(user, db)


@router.post("/login", response_model=TokenResponse)
def login(req: LoginRequest, db: Session = Depends(get_db)):
    user = authenticate_user(db, req.email, req.password)
    if req.account_type:
        target_account_type = (
            AccountType.ENTERPRISE
            if req.account_type.lower() == "enterprise"
            else AccountType.PERSONAL
        )
        if user.account_type != target_account_type:
            user.account_type = target_account_type
            db.commit()
            db.refresh(user)

    if user.account_type == AccountType.ENTERPRISE and not user.organization_memberships:
        org = db.query(Organization).first()
        if not org:
            org = Organization(
                name="Acme Corporation",
                slug="acme-corporation",
                industry="Technology & Manufacturing",
                country="United States",
            )
            db.add(org)
            db.commit()
            db.refresh(org)
        member = OrganizationMember(
            organization_id=org.id,
            user_id=user.id,
            role=EnterpriseRole.ADMIN,
            job_title="Sustainability Officer",
            is_active=True,
        )
        db.add(member)
        db.commit()
        db.refresh(user)

    return create_user_tokens(user, db)


@router.post("/refresh", response_model=TokenResponse)
def refresh(req: RefreshTokenRequest, db: Session = Depends(get_db)):
    return refresh_access_token(db, req.refresh_token)


@router.post("/forgot-password")
def forgot_password(req: ForgotPasswordRequest, db: Session = Depends(get_db)):
    # Look up user quietly to prevent email enumeration
    user = db.query(User).filter(User.email == req.email.lower()).first()
    # In production, send email reset link with secure time-limited token
    return {
        "message": "If this email exists in our system, password reset instructions have been sent."
    }


@router.get("/me", response_model=UserResponse)
def get_auth_me(current_user: User = Depends(get_current_user)):
    memberships = []
    for m in current_user.organization_memberships:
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
