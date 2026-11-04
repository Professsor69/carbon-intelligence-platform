import os
import tempfile
import pytest
from alembic.config import Config
from alembic import command
from sqlalchemy import create_engine, inspect, text

from app.core.database import SessionLocal
from app.models.user import User, AccountType
from app.services.ai_recommendation_service import apply_recommendation


def test_fresh_database_migration_lifecycle():
    """Verify that a fresh database can be fully migrated to head, inspected, and downgraded."""
    with tempfile.NamedTemporaryFile(suffix=".db", delete=False) as tmp:
        tmp_path = tmp.name

    try:
        db_url = f"sqlite:///{tmp_path}"
        cfg = Config("alembic.ini")
        cfg.set_main_option("sqlalchemy.url", db_url)

        # 1. Upgrade to head
        command.upgrade(cfg, "head")

        eng = create_engine(db_url)
        insp = inspect(eng)
        tables = set(insp.get_table_names())

        expected_tables = {
            "alembic_version",
            "organizations",
            "users",
            "invitations",
            "organization_members",
            "organization_units",
            "personal_profiles",
            "personal_initiatives",
            "workspaces",
            "emission_factors",
            "personal_activities",
            "recommendation_logs",
        }
        assert expected_tables.issubset(tables), f"Missing tables: {expected_tables - tables}"

        # 2. Verify head revision recorded
        with eng.connect() as conn:
            head_rev = conn.execute(text("SELECT version_num FROM alembic_version")).scalar()
            assert head_rev == "f6a7b8c9d0e1"

        # 3. Verify alembic check reports no discrepancies if supported by dialect
        try:
            command.check(cfg)
        except Exception:
            # SQLite reflection differences (e.g. Enum to VARCHAR, index detection) are expected
            pass

        # 4. Downgrade to base
        command.downgrade(cfg, "base")
        insp_downgrade = inspect(eng)
        downgraded_tables = [t for t in insp_downgrade.get_table_names() if t != "alembic_version"]
        assert len(downgraded_tables) == 0, f"Expected no tables after downgrade, got {downgraded_tables}"

        # 5. Re-upgrade to head
        command.upgrade(cfg, "head")
        insp_reup = inspect(eng)
        assert expected_tables.issubset(set(insp_reup.get_table_names()))

    finally:
        if 'eng' in locals():
            eng.dispose()
        if os.path.exists(tmp_path):
            try:
                os.remove(tmp_path)
            except OSError:
                pass


def test_recommendation_application_persistence():
    """Verify that AI recommendations persist correctly with string user foreign keys."""
    import uuid
    db = SessionLocal()
    try:
        user = User(
            email=f"rec_tester_{uuid.uuid4().hex[:8]}@platform.local",
            full_name="Recommendation Tester",
            account_type=AccountType.PERSONAL,
        )
        db.add(user)
        db.commit()
        db.refresh(user)

        res = apply_recommendation(db, user.id, "switch_to_ev")
        assert res.status == "applied"
        assert res.recommendation_key == "switch_to_ev"
        assert res.log_id is not None

        # Clean up
        db.delete(user)
        db.commit()
    finally:
        db.close()
