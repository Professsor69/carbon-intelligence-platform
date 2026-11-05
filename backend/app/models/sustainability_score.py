"""
Personal Sustainability Score Model (US-09-P: Personal Sustainability Scoring)
==============================================================================
Maintains historical and current sustainability scores (0-100, A-F) with
transparent factor attribution for individual carbon tracker accounts.
"""

from sqlalchemy import Column, String, Integer, Float, Date, Text, Boolean, ForeignKey, Index, JSON
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class PersonalSustainabilityScore(BaseModel):
    __tablename__ = "personal_sustainability_scores"

    user_id = Column(
        String(36),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    score = Column(Integer, nullable=False)  # 0 to 100
    grade = Column(String(5), nullable=False)  # A+, A, B, C, D, F
    is_provisional = Column(Boolean, nullable=False, default=False)
    
    # Reporting period
    period_date = Column(Date, nullable=False, index=True)
    
    # 4 Core Scoring Pillars (Sum to 100 max)
    emissions_performance_score = Column(Float, nullable=False, default=0.0)  # max 40
    reduction_trend_score = Column(Float, nullable=False, default=0.0)        # max 30
    activity_efficiency_score = Column(Float, nullable=False, default=0.0)    # max 15
    tracking_consistency_score = Column(Float, nullable=False, default=0.0)   # max 15
    
    explanation = Column(Text, nullable=True)
    breakdown_json = Column(JSON, nullable=True)

    # Relationships
    user = relationship("User", backref="sustainability_scores")

    __table_args__ = (
        Index("ix_personal_scores_user_date", "user_id", "period_date"),
    )
