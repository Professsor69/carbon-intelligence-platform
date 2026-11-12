import sys
from pathlib import Path
from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

# Ensure backend root directory is in sys.path for reliable module resolution
backend_dir = str(Path(__file__).resolve().parent)
if backend_dir not in sys.path:
    sys.path.insert(0, backend_dir)

from app.core.config import settings
from app.core.database import Base, engine
import app.models  # Ensure all SQLAlchemy models are registered
from app.api.v1.router import api_v1_router


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Avoid creating database tables automatically at startup when migrations manage schema.
    # For SQLite local dev only, initialize tables if needed.
    if settings.DATABASE_URL.startswith("sqlite"):
        try:
            Base.metadata.create_all(bind=engine)
        except Exception as e:
            import logging
            logging.getLogger("uvicorn.error").warning(f"SQLite table initialization notice: {e}")

    # Initialize baseline registry and benchmarks if connected
    from app.core.database import SessionLocal
    from app.services.factor_service import FactorRegistryService
    from app.services.framework_registry import FrameworkRegistryService
    from app.services.financial_service import get_or_refresh_carbon_prices

    try:
        db = SessionLocal()
        try:
            FactorRegistryService.ensure_official_factors_seeded(db)
            FrameworkRegistryService.seed_frameworks_if_empty(db)
            get_or_refresh_carbon_prices(db)
        finally:
            db.close()
    except Exception as e:
        import logging
        logging.getLogger("uvicorn.error").warning(f"Database baseline initialization notice: {e}")

    yield


app = FastAPI(
    title=settings.PROJECT_NAME,
    openapi_url=f"{settings.API_V1_STR}/openapi.json",
    docs_url=f"{settings.API_V1_STR}/docs",
    redoc_url=f"{settings.API_V1_STR}/redoc",
    lifespan=lifespan,
)

# Set up CORS with support for development origins, dynamic local dev ports, and all methods/headers
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS,
    allow_origin_regex=r"^https?://(localhost|127\.0\.0\.1|10\.0\.2\.2)(:[0-9]+)?$",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include API v1 Router
app.include_router(api_v1_router, prefix=settings.API_V1_STR)


@app.get("/health", tags=["Health"])
def health_check():
    return {
        "status": "healthy",
        "service": "Carbon Intelligence Platform Backend API",
        "environment": settings.ENVIRONMENT,
    }


@app.get("/", tags=["Root"])
def root():
    return {
        "message": "Welcome to Carbon Intelligence Platform API",
        "docs": f"{settings.API_V1_STR}/docs",
    }


if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
