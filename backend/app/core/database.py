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
elif db_url.startswith("postgresql://"):
    # SQLAlchemy 2.0 defaults postgresql:// to psycopg (v3). Ensure psycopg2 binary driver is used.
    db_url = db_url.replace("postgresql://", "postgresql+psycopg2://", 1)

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
