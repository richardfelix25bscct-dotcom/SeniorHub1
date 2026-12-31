"""Schemas for required documents endpoints."""

from __future__ import annotations

from pydantic import BaseModel, Field

from .common import LanguageCode, SchemeCategory


class DocumentItem(BaseModel):
    key: str
    title: str
    description: str
    scheme_count: int = Field(..., ge=0)
    scheme_ids: list[str]


class DocumentListResponse(BaseModel):
    total: int = Field(..., ge=0)
    lang: LanguageCode
    category: SchemeCategory | None = None
    items: list[DocumentItem]


class SchemeDocumentsResponse(BaseModel):
    scheme_id: str
    scheme_title: str
    lang: LanguageCode
    total: int = Field(..., ge=0)
    documents: list[DocumentItem]
