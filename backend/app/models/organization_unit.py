import enum
from sqlalchemy import Column, String, Integer, Text, ForeignKey, Enum as SQLEnum, Index
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class OrganizationUnitType(str, enum.Enum):
    SUBSIDIARY = "SUBSIDIARY"
    LOCATION = "LOCATION"
    DEPARTMENT = "DEPARTMENT"
    TEAM = "TEAM"


class OrganizationUnit(BaseModel):
    __tablename__ = "organization_units"

    organization_id = Column(
        String(36),
        ForeignKey("organizations.id", ondelete="CASCADE"),
        nullable=False,
        index=True
    )
    parent_id = Column(
        String(36),
        ForeignKey("organization_units.id", ondelete="CASCADE"),
        nullable=True,
        index=True
    )
    name = Column(String(255), nullable=False)
    code = Column(String(100), nullable=True)
    unit_type = Column(SQLEnum(OrganizationUnitType), nullable=False)
    hierarchy_level = Column(Integer, default=1, nullable=False)
    country = Column(String(100), nullable=True)
    city = Column(String(100), nullable=True)
    description = Column(Text, nullable=True)
    metadata_json = Column(Text, nullable=True)

    # Relationships
    organization = relationship("Organization", back_populates="units")
    parent = relationship("OrganizationUnit", remote_side="OrganizationUnit.id", back_populates="children")
    children = relationship("OrganizationUnit", back_populates="parent", cascade="all, delete-orphan")
    members = relationship("OrganizationMember", back_populates="scoped_unit")

    __table_args__ = (
        Index("ix_org_units_org_type", "organization_id", "unit_type"),
        Index("ix_org_units_parent", "organization_id", "parent_id"),
    )
