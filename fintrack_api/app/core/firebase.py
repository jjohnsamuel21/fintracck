import os
from dataclasses import dataclass
from pathlib import Path

import firebase_admin
from firebase_admin import auth, credentials

from app.core.config import settings


@dataclass
class FirebaseUser:
    uid: str
    email: str | None
    phone: str | None
    name: str | None
    avatar_url: str | None
    provider: str   # 'google' | 'phone' | 'email'


def _init_firebase() -> None:
    """Initialise Firebase Admin SDK (idempotent)."""
    if firebase_admin._apps:
        return

    cred_path = Path(settings.FIREBASE_CREDENTIALS_PATH).resolve()
    if not cred_path.exists():
        raise FileNotFoundError(
            f"Firebase credentials not found at: {cred_path}\n"
            "Set FIREBASE_CREDENTIALS_PATH in your .env file."
        )

    cred = credentials.Certificate(str(cred_path))
    firebase_admin.initialize_app(cred, {"projectId": settings.FIREBASE_PROJECT_ID})


_init_firebase()


async def verify_firebase_token(id_token: str) -> FirebaseUser:
    """
    Verify a Firebase ID token and return structured user data.

    Args:
        id_token: The Firebase ID token from the client.

    Returns:
        FirebaseUser with extracted profile fields.

    Raises:
        firebase_admin.auth.InvalidIdTokenError: Token is invalid/expired.
        firebase_admin.auth.UserDisabledError: Account is disabled.
    """
    decoded = auth.verify_id_token(id_token, check_revoked=True)

    # Determine auth provider from sign_in_provider
    provider_id = decoded.get("firebase", {}).get("sign_in_provider", "")
    if "google" in provider_id:
        provider = "google"
    elif "phone" in provider_id:
        provider = "phone"
    else:
        provider = "email"

    return FirebaseUser(
        uid=decoded["uid"],
        email=decoded.get("email"),
        phone=decoded.get("phone_number"),
        name=decoded.get("name"),
        avatar_url=decoded.get("picture"),
        provider=provider,
    )
