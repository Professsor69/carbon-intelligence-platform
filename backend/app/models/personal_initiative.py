"""
Personal Initiative Model (US-10-P: Personal Reduction Attribution Tracking)
=============================================================================
Stores user-initiated sustainability lifestyle changes and serves as the
anchor for before-and-after emission trend analysis.
"""

from sqlalchemy import Column, String, Float, Date, Text, ForeignKey, Index, JSON
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class PersonalInitiative(BaseModel):
    __tablename__ = "personal_initiatives"

    user_id = Column(
        String(36),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    title = Column(String(255), nullable=False)
    description = Column(Text, nullable=True)
    start_date = Column(Date, nullable=False, index=True)
    category = Column(String(50), nullable=False, default="transportation")  # transportation, electricity, diet, energy
    
    # Optional link to US-07 recommendation (AC-10-05)
    recommendation_key = Column(String(120), nullable=True, index=True)
    
    target_reduction_percentage = Column(Float, nullable=False, default=20.0)
    status = Column(String(30), nullable=False, default="active")  # active, completed, evaluating
    
    # Cached attribution metrics computed from before/after activity windows
    baseline_daily_kg_co2e = Column(Float, nullable=True)
    post_daily_kg_co2e = Column(Float, nullable=True)
    estimated_daily_saving_kg = Column(Float, nullable=True)
    estimated_annual_saving_kg = Column(Float, nullable=True)
    percentage_reduction = Column(Float, nullable=True)
    attribution_confidence = Column(Float, nullable=True)  # e.g., 0.85
    
    metadata_json = Column(JSON, nullable=True)

    # Relationships
    user = relationship("User", back_populates="personal_initiatives")

    __table_args__ = (
        Index("ix_personal_initiatives_user_date", "user_id", "start_date"),
        Index("ix_personal_initiatives_user_status", "user_id", "status"),
    )
