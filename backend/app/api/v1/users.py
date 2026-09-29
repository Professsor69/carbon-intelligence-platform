from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.api.deps import get_db, get_current_user
from app.models.user import User
from app.schemas.user import UserResponse, UserProfileUpdate, OrgMembershipBrief, PersonalProfileResponse

router = APIRouter()


@router.get("/me", response_model=UserResponse)
def get_current_user_profile(current_user: User = Depends(get_current_user)):
    memberships = [
        OrgMembershipBrief(
            organization_id=m.organization_id,
            organization_name=m.organization.name if m.organization else "",
            role=m.role,
            job_title=m.job_title,
        )
        for m in current_user.organization_memberships
    ]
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


@router.patch("/me", response_model=UserResponse)
def update_current_user_profile(
    req: UserProfileUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    if req.full_name is not None:
        current_user.full_name = req.full_name.strip()

    if current_user.personal_profile:
        if req.country is not None:
            current_user.personal_profile.country = req.country
        if req.city is not None:
            current_user.personal_profile.city = req.city
        if req.occupation is not None:
            current_user.personal_profile.occupation = req.occupation
        if req.sustainability_goals is not None:
            current_user.personal_profile.sustainability_goals = req.sustainability_goals

    db.commit()
    db.refresh(current_user)
    return get_current_user_profile(current_user)
