from datetime import datetime, timedelta, timezone
from sqlalchemy import Column, String, Float, Boolean, DateTime
from app.models.base import BaseModel


class CarbonPrice(BaseModel):
    """
    Authoritative regional carbon pricing and carbon taxation metrics.
    Refreshed at least once every 24 hours per US-02 requirements.
    """
    __tablename__ = "carbon_prices"

    region = Column(String(20), unique=True, index=True, nullable=False)
    pricing_scheme = Column(String(150), nullable=False)
    price_per_tco2e = Column(Float, nullable=False)  # Price in local currency
    currency = Column(String(10), default="USD", nullable=False)
    price_usd = Column(Float, nullable=False)  # Normalized USD price for comparative correlation
    change_24h_percent = Column(Float, default=0.0, nullable=False)
    volatility_index = Column(String(20), default="Moderate", nullable=False)
    effective_tax_rate_scope1 = Column(Float, default=1.0, nullable=False)  # Direct liability
    effective_tax_rate_scope2 = Column(Float, default=0.75, nullable=False)  # Energy surcharge pass-through
    effective_tax_rate_scope3 = Column(Float, default=0.15, nullable=False)  # Supply chain CBAM / exposure
    last_refreshed_at = Column(DateTime(timezone=True), default=lambda: datetime.now(timezone.utc), nullable=False)
    data_source = Column(String(255), nullable=False)
    is_active = Column(Boolean, default=True, nullable=False)

    def is_stale(self, max_age_hours: int = 24) -> bool:
        """Check if price data is older than the required 24-hour freshness SLA."""
        if not self.last_refreshed_at:
            return True
        refreshed_at = self.last_refreshed_at
        if refreshed_at.tzinfo is None:
            refreshed_at = refreshed_at.replace(tzinfo=timezone.utc)
        return datetime.now(timezone.utc) - refreshed_at > timedelta(hours=max_age_hours)
