from sqlalchemy import Column, String, ForeignKey, Text
from sqlalchemy.orm import relationship
from app.models.base import BaseModel


class PersonalProfile(BaseModel):
    __tablename__ = "personal_profiles"

    user_id = Column(String(36), ForeignKey("users.id", ondelete="CASCADE"), unique=True, nullable=False, index=True)
    first_name = Column(String(100), nullable=False)
    last_name = Column(String(100), nullable=False)
    country = Column(String(100), nullable=True)
    city = Column(String(100), nullable=True)
    occupation = Column(String(150), nullable=True)
    sustainability_goals = Column(Text, nullable=True)

    user = relationship("User", back_populates="personal_profile")
