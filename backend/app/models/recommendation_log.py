"""
RecommendationLog — ORM Model
==============================
Task-701 / US-7: Tracks a user's intent to follow an AI-generated
recommendation (the "Apply" action from the UI card).

When a user clicks "Apply" on a recommendation card, a row is inserted
here. This row is the anchor for future impact measurement (FR-AI-007).

Table: recommendation_logs
"""

import uuid
import enum
from datetime import datetime, timezone

from sqlalchemy import Column, DateTime, Enum, Float, ForeignKey, Index, String, Text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship

from app.models.base import BaseModel


class RecommendationStatus(str, enum.Enum):
    APPLIED = "applied"
    COMPLETED = "completed"
    DISMISSED = "dismissed"


class RecommendationLog(BaseModel):
    """
    Persists a user's intent to follow a specific AI recommendation.

    Lifecycle
    ---------
    applied   → user clicked Apply; system begins tracking impact
    completed → user self-reported completion (future phase)
    dismissed → user dismissed the card (future phase)
    """

    __tablename__ = "recommendation_logs"

    # ── Foreign key ────────────────────────────────────────────────────────
    user_id = Column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
    )

    # ── Recommendation identity ────────────────────────────────────────────
    # Stable slug, e.g. "reduce_car_usage", "switch_to_ev", "reduce_electricity"
    recommendation_key = Column(String(120), nullable=False)

    # Human-readable snapshot of the title at apply-time
    recommendation_title = Column(String(255), nullable=False)

    # Category targeted, e.g. "transportation" or "electricity"
    category = Column(String(80), nullable=True)

    # Estimated annual CO₂e saving in kg at the time the card was shown
    estimated_saving_kg_co2e = Column(Float, nullable=True)

    # ── Status ────────────────────────────────────────────────────────────
    status = Column(
        Enum(RecommendationStatus, name="rec_status_enum"),
        nullable=False,
        default=RecommendationStatus.APPLIED,
    )

    # Optional free-text notes (reserved for future UX)
    notes = Column(Text, nullable=True)

    # applied_at is handled by BaseModel's created_at; added explicit col
    # for clarity / direct queries without aliasing.
    applied_at = Column(
        DateTime(timezone=True),
        nullable=False,
        default=lambda: datetime.now(timezone.utc),
    )

    # ── Relationships ─────────────────────────────────────────────────────
    user = relationship("User", back_populates="recommendation_logs")

    # ── Indexes ───────────────────────────────────────────────────────────
    __table_args__ = (
        Index("ix_rec_logs_user_id", "user_id"),
        Index("ix_rec_logs_user_key", "user_id", "recommendation_key"),
        Index("ix_rec_logs_status", "status"),
    )

    def __repr__(self) -> str:
        return (
            f"<RecommendationLog user={self.user_id} "
            f"key={self.recommendation_key!r} status={self.status!r}>"
        )
