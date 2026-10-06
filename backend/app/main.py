"""Forwarding module so both `uvicorn main:app` and `uvicorn app.main:app` work seamlessly."""
from main import app, lifespan

__all__ = ["app", "lifespan"]
