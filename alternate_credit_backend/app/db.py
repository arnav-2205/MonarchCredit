"""SQLAlchemy session/engine for the auth database (`credit_auth_db`).

Reads connection settings from environment variables so the same code works
against the local Docker MySQL container or any external MySQL instance.

Defaults match the credentials baked into ``docker-compose.yml`` and the
init SQL scripts under ``sql/init/``.
"""

from __future__ import annotations

import os

from dotenv import load_dotenv
from sqlalchemy import create_engine
from sqlalchemy.orm import declarative_base, sessionmaker

load_dotenv()


# The auth tables live in their own MySQL database. The audit/ML pipeline uses
# a *different* database (``auditdb``) — keep the host/user/password the same
# but allow the auth DB name to be overridden independently if needed.
DB_HOST = os.getenv("DB_HOST", "localhost")
DB_PORT = os.getenv("DB_PORT", "3306")
DB_USER = os.getenv("DB_USER", "root")
DB_PASSWORD = os.getenv("DB_PASSWORD", "aryan123")
AUTH_DB_NAME = os.getenv("AUTH_DB_NAME", "credit_auth_db")

DATABASE_URL = (
    f"mysql+pymysql://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{AUTH_DB_NAME}"
    f"?charset=utf8mb4"
)

engine = create_engine(
    DATABASE_URL,
    echo=False,
    pool_pre_ping=True,
    pool_recycle=3600,
)

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()


def get_db():
    """FastAPI dependency that yields a request-scoped SQLAlchemy session."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def init_db() -> None:
    """Create all SQLAlchemy-mapped tables if they don't already exist.

    Importing ``app.models`` here (and not at module load time) avoids a
    circular import between ``app.db`` and ``app.models.user_models``.
    """
    import app.models  # noqa: F401  - registers models on Base.metadata

    Base.metadata.create_all(bind=engine)
