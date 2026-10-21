from fastapi import APIRouter
from app.api.v1.auth import router as auth_router
from app.api.v1.users import router as users_router
from app.api.v1.organizations import router as org_router
from app.api.v1.personal import router as personal_router
from app.api.v1.ai import router as ai_router
from app.api.v1.financial import router as financial_router
from app.api.v1.hotspots import router as hotspots_router

api_v1_router = APIRouter()

api_v1_router.include_router(auth_router, prefix="/auth", tags=["Authentication"])
api_v1_router.include_router(users_router, prefix="/users", tags=["Users"])
api_v1_router.include_router(org_router, prefix="/organizations", tags=["Organizations"])
api_v1_router.include_router(personal_router, prefix="/personal", tags=["Personal Carbon"])
api_v1_router.include_router(ai_router, prefix="/ai", tags=["AI Recommendations"])
api_v1_router.include_router(financial_router, prefix="/enterprise/financial", tags=["Enterprise Financial"])
api_v1_router.include_router(hotspots_router, prefix="/enterprise/hotspots", tags=["Enterprise Hotspots"])

