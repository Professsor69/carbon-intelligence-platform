import enum
from sqlalchemy import Column, String, Boolean, Enum, ForeignKey, Text, UniqueConstraint
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class EnterpriseRole(str, enum.Enum):
    ADMIN = "ADMIN"
    SUSTAINABILITY_MANAGER = "SUSTAINABILITY_MANAGER"
    ANALYST = "ANALYST"
    VIEWER = "VIEWER"


class Organization(BaseModel):
    __tablename__ = "organizations"

    name = Column(String(255), nullable=False)
    slug = Column(String(255), unique=True, index=True, nullable=False)
    website = Column(String(255), nullable=True)
    industry = Column(String(100), nullable=True)
    country = Column(String(100), nullable=True)
    organization_size = Column(String(50), nullable=True)
    phone = Column(String(50), nullable=True)
    sustainability_objectives = Column(Text, nullable=True)
    carbon_accounting_needs = Column(Text, nullable=True)
    reporting_frameworks = Column(String(255), nullable=True)

    # Relationships
    members = relationship(
        "OrganizationMember",
        back_populates="organization",
        cascade="all, delete-orphan"
    )
    workspaces = relationship(
        "Workspace",
        back_populates="organization",
        cascade="all, delete-orphan"
    )
    invitations = relationship(
        "Invitation",
        back_populates="organization",
        cascade="all, delete-orphan"
    )


class OrganizationMember(BaseModel):
    __tablename__ = "organization_members"

    organization_id = Column(
        String(36),
        ForeignKey("organizations.id", ondelete="CASCADE"),
        nullable=False,
        index=True
    )
    user_id = Column(
        String(36),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True
    )
    role = Column(Enum(EnterpriseRole), default=EnterpriseRole.VIEWER, nullable=False)
    job_title = Column(String(150), nullable=True)
    is_active = Column(Boolean, default=True, nullable=False)

    __table_args__ = (
        UniqueConstraint("organization_id", "user_id", name="uq_org_member"),
    )

    organization = relationship("Organization", back_populates="members")
    user = relationship("User", back_populates="organization_memberships")
