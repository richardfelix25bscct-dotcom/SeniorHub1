"""Authenticated profile routes backed by Supabase Auth & PostgreSQL RLS."""

from __future__ import annotations

from fastapi import APIRouter

from ..core.auth import CurrentUser
from ..schemas.auth import UserProfileResponse, UserProfileUpdateRequest
from ..schemas.common import ErrorResponse, LanguageCode
from ..services.supabase_service import supabase_rest

router = APIRouter(prefix="/auth", tags=["Authentication"])


def _to_profile_response(row: dict, email: str | None) -> UserProfileResponse:
    return UserProfileResponse(
        id=str(row["id"]),
        email=email,
        role=str(row.get("role", "senior")),
        full_name=str(row.get("full_name", "")),
        preferred_name=str(row.get("preferred_name", "")),
        blood_type=str(row.get("blood_type", "")),
        allergies=str(row.get("allergies", "")),
        conditions=str(row.get("conditions", "")),
        primary_physician=str(row.get("primary_physician", "")),
        language_code=LanguageCode(row.get("language_code", "en")),
        theme_mode=str(row.get("theme_mode", "system")),
        text_scale=float(row.get("text_scale", 1.0)),
        high_contrast=bool(row.get("high_contrast", False)),
    )


@router.get(
    "/me",
    response_model=UserProfileResponse,
    responses={
        401: {"model": ErrorResponse},
        503: {"model": ErrorResponse},
    },
    summary="Fetch the authenticated user's profile from Supabase",
)
async def get_my_profile(user: CurrentUser) -> UserProfileResponse:
    row = await supabase_rest.get_profile(user)
    return _to_profile_response(row, user.email)


@router.patch(
    "/me",
    response_model=UserProfileResponse,
    responses={
        401: {"model": ErrorResponse},
        422: {"model": ErrorResponse},
        503: {"model": ErrorResponse},
    },
    summary="Update the authenticated user's profile and accessibility preferences",
)
async def update_my_profile(
    payload: UserProfileUpdateRequest,
    user: CurrentUser,
) -> UserProfileResponse:
    updates = payload.model_dump(exclude_none=True, mode="json")
    row = await supabase_rest.update_profile(user, updates)
    return _to_profile_response(row, user.email)
