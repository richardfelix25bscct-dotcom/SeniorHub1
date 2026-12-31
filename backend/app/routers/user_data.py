"""Authenticated user-owned favourites & document checklist routes (RLS-enforced)."""

from __future__ import annotations

from typing import Annotated

from fastapi import APIRouter, Path

from ..core.auth import CurrentUser
from ..schemas.auth import (
    DocumentProgressResponse,
    DocumentProgressUpdateRequest,
    FavouriteMutationResponse,
    FavouritesListResponse,
)
from ..schemas.common import ErrorResponse
from ..services.scheme_service import get_scheme_record
from ..services.supabase_service import supabase_rest
from .schemes import SchemeIdPath

router = APIRouter(prefix="/me", tags=["User Data"])


@router.get(
    "/favourites",
    response_model=FavouritesListResponse,
    responses={401: {"model": ErrorResponse}, 503: {"model": ErrorResponse}},
    summary="List the authenticated user's favourite schemes",
)
async def get_my_favourites(user: CurrentUser) -> FavouritesListResponse:
    scheme_ids = await supabase_rest.list_favourites(user)
    return FavouritesListResponse(scheme_ids=scheme_ids, total=len(scheme_ids))


@router.put(
    "/favourites/{scheme_id}",
    response_model=FavouriteMutationResponse,
    responses={
        401: {"model": ErrorResponse},
        404: {"model": ErrorResponse},
        503: {"model": ErrorResponse},
    },
    summary="Save a scheme to the user's favourites",
)
async def add_my_favourite(
    scheme_id: SchemeIdPath,
    user: CurrentUser,
) -> FavouriteMutationResponse:
    get_scheme_record(scheme_id)  # Validate scheme exists before persisting
    await supabase_rest.add_favourite(user, scheme_id)
    return FavouriteMutationResponse(scheme_id=scheme_id, is_favourite=True)


@router.delete(
    "/favourites/{scheme_id}",
    response_model=FavouriteMutationResponse,
    responses={401: {"model": ErrorResponse}, 503: {"model": ErrorResponse}},
    summary="Remove a scheme from the user's favourites",
)
async def delete_my_favourite(
    scheme_id: SchemeIdPath,
    user: CurrentUser,
) -> FavouriteMutationResponse:
    await supabase_rest.remove_favourite(user, scheme_id)
    return FavouriteMutationResponse(scheme_id=scheme_id, is_favourite=False)


@router.get(
    "/documents/progress",
    response_model=DocumentProgressResponse,
    responses={401: {"model": ErrorResponse}, 503: {"model": ErrorResponse}},
    summary="List documents marked completed by the authenticated user",
)
async def get_my_document_progress(user: CurrentUser) -> DocumentProgressResponse:
    completed = await supabase_rest.list_completed_documents(user)
    return DocumentProgressResponse(
        completed_doc_keys=completed,
        total_completed=len(completed),
    )


@router.put(
    "/documents/progress/{doc_key}",
    response_model=DocumentProgressResponse,
    responses={
        401: {"model": ErrorResponse},
        422: {"model": ErrorResponse},
        503: {"model": ErrorResponse},
    },
    summary="Mark a required document completed or pending",
)
async def update_my_document_progress(
    doc_key: Annotated[str, Path(min_length=2, max_length=80)],
    payload: DocumentProgressUpdateRequest,
    user: CurrentUser,
) -> DocumentProgressResponse:
    await supabase_rest.set_document_completed(user, doc_key, payload.is_completed)
    completed = await supabase_rest.list_completed_documents(user)
    return DocumentProgressResponse(
        completed_doc_keys=completed,
        total_completed=len(completed),
    )
