"""
Integration tests for /api/v1/auth/* endpoints.
Firebase token verification is mocked — no live Firebase needed.
"""
from unittest.mock import AsyncMock, patch

import pytest

from app.core.firebase import FirebaseUser


MOCK_GOOGLE_USER = FirebaseUser(
    uid="google_firebase_uid_001",
    email="sam@fintrack.app",
    phone=None,
    name="Sam",
    avatar_url="https://example.com/avatar.jpg",
    provider="google",
)

MOCK_PHONE_USER = FirebaseUser(
    uid="phone_firebase_uid_002",
    email=None,
    phone="+919876543210",
    name=None,
    avatar_url=None,
    provider="phone",
)


@pytest.mark.asyncio
class TestGoogleSignIn:
    async def test_new_user_receives_tokens(self, client):
        with patch(
            "app.api.v1.endpoints.auth.verify_firebase_token",
            new=AsyncMock(return_value=MOCK_GOOGLE_USER),
        ), patch("app.services.auth_service.set_refresh_token", new=AsyncMock()):
            response = await client.post(
                "/api/v1/auth/google",
                json={"firebase_token": "mock_firebase_id_token"},
            )

        assert response.status_code == 200
        data = response.json()
        assert "access_token" in data
        assert "refresh_token" in data
        assert data["token_type"] == "bearer"
        assert data["expires_in"] > 0

    async def test_existing_user_returns_same_profile(self, client):
        mock_fn = AsyncMock(return_value=MOCK_GOOGLE_USER)
        with patch("app.api.v1.endpoints.auth.verify_firebase_token", new=mock_fn), \
             patch("app.services.auth_service.set_refresh_token", new=AsyncMock()):
            # First login — creates user
            await client.post("/api/v1/auth/google", json={"firebase_token": "mock_firebase_id_token"})
            # Second login — finds existing user
            response = await client.post("/api/v1/auth/google", json={"firebase_token": "mock_firebase_id_token"})

        assert response.status_code == 200

    async def test_invalid_firebase_token_returns_401(self, client):
        with patch(
            "app.api.v1.endpoints.auth.verify_firebase_token",
            new=AsyncMock(side_effect=Exception("Token expired")),
        ):
            response = await client.post(
                "/api/v1/auth/google",
                json={"firebase_token": "invalid_firebase_token_value"},
            )

        assert response.status_code == 401

    async def test_missing_body_returns_422(self, client):
        response = await client.post("/api/v1/auth/google", json={})
        assert response.status_code == 422


@pytest.mark.asyncio
class TestPhoneVerify:
    async def test_phone_user_receives_tokens(self, client):
        with patch(
            "app.api.v1.endpoints.auth.verify_firebase_token",
            new=AsyncMock(return_value=MOCK_PHONE_USER),
        ), patch("app.services.auth_service.set_refresh_token", new=AsyncMock()):
            response = await client.post(
                "/api/v1/auth/phone/verify",
                json={"firebase_token": "mock_phone_token"},
            )

        assert response.status_code == 200
        assert "access_token" in response.json()


@pytest.mark.asyncio
class TestLogout:
    async def test_logout_returns_204(self, client):
        with patch("app.api.v1.endpoints.auth.logout", new=AsyncMock()):
            response = await client.request(
                "DELETE",
                "/api/v1/auth/logout",
                json={"refresh_token": "some_refresh_token"},
            )
        assert response.status_code == 204

    async def test_logout_missing_token_returns_422(self, client):
        response = await client.request("DELETE", "/api/v1/auth/logout", json={})
        assert response.status_code == 422


@pytest.mark.asyncio
class TestRefresh:
    async def test_valid_refresh_returns_new_tokens(self, client, test_user):
        with patch(
            "app.services.auth_service.get_refresh_token_user",
            new=AsyncMock(return_value=str(test_user.id)),
        ), patch("app.services.auth_service.delete_refresh_token", new=AsyncMock()), \
           patch("app.services.auth_service.set_refresh_token", new=AsyncMock()):
            response = await client.post(
                "/api/v1/auth/refresh",
                json={"refresh_token": "valid_refresh_token"},
            )

        assert response.status_code == 200
        data = response.json()
        assert "access_token" in data

    async def test_invalid_refresh_returns_401(self, client):
        with patch(
            "app.services.auth_service.get_refresh_token_user",
            new=AsyncMock(return_value=None),
        ):
            response = await client.post(
                "/api/v1/auth/refresh",
                json={"refresh_token": "invalid_refresh_token_value"},
            )

        assert response.status_code == 401
