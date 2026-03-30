import uuid

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.firebase import FirebaseUser
from app.core.redis import (
    delete_refresh_token,
    get_refresh_token_user,
    set_refresh_token,
)
from app.core.security import (
    create_access_token,
    create_refresh_token,
    decode_access_token,
)
from app.core.exceptions import InvalidTokenException
from app.models.user import User
from app.schemas.auth import TokenResponse


async def get_or_create_user(db: AsyncSession, firebase_user: FirebaseUser) -> User:
    """
    Find an existing user by firebase_uid, or create a new one.
    This is the single upsert path for all auth providers.
    """
    result = await db.execute(
        select(User).where(User.firebase_uid == firebase_user.uid)
    )
    user = result.scalar_one_or_none()

    if user is None:
        user = User(
            firebase_uid=firebase_user.uid,
            email=firebase_user.email,
            phone=firebase_user.phone,
            full_name=firebase_user.name,
            avatar_url=firebase_user.avatar_url,
            auth_provider=firebase_user.provider,
        )
        db.add(user)
        await db.flush()   # get the generated UUID before commit

    return user


async def issue_tokens(user: User) -> TokenResponse:
    """Create a new access + refresh token pair for a user."""
    access_token = create_access_token(subject=str(user.id))
    refresh_token, expire_seconds = create_refresh_token()

    await set_refresh_token(
        token=refresh_token,
        user_id=str(user.id),
        expire_seconds=expire_seconds,
    )

    return TokenResponse(
        access_token=access_token,
        refresh_token=refresh_token,
        expires_in=settings.JWT_ACCESS_TOKEN_EXPIRE_MINUTES * 60,
    )


async def refresh_tokens(db: AsyncSession, refresh_token: str) -> TokenResponse:
    """Rotate refresh token — old one is deleted, new pair issued."""
    user_id = await get_refresh_token_user(refresh_token)
    if not user_id:
        raise InvalidTokenException()

    result = await db.execute(select(User).where(User.id == uuid.UUID(user_id)))
    user = result.scalar_one_or_none()
    if not user or user.deleted_at is not None:
        raise InvalidTokenException()

    # Rotate: delete old refresh token
    await delete_refresh_token(refresh_token)

    return await issue_tokens(user)


async def logout(refresh_token: str) -> None:
    """Invalidate a refresh token (access token expires naturally)."""
    await delete_refresh_token(refresh_token)
