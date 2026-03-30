"""Unit tests for /api/v1/users/* endpoints."""
from unittest.mock import patch

import pytest

from app.core.security import create_access_token


@pytest.mark.asyncio
class TestGetMe:
    async def test_returns_user_profile(self, client, test_user):
        access_token = create_access_token(subject=str(test_user.id))

        with patch("app.core.redis.redis_client") as mock_redis:
            mock_redis.exists.return_value = 0  # token not blacklisted

            response = await client.get(
                "/api/v1/users/me",
                headers={"Authorization": f"Bearer {access_token}"},
            )

        assert response.status_code == 200
        data = response.json()
        assert data["email"] == test_user.email
        assert data["auth_provider"] == "google"
        assert "id" in data

    async def test_unauthenticated_returns_401(self, client):
        response = await client.get("/api/v1/users/me")
        assert response.status_code == 401

    async def test_invalid_token_returns_401(self, client):
        response = await client.get(
            "/api/v1/users/me",
            headers={"Authorization": "Bearer totally_invalid_token"},
        )
        assert response.status_code == 401


@pytest.mark.asyncio
class TestUpdateMe:
    async def test_updates_full_name(self, client, test_user):
        access_token = create_access_token(subject=str(test_user.id))

        with patch("app.core.redis.redis_client") as mock_redis:
            mock_redis.exists.return_value = 0

            response = await client.patch(
                "/api/v1/users/me",
                headers={"Authorization": f"Bearer {access_token}"},
                json={"full_name": "Samuel Johnson"},
            )

        assert response.status_code == 200
        assert response.json()["full_name"] == "Samuel Johnson"

    async def test_partial_update_only_changes_sent_fields(self, client, test_user):
        access_token = create_access_token(subject=str(test_user.id))

        with patch("app.core.redis.redis_client") as mock_redis:
            mock_redis.exists.return_value = 0

            response = await client.patch(
                "/api/v1/users/me",
                headers={"Authorization": f"Bearer {access_token}"},
                json={"preferred_currency": "USD"},
            )

        data = response.json()
        assert data["preferred_currency"] == "USD"
        assert data["email"] == test_user.email   # unchanged
