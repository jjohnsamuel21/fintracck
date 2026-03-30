import uuid
from typing import Annotated

from fastapi import Depends
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from jose import JWTError
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.exceptions import InvalidTokenException
from app.core.redis import is_token_blacklisted
from app.core.security import decode_access_token
from app.models.user import User

_bearer = HTTPBearer(auto_error=False)


async def get_current_user(
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(_bearer)],
    db: Annotated[AsyncSession, Depends(get_db)],
) -> User:
    """
    FastAPI dependency — validates JWT, checks blacklist, returns User.
    Raises 401 for any invalid/missing/expired/blacklisted token.
    """
    if credentials is None:
        raise InvalidTokenException()

    token = credentials.credentials
    try:
        payload = decode_access_token(token)
    except JWTError:
        raise InvalidTokenException()

    # Check if token has been blacklisted (i.e., user logged out)
    jti = payload.get("jti", "")
    if jti and await is_token_blacklisted(jti):
        raise InvalidTokenException()

    user_id_str: str = payload.get("sub", "")
    try:
        user_uuid = uuid.UUID(user_id_str)
    except ValueError:
        raise InvalidTokenException()

    result = await db.execute(
        select(User).where(User.id == user_uuid, User.deleted_at.is_(None))
    )
    user = result.scalar_one_or_none()
    if user is None:
        raise InvalidTokenException()

    return user


# Convenient type alias for route signatures
CurrentUser = Annotated[User, Depends(get_current_user)]
DB = Annotated[AsyncSession, Depends(get_db)]
