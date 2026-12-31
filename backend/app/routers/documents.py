"""Routes for listing required documents across schemes or per scheme."""

from __future__ import annotations

from typing import Annotated

from fastapi import APIRouter, Query

from ..schemas.common import ErrorResponse, LanguageCode, SchemeCategory
from ..schemas.document import DocumentListResponse, SchemeDocumentsResponse
from ..services.document_service import get_scheme_documents, list_documents
from .schemes import SchemeIdPath

router = APIRouter(tags=["Documents"])


@router.get(
    "/documents",
    response_model=DocumentListResponse,
    responses={422: {"model": ErrorResponse}},
    summary="List required documents across schemes",
)
def get_all_documents(
    category: Annotated[
        SchemeCategory | None,
        Query(description="Optional category filter."),
    ] = None,
    lang: Annotated[
        LanguageCode,
        Query(description="Response language: 'en' or 'ta'."),
    ] = LanguageCode.en,
) -> DocumentListResponse:
    return list_documents(category=category, lang=lang)


@router.get(
    "/schemes/{scheme_id}/documents",
    response_model=SchemeDocumentsResponse,
    responses={
        404: {"model": ErrorResponse},
        422: {"model": ErrorResponse},
    },
    summary="List required documents for a specific scheme",
)
def get_documents_for_scheme(
    scheme_id: SchemeIdPath,
    lang: Annotated[
        LanguageCode,
        Query(description="Response language: 'en' or 'ta'."),
    ] = LanguageCode.en,
) -> SchemeDocumentsResponse:
    return get_scheme_documents(scheme_id, lang=lang)
