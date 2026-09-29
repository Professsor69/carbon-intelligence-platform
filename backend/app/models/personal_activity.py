from sqlalchemy import Column, String, Float, Date, ForeignKey, Index, JSON
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class PersonalActivity(BaseModel):
    __tablename__ = "personal_activities"

    user_id = Column(
        String(36),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True
    )
    activity_date = Column(Date, nullable=False, index=True)
    category = Column(String(50), nullable=False)  # transportation, electricity
    activity_type = Column(String(50), nullable=False)  # car, motorcycle, bus, train, metro, bicycle, walking, grid_electricity
    amount = Column(Float, nullable=False)
    unit = Column(String(20), nullable=False)  # km, kWh
    emission_factor_id = Column(
        String(36),
        ForeignKey("emission_factors.id", ondelete="SET NULL"),
        nullable=True
    )
    calculated_emissions_kg = Column(Float, nullable=False)
    activity_metadata = Column(JSON, nullable=True)

    # Relationships
    user = relationship("User", backref="personal_activities")
    emission_factor = relationship("EmissionFactor", back_populates="activities")

    __table_args__ = (
        Index("ix_personal_activities_user_date", "user_id", "activity_date"),
    )
