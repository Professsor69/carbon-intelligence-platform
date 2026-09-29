import enum
from datetime import datetime, timezone
from sqlalchemy import Column, String, Boolean, Enum, ForeignKey, Text, DateTime
from sqlalchemy.orm import relationship
from app.models.base import BaseModel
from app.models.organization import EnterpriseRole


class InvitationStatus(str, enum.Enum):
    PENDING = "pending"
    ACCEPTED = "accepted"
    EXPIRED = "expired"
    REVOKED = "revoked"


class Workspace(BaseModel):
    __tablename__ = "workspaces"

    organization_id = Column(
        String(36),
        ForeignKey("organizations.id", ondelete="CASCADE"),
        nullable=False,
        index=True
    )
    name = Column(String(255), nullable=False)
    slug = Column(String(255), nullable=False)
    description = Column(Text, nullable=True)
    is_default = Column(Boolean, default=False, nullable=False)

    organization = relationship("Organization", back_populates="workspaces")


class Invitation(BaseModel):
    __tablename__ = "invitations"

    organization_id = Column(
        String(36),
        ForeignKey("organizations.id", ondelete="CASCADE"),
        nullable=False,
        index=True
    )
    email = Column(String(255), nullable=False, index=True)
    role = Column(Enum(EnterpriseRole), default=EnterpriseRole.VIEWER, nullable=False)
    token = Column(String(128), unique=True, index=True, nullable=False)
    status = Column(Enum(InvitationStatus), default=InvitationStatus.PENDING, nullable=False)
    expires_at = Column(DateTime(timezone=True), nullable=False)

    organization = relationship("Organization", back_populates="invitations")
