"""Forwarding module so both `uvicorn main:app` and `uvicorn app.main:app` work seamlessly."""
try:
    from main import app, lifespan
except ImportError:
    from backend.main import app, lifespan

__all__ = ["app", "lifespan"]
