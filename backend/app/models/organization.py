import enum
from sqlalchemy import Column, String, Boolean, Enum as SQLEnum, ForeignKey, Text, UniqueConstraint
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class EnterpriseRole(str, enum.Enum):
    ORG_ADMIN = "ORG_ADMIN"
    ADMIN = "ADMIN"  # Backward compatibility
    SUSTAINABILITY_MANAGER = "SUSTAINABILITY_MANAGER"
    ANALYST = "ANALYST"  # Backward compatibility
    FACILITY_MANAGER = "FACILITY_MANAGER"
    AUDITOR = "AUDITOR"
    VIEWER = "VIEWER"


class OrganizationStructureType(str, enum.Enum):
    SIMPLE = "SIMPLE"        # Company -> Department -> Employees
    ADVANCED = "ADVANCED"    # Company -> Subsidiary -> Location -> Department -> Team
    CONSOLIDATED = "CONSOLIDATED"


class ConsolidationMethod(str, enum.Enum):
    OPERATIONAL_CONTROL = "OPERATIONAL_CONTROL"
    FINANCIAL_CONTROL = "FINANCIAL_CONTROL"
    EQUITY_SHARE = "EQUITY_SHARE"


class Organization(BaseModel):
    __tablename__ = "organizations"

    name = Column(String(255), nullable=False)
    slug = Column(String(255), unique=True, index=True, nullable=False)
    website = Column(String(255), nullable=True)
    industry = Column(String(100), nullable=True)
    country = Column(String(100), nullable=True, default="India")
    organization_size = Column(String(50), nullable=True)
    phone = Column(String(50), nullable=True)
    structure_type = Column(SQLEnum(OrganizationStructureType), default=OrganizationStructureType.SIMPLE, nullable=False)
    consolidation_method = Column(SQLEnum(ConsolidationMethod), default=ConsolidationMethod.OPERATIONAL_CONTROL, nullable=False)
    reporting_currency = Column(String(10), default="INR", nullable=False)
    reporting_year_start = Column(String(10), default="04-01", nullable=False)
    sustainability_objectives = Column(Text, nullable=True)
    carbon_accounting_needs = Column(Text, nullable=True)
    reporting_frameworks = Column(String(255), nullable=True)

    # Relationships
    members = relationship(
        "OrganizationMember",
        back_populates="organization",
        cascade="all, delete-orphan"
    )
    units = relationship(
        "OrganizationUnit",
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
    role = Column(SQLEnum(EnterpriseRole), default=EnterpriseRole.VIEWER, nullable=False)
    scoped_unit_id = Column(
        String(36),
        ForeignKey("organization_units.id", ondelete="SET NULL"),
        nullable=True,
        index=True
    )
    job_title = Column(String(150), nullable=True)
    is_active = Column(Boolean, default=True, nullable=False)
    invited_by = Column(
        String(36),
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True
    )

    __table_args__ = (
        UniqueConstraint("organization_id", "user_id", name="uq_org_member"),
    )

    organization = relationship("Organization", back_populates="members")
    user = relationship("User", back_populates="organization_memberships", foreign_keys=[user_id])
    scoped_unit = relationship("OrganizationUnit", back_populates="members")
    inviter = relationship("User", foreign_keys=[invited_by])
