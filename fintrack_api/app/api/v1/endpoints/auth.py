from fastapi import APIRouter

from app.api.deps import DB
from app.core.exceptions import FirebaseAuthException
from app.core.firebase import verify_firebase_token
from app.core.logging import logger
from app.schemas.auth import (
    FirebaseTokenRequest,
    LogoutRequest,
    RefreshTokenRequest,
    TokenResponse,
)
from app.services.auth_service import (
    get_or_create_user,
    issue_tokens,
    logout,
    refresh_tokens,
)

router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/google", response_model=TokenResponse, status_code=200)
async def google_sign_in(body: FirebaseTokenRequest, db: DB) -> TokenResponse:
    """
    Exchange a Firebase ID token (Google provider) for FinTrack JWT tokens.

    Flow:
    1. Flutter completes Google Sign-In via Firebase → receives Firebase ID token
    2. Sends token here → backend verifies with Firebase Admin SDK
    3. User is created or fetched → FinTrack JWT issued
    """
    try:
        firebase_user = await verify_firebase_token(body.firebase_token)
    except Exception as exc:
        logger.warning("google_auth_failed", error=str(exc))
        raise FirebaseAuthException(str(exc))

    user = await get_or_create_user(db, firebase_user)
    tokens = await issue_tokens(user)
    logger.info("user_authenticated", user_id=str(user.id), provider="google")
    return tokens


@router.post("/phone/verify", response_model=TokenResponse, status_code=200)
async def phone_verify(body: FirebaseTokenRequest, db: DB) -> TokenResponse:
    """
    Exchange a Firebase ID token (phone/OTP provider) for FinTrack JWT tokens.

    Flow:
    1. Flutter initiates phone auth → Firebase sends OTP to user
    2. User enters OTP → Firebase verifies → Flutter receives Firebase ID token
    3. Sends token here → backend verifies → FinTrack JWT issued
    """
    try:
        firebase_user = await verify_firebase_token(body.firebase_token)
    except Exception as exc:
        logger.warning("phone_auth_failed", error=str(exc))
        raise FirebaseAuthException(str(exc))

    user = await get_or_create_user(db, firebase_user)
    tokens = await issue_tokens(user)
    logger.info("user_authenticated", user_id=str(user.id), provider="phone")
    return tokens


@router.post("/refresh", response_model=TokenResponse, status_code=200)
async def refresh(body: RefreshTokenRequest, db: DB) -> TokenResponse:
    """Rotate refresh token — returns new access + refresh token pair."""
    return await refresh_tokens(db, body.refresh_token)


@router.delete("/logout", status_code=204)
async def sign_out(body: LogoutRequest) -> None:
    """Invalidate refresh token. Access token expires naturally (15 min)."""
    await logout(body.refresh_token)
