from datetime import datetime, timezone
from sqlalchemy import Column, String, Float, DateTime, Date
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class EmissionFactor(BaseModel):
    __tablename__ = "emission_factors"

    category = Column(String(50), nullable=False, index=True)  # transportation, electricity, etc.
    activity_type = Column(String(50), nullable=False, index=True)  # car, bus, train, grid_electricity, etc.
    unit = Column(String(20), nullable=False)  # km, kWh
    factor = Column(Float, nullable=False)  # kg CO2e per unit
    factor_unit = Column(String(50), nullable=False)  # kg_co2e_per_km, kg_co2e_per_kwh
    source = Column(String(100), nullable=False)  # e.g., "DEFRA 2024 / GHG Protocol"
    region = Column(String(50), nullable=False, default="GLOBAL")  # GLOBAL, UK, US, etc.
    valid_from = Column(DateTime(timezone=True), default=lambda: datetime.now(timezone.utc), nullable=False)
    valid_to = Column(DateTime(timezone=True), nullable=True)

    activities = relationship("PersonalActivity", back_populates="emission_factor")
