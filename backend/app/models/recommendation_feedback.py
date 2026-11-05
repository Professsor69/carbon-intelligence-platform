"""
Recommendation Feedback Model (US-07: Relevance Feedback AC-07-05 / FR-07-08)
==============================================================================
Records user relevance ratings and quality feedback on AI-generated recommendations.
"""

from sqlalchemy import Column, String, Integer, Boolean, Text, ForeignKey, Index
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class RecommendationFeedback(BaseModel):
    __tablename__ = "recommendation_feedback"

    user_id = Column(
        String(36),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    recommendation_key = Column(String(120), nullable=False, index=True)
    is_relevant = Column(Boolean, nullable=False, default=True)  # True = relevant (thumbs up), False = not relevant
    rating_score = Column(Integer, nullable=True)  # Optional 1-5 scale
    feedback_text = Column(Text, nullable=True)

    # Relationships
    user = relationship("User", backref="recommendation_feedbacks")

    __table_args__ = (
        Index("ix_rec_feedback_user_key", "user_id", "recommendation_key"),
    )
