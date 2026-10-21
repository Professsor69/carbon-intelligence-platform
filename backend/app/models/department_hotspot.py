import uuid
from sqlalchemy import Column, String, Float, DateTime, ForeignKey, Index, Text, func
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class DepartmentOperationalData(BaseModel):
    __tablename__ = "department_operational_data"

    organization_id = Column(
        String(36),
        ForeignKey("organizations.id", ondelete="CASCADE"),
        nullable=True,
        index=True
    )
    department = Column(String(100), nullable=False, index=True)
    facility = Column(String(100), nullable=True)
    activity_name = Column(String(150), nullable=False, index=True)
    category = Column(String(50), nullable=False)  # Combustion, Electricity, Transportation, etc.
    scope = Column(String(20), nullable=False)     # Scope 1, Scope 2, Scope 3
    emissions_tco2e = Column(Float, nullable=False)
    period = Column(String(50), nullable=True, default="2026")
    data_source = Column(String(100), nullable=True, default="CSV Upload")
    notes = Column(Text, nullable=True)

    __table_args__ = (
        Index("ix_dept_ops_org_dept", "organization_id", "department"),
    )
