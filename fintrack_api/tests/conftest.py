"""
Test configuration and shared fixtures.

Uses in-memory SQLite for fast isolated unit tests.
Firebase Admin SDK initialisation is patched — no credentials file needed.
Integration tests requiring PostgreSQL are marked @pytest.mark.integration.
"""
import asyncio
import os
from typing import AsyncGenerator
from unittest.mock import AsyncMock, MagicMock, patch
import uuid

# ── Load test environment BEFORE any app imports ─────────────────────────────
os.environ.setdefault("APP_ENV", "test")
os.environ.setdefault("DATABASE_URL", "sqlite+aiosqlite:///:memory:")
os.environ.setdefault("REDIS_URL", "redis://localhost:6379/0")
os.environ.setdefault(
    "JWT_SECRET_KEY",
    "test-secret-key-for-unit-tests-only-32-chars-min",
)
os.environ.setdefault("JWT_ALGORITHM", "HS256")
os.environ.setdefault("JWT_ACCESS_TOKEN_EXPIRE_MINUTES", "15")
os.environ.setdefault("JWT_REFRESH_TOKEN_EXPIRE_DAYS", "30")
os.environ.setdefault("FIREBASE_CREDENTIALS_PATH", "./fake-firebase.json")
os.environ.setdefault("FIREBASE_PROJECT_ID", "fintrack-test")
os.environ.setdefault("CORS_ORIGINS", "http://localhost:3000")

# ── Patch Firebase init before app.core.firebase is imported ─────────────────
_firebase_patch = patch("firebase_admin.initialize_app")
_firebase_patch.start()

_cred_patch = patch("firebase_admin.credentials.Certificate", return_value=MagicMock())
_cred_patch.start()

_apps_patch = patch("firebase_admin._apps", {"[DEFAULT]": MagicMock()})
_apps_patch.start()

import pytest
import pytest_asyncio
from httpx import ASGITransport, AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine

from app.core.database import Base, get_db
from app.main import app
from app.models.user import User

TEST_DATABASE_URL = "sqlite+aiosqlite:///:memory:"


@pytest.fixture(scope="session")
def event_loop():
    loop = asyncio.get_event_loop_policy().new_event_loop()
    yield loop
    loop.close()


@pytest_asyncio.fixture(scope="function")
async def db_engine():
    engine = create_async_engine(TEST_DATABASE_URL, echo=False)
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    yield engine
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.drop_all)
    await engine.dispose()


@pytest_asyncio.fixture(scope="function")
async def db_session(db_engine) -> AsyncGenerator[AsyncSession, None]:
    session_factory = async_sessionmaker(db_engine, expire_on_commit=False)
    async with session_factory() as session:
        yield session


@pytest_asyncio.fixture(scope="function")
async def client(db_session: AsyncSession) -> AsyncGenerator[AsyncClient, None]:
    """HTTP test client with DB + Redis dependencies overridden."""

    async def override_get_db():
        yield db_session

    app.dependency_overrides[get_db] = override_get_db

    with patch("app.core.redis.redis_client") as mock_redis:
        mock_redis.setex = AsyncMock(return_value=True)
        mock_redis.get = AsyncMock(return_value=None)
        mock_redis.delete = AsyncMock(return_value=1)
        mock_redis.exists = AsyncMock(return_value=0)

        async with AsyncClient(
            transport=ASGITransport(app=app), base_url="http://test"
        ) as ac:
            yield ac

    app.dependency_overrides.clear()


@pytest_asyncio.fixture
async def test_user(db_session: AsyncSession) -> User:
    """Pre-seeded user for tests that need an existing account."""
    user = User(
        id=uuid.uuid4(),
        firebase_uid="test_firebase_uid_123",
        email="test@fintrack.app",
        phone=None,
        full_name="Test User",
        auth_provider="google",
    )
    db_session.add(user)
    await db_session.commit()
    await db_session.refresh(user)
    return user
