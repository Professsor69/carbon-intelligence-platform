from fastapi import APIRouter
from app.api.v1.auth import router as auth_router
from app.api.v1.users import router as users_router
from app.api.v1.organizations import router as org_router
from app.api.v1.activities import router as activities_router
from app.api.v1.ingestion import router as ingestion_router
from app.api.v1.factors import router as factors_router
from app.api.v1.personal import router as personal_router
from app.api.v1.ai import router as ai_router
from app.api.v1.accounting import router as accounting_router
from app.api.v1.intelligence import router as intelligence_router
from app.api.v1.strategy import router as strategy_router
from app.api.v1.software_footprint import router as software_footprint_router
from app.api.v1.financial import router as financial_router
from app.api.v1.hotspots import router as hotspots_router
from app.api.v1.personal_scenarios import router as personal_scenarios_router
from app.api.v1.personal_scoring import router as personal_scoring_router
from app.api.v1.personal_initiatives import router as personal_initiatives_router

api_v1_router = APIRouter()

api_v1_router.include_router(auth_router, prefix="/auth", tags=["Authentication"])
api_v1_router.include_router(users_router, prefix="/users", tags=["Users"])
api_v1_router.include_router(activities_router, prefix="/organizations", tags=["Activity Records"])
api_v1_router.include_router(ingestion_router, prefix="/organizations", tags=["Data Ingestion"])
api_v1_router.include_router(accounting_router, prefix="/organizations", tags=["Carbon Accounting Engine"])
api_v1_router.include_router(intelligence_router, prefix="/organizations", tags=["Carbon Intelligence & Analytics"])
api_v1_router.include_router(strategy_router, prefix="/organizations", tags=["Decarbonization Strategy & What-If"])
api_v1_router.include_router(software_footprint_router, prefix="/organizations", tags=["Software Footprint Measurement (US-04)"])
api_v1_router.include_router(org_router, prefix="/organizations", tags=["Organizations"])
api_v1_router.include_router(factors_router, prefix="/factors", tags=["Emission Factors"])
api_v1_router.include_router(factors_router, prefix="/emission-factors", tags=["Emission Factors"])
api_v1_router.include_router(personal_router, prefix="/personal", tags=["Personal Carbon"])
api_v1_router.include_router(ai_router, prefix="/ai", tags=["AI Recommendations"])
api_v1_router.include_router(personal_scenarios_router, prefix="/personal/scenarios", tags=["Personal Scenarios"])
api_v1_router.include_router(personal_scoring_router, prefix="/personal/sustainability-score", tags=["Personal Sustainability Score"])
api_v1_router.include_router(personal_initiatives_router, prefix="/personal/initiatives", tags=["Personal Initiatives"])
api_v1_router.include_router(financial_router, prefix="/enterprise/financial", tags=["Enterprise Financial"])
api_v1_router.include_router(hotspots_router, prefix="/enterprise/hotspots", tags=["Enterprise Hotspots"])
