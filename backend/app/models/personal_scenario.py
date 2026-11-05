"""
Personal Scenario Model (US-06-P: Personal What-If Scenario Simulation)
========================================================================
Persists user-customized what-if scenario configurations and comparisons
completely isolated from actual historical activity records.
"""

from sqlalchemy import Column, String, Float, Boolean, Text, ForeignKey, Index, JSON
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class PersonalScenario(BaseModel):
    __tablename__ = "personal_scenarios"

    user_id = Column(
        String(36),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    name = Column(String(100), nullable=False)
    description = Column(Text, nullable=True)
    
    # Lever inputs (car_km_daily, car_fuel_type, public_transit_days, etc.)
    variables_json = Column(JSON, nullable=False)
    
    # Pre-calculated simulation metrics
    baseline_emissions_kg_day = Column(Float, nullable=False)
    projected_emissions_kg_day = Column(Float, nullable=False)
    daily_reduction_kg = Column(Float, nullable=False)
    percentage_reduction = Column(Float, nullable=False)
    annual_savings_usd = Column(Float, nullable=False, default=0.0)
    five_year_savings_usd = Column(Float, nullable=False, default=0.0)
    
    is_favorite = Column(Boolean, nullable=False, default=False)
    is_baseline = Column(Boolean, nullable=False, default=False)

    # Relationships
    user = relationship("User", backref="personal_scenarios")

    __table_args__ = (
        Index("ix_personal_scenarios_user", "user_id"),
    )
