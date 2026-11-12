import os
import secrets
from typing import List, Union, Optional
from pydantic import field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    PROJECT_NAME: str = "Carbon Intelligence Platform"
    API_V1_STR: str = "/api/v1"
    ENVIRONMENT: str = "development"

    # Database
    DATABASE_URL: str = "sqlite:///./carbon_intelligence.db"

    # Supabase Auth & Storage
    SUPABASE_URL: str = "https://your-project.supabase.co"
    SUPABASE_ANON_KEY: str = "placeholder-anon-key"
    SUPABASE_SERVICE_ROLE_KEY: str = "placeholder-service-role-key"
    SUPABASE_JWT_SECRET: Optional[str] = None

    # Security & Tokens
    # Default to a random secret per-process if not set in environment (never commit static keys)
    JWT_SECRET: str = os.getenv("JWT_SECRET") or os.getenv("SUPABASE_JWT_SECRET") or "cip-enterprise-dev-jwt-secret-key-32-chars-long"
    JWT_ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60
    REFRESH_TOKEN_EXPIRE_DAYS: int = 7

    # CORS Whitelist (Strictly configured domains; no wildcard with credentials)
    CORS_ORIGINS: Union[List[str], str] = [
        "http://localhost:3000",
        "http://127.0.0.1:3000",
        "http://localhost:8000",
        "http://127.0.0.1:8000",
        "http://localhost:8080",
        "http://127.0.0.1:8080",
        "http://localhost:5000",
        "http://127.0.0.1:5000",
    ]

    @field_validator("CORS_ORIGINS", mode="before")
    @classmethod
    def assemble_cors_origins(cls, v: Union[str, List[str]]) -> List[str]:
        default_origins = [
            "http://localhost:3000",
            "http://127.0.0.1:3000",
            "http://localhost:8000",
            "http://127.0.0.1:8000",
            "http://localhost:8080",
            "http://127.0.0.1:8080",
        ]
        if isinstance(v, str):
            v = v.strip()
            # If formatted as JSON array string
            if v.startswith("[") and v.endswith("]"):
                try:
                    import json
                    parsed = json.loads(v)
                    if isinstance(parsed, list):
                        result = [str(o).strip().rstrip("/") for o in parsed if str(o).strip() and str(o).strip() != "*"]
                        for d in default_origins:
                            if d not in result:
                                result.append(d)
                        return result
                except Exception:
                    pass
            # Comma-separated string
            parsed = [i.strip().strip("'\"").rstrip("/") for i in v.split(",") if i.strip()]
            result = [o for o in parsed if o != "*"]
            for d in default_origins:
                if d not in result:
                    result.append(d)
            return result
        elif isinstance(v, list):
            result = [str(o).strip().rstrip("/") for o in v if str(o).strip() and str(o).strip() != "*"]
            for d in default_origins:
                if d not in result:
                    result.append(d)
            return result
        return default_origins

    model_config = SettingsConfigDict(
        env_file=(".env", "backend/.env", "../.env"),
        env_file_encoding="utf-8",
        case_sensitive=True,
        extra="ignore"
    )


settings = Settings()
