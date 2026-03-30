from redis.asyncio import Redis, from_url

from app.core.config import settings

# Module-level Redis client (connection pool managed internally)
redis_client: Redis = from_url(
    settings.REDIS_URL,
    encoding="utf-8",
    decode_responses=True,
)

# Key prefixes — centralised to avoid typos across the codebase
REFRESH_TOKEN_PREFIX = "fintrack:refresh:"   # refresh_token → user_id
BLACKLIST_PREFIX = "fintrack:blacklist:"     # revoked access tokens


async def set_refresh_token(token: str, user_id: str, expire_seconds: int) -> None:
    await redis_client.setex(
        f"{REFRESH_TOKEN_PREFIX}{token}",
        expire_seconds,
        user_id,
    )


async def get_refresh_token_user(token: str) -> str | None:
    return await redis_client.get(f"{REFRESH_TOKEN_PREFIX}{token}")


async def delete_refresh_token(token: str) -> None:
    await redis_client.delete(f"{REFRESH_TOKEN_PREFIX}{token}")


async def blacklist_access_token(jti: str, expire_seconds: int) -> None:
    await redis_client.setex(f"{BLACKLIST_PREFIX}{jti}", expire_seconds, "1")


async def is_token_blacklisted(jti: str) -> bool:
    return await redis_client.exists(f"{BLACKLIST_PREFIX}{jti}") == 1
