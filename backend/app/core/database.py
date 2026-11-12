from sqlalchemy import create_engine
from sqlalchemy.orm import declarative_base, sessionmaker, Session
from app.core.config import settings

from sqlalchemy.pool import NullPool

# Configure engine based on driver
connect_args = {}
engine_kwargs = {"pool_pre_ping": True}
db_url = settings.DATABASE_URL

if db_url.startswith("sqlite"):
    connect_args = {"check_same_thread": False}
    engine_kwargs["poolclass"] = NullPool
else:
    # Ensure psycopg2 driver is used for PostgreSQL connections
    if db_url.startswith("postgres://"):
        db_url = db_url.replace("postgres://", "postgresql+psycopg2://", 1)
    elif db_url.startswith("postgresql://") and not db_url.startswith("postgresql+"):
        db_url = db_url.replace("postgresql://", "postgresql+psycopg2://", 1)

    # 10s connect timeout prevents application hang on network/DNS resolution issues
    connect_args.setdefault("connect_timeout", 10)
    # Recycle connections periodically to prevent stale connections on Supabase pooler
    engine_kwargs.setdefault("pool_recycle", 300)
    engine_kwargs.setdefault("pool_pre_ping", True)

engine = create_engine(
    db_url,
    connect_args=connect_args,
    **engine_kwargs,
)

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

Base = declarative_base()


def get_db():
    db: Session = SessionLocal()
    try:
        yield db
    finally:
        db.close()
