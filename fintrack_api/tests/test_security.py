"""Unit tests for JWT security utilities."""
import time
from datetime import UTC, datetime, timedelta

import pytest
from jose import JWTError, jwt

from app.core.config import settings
from app.core.security import (
    create_access_token,
    create_refresh_token,
    decode_access_token,
)


class TestCreateAccessToken:
    def test_creates_valid_jwt(self):
        token = create_access_token(subject="user-uuid-123")
        assert isinstance(token, str)
        assert len(token) > 0

    def test_contains_correct_subject(self):
        user_id = "550e8400-e29b-41d4-a716-446655440000"
        token = create_access_token(subject=user_id)
        payload = decode_access_token(token)
        assert payload["sub"] == user_id

    def test_contains_type_access(self):
        token = create_access_token(subject="user-123")
        payload = decode_access_token(token)
        assert payload["type"] == "access"

    def test_contains_jti(self):
        token = create_access_token(subject="user-123")
        payload = decode_access_token(token)
        assert "jti" in payload
        assert len(payload["jti"]) > 0

    def test_extra_claims_merged(self):
        token = create_access_token(subject="user-123", extra_claims={"role": "admin"})
        payload = decode_access_token(token)
        assert payload["role"] == "admin"

    def test_expiry_set_correctly(self):
        token = create_access_token(subject="user-123")
        payload = decode_access_token(token)
        expected_exp = datetime.now(UTC) + timedelta(
            minutes=settings.JWT_ACCESS_TOKEN_EXPIRE_MINUTES
        )
        # Allow 5-second drift
        assert abs(payload["exp"] - expected_exp.timestamp()) < 5


class TestDecodeAccessToken:
    def test_raises_on_wrong_secret(self):
        token = jwt.encode(
            {"sub": "user", "type": "access", "exp": time.time() + 3600},
            "wrong-secret",
            algorithm="HS256",
        )
        with pytest.raises(JWTError):
            decode_access_token(token)

    def test_raises_on_expired_token(self):
        token = jwt.encode(
            {"sub": "user", "type": "access", "exp": time.time() - 10},
            settings.JWT_SECRET_KEY,
            algorithm=settings.JWT_ALGORITHM,
        )
        with pytest.raises(JWTError):
            decode_access_token(token)

    def test_raises_on_wrong_type(self):
        token = jwt.encode(
            {"sub": "user", "type": "refresh", "exp": time.time() + 3600},
            settings.JWT_SECRET_KEY,
            algorithm=settings.JWT_ALGORITHM,
        )
        with pytest.raises(JWTError):
            decode_access_token(token)


class TestCreateRefreshToken:
    def test_returns_token_and_expiry(self):
        token, expire_seconds = create_refresh_token()
        assert isinstance(token, str)
        assert len(token) > 20
        assert isinstance(expire_seconds, int)
        assert expire_seconds > 0

    def test_tokens_are_unique(self):
        t1, _ = create_refresh_token()
        t2, _ = create_refresh_token()
        assert t1 != t2

    def test_expiry_matches_settings(self):
        _, expire_seconds = create_refresh_token()
        expected = settings.JWT_REFRESH_TOKEN_EXPIRE_DAYS * 24 * 60 * 60
        assert expire_seconds == expected
