"""Supabase JWT authentication dependencies for FastAPI routes."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Annotated

import httpx
from fastapi import Depends, Header, status

from .config import get_settings
from .exceptions import AppError


@dataclass(frozen=True)
class AuthenticatedUser:
    id: str
    email: str | None
    role: str
    access_token: str


class UnauthorizedError(AppError):
    def __init__(self, message: str = "Authentication required.") -> None:
        super().__init__(
            message,
            status_code=status.HTTP_401_UNAUTHORIZED,
            code="UNAUTHORIZED",
        )


class ServiceUnavailableError(AppError):
    def __init__(self, message: str = "Supabase authentication is not configured.") -> None:
        super().__init__(
            message,
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            code="SUPABASE_NOT_CONFIGURED",
        )


def _extract_bearer_token(authorization: str | None) -> str:
    if not authorization:
        raise UnauthorizedError("Missing Authorization header.")
    parts = authorization.split(" ", 1)
    if len(parts) != 2 or parts[0].lower() != "bearer" or not parts[1].strip():
        raise UnauthorizedError("Authorization header must use 'Bearer <token>'.")
    return parts[1].strip()


async def verify_supabase_token(token: str) -> AuthenticatedUser:
    """Validate an access token directly against Supabase Auth `/auth/v1/user`."""
    settings = get_settings()
    if not settings.supabase_configured or settings.supabase_anon_key is None or not settings.supabase_url:
        raise ServiceUnavailableError()

    url = f"{settings.supabase_url.rstrip('/')}/auth/v1/user"
    headers = {
        "apikey": settings.supabase_anon_key.get_secret_value(),
        "Authorization": f"Bearer {token}",
    }

    try:
        async with httpx.AsyncClient(timeout=settings.supabase_timeout_seconds) as client:
            response = await client.get(url, headers=headers)
    except httpx.HTTPError as exc:
        raise AppError(
            "Unable to verify session with Supabase Auth.",
            status_code=status.HTTP_502_BAD_GATEWAY,
            code="AUTH_UPSTREAM_ERROR",
        ) from exc

    if response.status_code != 200:
        raise UnauthorizedError("Invalid or expired session token.")

    data = response.json()
    user_id = data.get("id")
    if not user_id:
        raise UnauthorizedError("Invalid user payload returned by auth provider.")

    metadata = data.get("user_metadata") or {}
    role = metadata.get("role") if metadata.get("role") in {"senior", "caregiver"} else "senior"
    return AuthenticatedUser(
        id=str(user_id),
        email=data.get("email"),
        role=role,
        access_token=token,
    )


async def get_current_user(
    authorization: Annotated[str | None, Header()] = None,
) -> AuthenticatedUser:
    token = _extract_bearer_token(authorization)
    return await verify_supabase_token(token)


CurrentUser = Annotated[AuthenticatedUser, Depends(get_current_user)]
