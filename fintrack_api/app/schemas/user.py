import uuid
from datetime import datetime

from pydantic import BaseModel, EmailStr, Field


class UserResponse(BaseModel):
    """Public user profile returned by API."""
    id: uuid.UUID
    email: str | None
    phone: str | None
    full_name: str | None
    avatar_url: str | None
    auth_provider: str
    preferred_currency: str
    timezone: str
    onboarding_complete: bool
    biometric_enabled: bool
    sms_parsing_enabled: bool
    created_at: datetime

    model_config = {"from_attributes": True}


class UserUpdateRequest(BaseModel):
    """PATCH /users/me — all fields optional."""
    full_name: str | None = Field(None, max_length=255)
    preferred_currency: str | None = Field(None, max_length=10)
    timezone: str | None = Field(None, max_length=50)
    sms_parsing_enabled: bool | None = None
    biometric_enabled: bool | None = None
    onboarding_complete: bool | None = None
