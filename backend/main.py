import sys
import asyncio
import logging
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
from app.services.software_footprint_service import SoftwareFootprintService

logger = logging.getLogger("uvicorn.error")


async def run_daily_software_footprint_scheduler():
    """Daily scheduled background job that recalculates emissions from latest saved measurements."""
    logger.info("Software Footprint daily background recalculation scheduler started.")
    while True:
        try:
            from app.core.database import SessionLocal
            db = SessionLocal()
            try:
                count = SoftwareFootprintService.recalculate_all_resources(db)
                logger.info(f"Daily software footprint sync executed successfully: {count} resources updated.")
            finally:
                db.close()
        except asyncio.CancelledError:
            logger.info("Software Footprint scheduler cancelled.")
            break
        except Exception as e:
            logger.warning(f"Error during scheduled software footprint recalculation: {e}")

        # Sleep for 24 hours (86400 seconds)
        try:
            await asyncio.sleep(86400)
        except asyncio.CancelledError:
            break


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Ensure all tables (including software footprint) exist
    try:
        Base.metadata.create_all(bind=engine)
    except Exception as e:
        logger.warning(f"Table initialization notice: {e}")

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
        logger.warning(f"Database baseline initialization notice: {e}")

    # Start scheduled daily background job for software footprint
    scheduler_task = asyncio.create_task(run_daily_software_footprint_scheduler())

    yield

    # Cleanup background scheduler on app shutdown
    scheduler_task.cancel()
    try:
        await scheduler_task
    except asyncio.CancelledError:
        pass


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
