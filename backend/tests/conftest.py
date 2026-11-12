import os

# Default to SQLite for offline test runs if not explicitly overridden
if "TEST_DATABASE_URL" in os.environ:
    os.environ["DATABASE_URL"] = os.environ["TEST_DATABASE_URL"]
elif not os.environ.get("USE_REMOTE_DB_FOR_TESTS"):
    os.environ["DATABASE_URL"] = "sqlite:///./test_carbon_intelligence.db"

