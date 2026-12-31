"""Shared enums and response envelopes."""

from __future__ import annotations

from enum import Enum
from typing import Any

from pydantic import BaseModel, Field


class LanguageCode(str, Enum):
    en = "en"
    ta = "ta"


class SchemeCategory(str, Enum):
    pension = "pension"
    healthcare = "healthcare"
    travel = "travel"
    other = "other"


CATEGORY_LABELS: dict[LanguageCode, dict[SchemeCategory, str]] = {
    LanguageCode.en: {
        SchemeCategory.pension: "Pension",
        SchemeCategory.healthcare: "Health-Care",
        SchemeCategory.travel: "Travel",
        SchemeCategory.other: "Other Benefits",
    },
    LanguageCode.ta: {
        SchemeCategory.pension: "ஓய்வூதியம்",
        SchemeCategory.healthcare: "மருத்துவம்",
        SchemeCategory.travel: "பயணம்",
        SchemeCategory.other: "பிற பலன்கள்",
    },
}


class ErrorDetail(BaseModel):
    field: str | None = None
    reason: str | None = None
    type: str | None = None
    value: Any = None


class ErrorBody(BaseModel):
    code: str
    message: str
    details: list[ErrorDetail] = Field(default_factory=list)
    request_id: str | None = None


class ErrorResponse(BaseModel):
    error: ErrorBody


class HealthResponse(BaseModel):
    status: str = "ok"
    app_name: str
    version: str
    schemes_count: int
