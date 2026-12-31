"""Schemas for authenticated user profile, favourites, and document progress."""

from __future__ import annotations

from pydantic import BaseModel, Field

from .common import LanguageCode


class UserProfileResponse(BaseModel):
    id: str
    email: str | None = None
    role: str
    full_name: str = ""
    preferred_name: str = ""
    blood_type: str = ""
    allergies: str = ""
    conditions: str = ""
    primary_physician: str = ""
    language_code: LanguageCode = LanguageCode.en
    theme_mode: str = "system"
    text_scale: float = Field(default=1.0, ge=1.0, le=1.5)
    high_contrast: bool = False


class UserProfileUpdateRequest(BaseModel):
    full_name: str | None = Field(default=None, max_length=120)
    preferred_name: str | None = Field(default=None, max_length=80)
    blood_type: str | None = Field(default=None, max_length=16)
    allergies: str | None = Field(default=None, max_length=500)
    conditions: str | None = Field(default=None, max_length=500)
    primary_physician: str | None = Field(default=None, max_length=120)
    language_code: LanguageCode | None = None
    theme_mode: str | None = Field(default=None, pattern=r"^(system|light|dark)$")
    text_scale: float | None = Field(default=None, ge=1.0, le=1.5)
    high_contrast: bool | None = None


class FavouritesListResponse(BaseModel):
    scheme_ids: list[str]
    total: int = Field(..., ge=0)


class FavouriteMutationResponse(BaseModel):
    scheme_id: str
    is_favourite: bool


class DocumentProgressUpdateRequest(BaseModel):
    is_completed: bool


class DocumentProgressResponse(BaseModel):
    completed_doc_keys: list[str]
    total_completed: int = Field(..., ge=0)
