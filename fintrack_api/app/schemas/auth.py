from pydantic import BaseModel, Field


class FirebaseTokenRequest(BaseModel):
    """Request body for Firebase token exchange (Google or Phone)."""
    firebase_token: str = Field(..., min_length=10, description="Firebase ID token from client")


class TokenResponse(BaseModel):
    """JWT access + refresh tokens returned after successful auth."""
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    expires_in: int = Field(description="Access token lifetime in seconds")


class RefreshTokenRequest(BaseModel):
    refresh_token: str = Field(..., min_length=10)


class LogoutRequest(BaseModel):
    refresh_token: str = Field(..., min_length=10)
