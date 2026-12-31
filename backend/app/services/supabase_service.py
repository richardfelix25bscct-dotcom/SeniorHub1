"""Async Supabase PostgREST client forwarding the authenticated user's JWT so RLS applies."""

from __future__ import annotations

from typing import Any

import httpx
from fastapi import status

from ..core.auth import AuthenticatedUser, ServiceUnavailableError
from ..core.config import get_settings
from ..core.exceptions import AppError


class SupabaseRestService:
    def __init__(self) -> None:
        self._settings = get_settings()

    def _base_url(self) -> str:
        if not self._settings.supabase_configured or not self._settings.supabase_url:
            raise ServiceUnavailableError()
        return f"{self._settings.supabase_url.rstrip('/')}/rest/v1"

    def _user_headers(self, user: AuthenticatedUser, *, prefer: str | None = None) -> dict[str, str]:
        if self._settings.supabase_anon_key is None:
            raise ServiceUnavailableError()
        headers = {
            "apikey": self._settings.supabase_anon_key.get_secret_value(),
            "Authorization": f"Bearer {user.access_token}",
            "Content-Type": "application/json",
        }
        if prefer:
            headers["Prefer"] = prefer
        return headers

    async def _request(
        self,
        method: str,
        path: str,
        *,
        user: AuthenticatedUser,
        params: dict[str, str] | None = None,
        json_body: dict[str, Any] | list[dict[str, Any]] | None = None,
        prefer: str | None = None,
    ) -> Any:
        url = f"{self._base_url()}/{path.lstrip('/')}"
        headers = self._user_headers(user, prefer=prefer)
        try:
            async with httpx.AsyncClient(timeout=self._settings.supabase_timeout_seconds) as client:
                response = await client.request(
                    method,
                    url,
                    headers=headers,
                    params=params,
                    json=json_body,
                )
        except httpx.HTTPError as exc:
            raise AppError(
                "Unable to reach Supabase database.",
                status_code=status.HTTP_502_BAD_GATEWAY,
                code="DB_UPSTREAM_ERROR",
            ) from exc

        if response.status_code >= 400:
            raise AppError(
                "Database request was rejected.",
                status_code=response.status_code,
                code="DATABASE_ERROR",
            )
        if not response.content:
            return None
        return response.json()

    # --- Profiles ---

    async def get_profile(self, user: AuthenticatedUser) -> dict[str, Any]:
        rows = await self._request(
            "GET",
            "profiles",
            user=user,
            params={"id": f"eq.{user.id}", "select": "*", "limit": "1"},
        )
        if not rows:
            raise AppError(
                "Profile record was not found.",
                status_code=status.HTTP_404_NOT_FOUND,
                code="PROFILE_NOT_FOUND",
            )
        return dict(rows[0])

    async def update_profile(
        self,
        user: AuthenticatedUser,
        updates: dict[str, Any],
    ) -> dict[str, Any]:
        # Strictly strip privileged fields even if a caller tried to inject them.
        blocked_keys = {"id", "role", "created_at"}
        safe_updates = {k: v for k, v in updates.items() if k not in blocked_keys and v is not None}
        if not safe_updates:
            return await self.get_profile(user)
        rows = await self._request(
            "PATCH",
            "profiles",
            user=user,
            params={"id": f"eq.{user.id}"},
            json_body=safe_updates,
            prefer="return=representation",
        )
        if not rows:
            raise AppError(
                "Profile record was not found.",
                status_code=status.HTTP_404_NOT_FOUND,
                code="PROFILE_NOT_FOUND",
            )
        return dict(rows[0])

    # --- Favourites ---

    async def list_favourites(self, user: AuthenticatedUser) -> list[str]:
        rows = await self._request(
            "GET",
            "user_favourites",
            user=user,
            params={
                "user_id": f"eq.{user.id}",
                "select": "scheme_id",
                "order": "saved_at.asc",
            },
        )
        return [str(row["scheme_id"]) for row in (rows or [])]

    async def add_favourite(self, user: AuthenticatedUser, scheme_id: str) -> None:
        await self._request(
            "POST",
            "user_favourites",
            user=user,
            json_body={"user_id": user.id, "scheme_id": scheme_id},
            prefer="resolution=merge-duplicates",
        )

    async def remove_favourite(self, user: AuthenticatedUser, scheme_id: str) -> None:
        await self._request(
            "DELETE",
            "user_favourites",
            user=user,
            params={"user_id": f"eq.{user.id}", "scheme_id": f"eq.{scheme_id}"},
        )

    # --- Document Progress ---

    async def list_completed_documents(self, user: AuthenticatedUser) -> list[str]:
        rows = await self._request(
            "GET",
            "user_document_progress",
            user=user,
            params={
                "user_id": f"eq.{user.id}",
                "is_completed": "eq.true",
                "select": "doc_key",
            },
        )
        return [str(row["doc_key"]) for row in (rows or [])]

    async def set_document_completed(
        self,
        user: AuthenticatedUser,
        doc_key: str,
        is_completed: bool,
    ) -> None:
        await self._request(
            "POST",
            "user_document_progress",
            user=user,
            json_body={
                "user_id": user.id,
                "doc_key": doc_key,
                "is_completed": is_completed,
            },
            prefer="resolution=merge-duplicates",
        )


supabase_rest = SupabaseRestService()
