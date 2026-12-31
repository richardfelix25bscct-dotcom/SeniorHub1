"""Routes for listing, searching, filtering, and inspecting government schemes."""

from __future__ import annotations

from typing import Annotated

from fastapi import APIRouter, Path, Query

from ..schemas.common import ErrorResponse, LanguageCode, SchemeCategory
from ..schemas.scheme import SchemeDetail, SchemeListResponse
from ..services.scheme_service import get_scheme_detail, list_schemes

router = APIRouter(prefix="/schemes", tags=["Schemes"])

SchemeIdPath = Annotated[
    str,
    Path(
        min_length=2,
        max_length=64,
        pattern=r"^[a-z0-9_-]+$",
        description="Unique scheme identifier (lowercase alphanumeric, underscore, or hyphen).",
        examples=["scheme_pension_1"],
    ),
]


@router.get(
    "",
    response_model=SchemeListResponse,
    responses={422: {"model": ErrorResponse}},
    summary="List and filter senior citizen schemes",
)
def get_schemes(
    category: Annotated[
        SchemeCategory | None,
        Query(description="Filter by scheme category."),
    ] = None,
    q: Annotated[
        str | None,
        Query(max_length=100, description="Search by name, keyword, or category (English or Tamil)."),
    ] = None,
    min_age: Annotated[
        int | None,
        Query(ge=0, le=120, description="Show schemes eligible at or below this applicant age."),
    ] = None,
    lang: Annotated[
        LanguageCode,
        Query(description="Response language: 'en' or 'ta'."),
    ] = LanguageCode.en,
    limit: Annotated[
        int,
        Query(ge=1, le=100, description="Maximum number of items to return."),
    ] = 50,
    offset: Annotated[
        int,
        Query(ge=0, description="Number of items to skip for pagination."),
    ] = 0,
) -> SchemeListResponse:
    return list_schemes(
        category=category,
        q=q,
        min_age=min_age,
        lang=lang,
        limit=limit,
        offset=offset,
    )


@router.get(
    "/{scheme_id}",
    response_model=SchemeDetail,
    responses={
        404: {"model": ErrorResponse},
        422: {"model": ErrorResponse},
    },
    summary="Get full details for a specific scheme",
)
def get_scheme(
    scheme_id: SchemeIdPath,
    lang: Annotated[
        LanguageCode,
        Query(description="Response language: 'en' or 'ta'."),
    ] = LanguageCode.en,
) -> SchemeDetail:
    return get_scheme_detail(scheme_id, lang=lang)
