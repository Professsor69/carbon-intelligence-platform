import enum
from sqlalchemy import Column, String, Boolean, Enum
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class AccountType(str, enum.Enum):
    PERSONAL = "personal"
    ENTERPRISE = "enterprise"


class User(BaseModel):
    __tablename__ = "users"

    email = Column(String(255), unique=True, index=True, nullable=False)
    hashed_password = Column(String(255), nullable=True)  # Nullable if Supabase Auth / OAuth-only
    full_name = Column(String(255), nullable=False)
    is_active = Column(Boolean, default=True, nullable=False)
    is_verified = Column(Boolean, default=False, nullable=False)
    account_type = Column(Enum(AccountType), default=AccountType.PERSONAL, nullable=False)
    supabase_uid = Column(String(64), unique=True, index=True, nullable=True)

    # Relationships
    personal_profile = relationship(
        "PersonalProfile",
        back_populates="user",
        uselist=False,
        cascade="all, delete-orphan"
    )
    personal_initiatives = relationship(
        "PersonalInitiative",
        back_populates="user",
        cascade="all, delete-orphan"
    )
    organization_memberships = relationship(
        "OrganizationMember",
        back_populates="user",
        foreign_keys="OrganizationMember.user_id",
        cascade="all, delete-orphan"
    )
    recommendation_logs = relationship(
        "RecommendationLog",
        back_populates="user",
        cascade="all, delete-orphan",
    )
