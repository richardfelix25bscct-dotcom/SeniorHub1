"""Required documents aggregation and per-scheme lookup."""

from __future__ import annotations

from ..data.schemes_data import DOCUMENT_CATALOG, SCHEMES_CATALOG
from ..schemas.common import LanguageCode, SchemeCategory
from ..schemas.document import DocumentItem, DocumentListResponse, SchemeDocumentsResponse
from .scheme_service import get_scheme_record, localized_text


def _build_document_item(
    doc_key: str,
    scheme_ids: list[str],
    lang: LanguageCode,
) -> DocumentItem:
    entry = DOCUMENT_CATALOG.get(doc_key)
    if entry is None:
        title, description = doc_key, "Required proof for scheme applications."
    else:
        title, description = entry[lang]
    return DocumentItem(
        key=doc_key,
        title=title,
        description=description,
        scheme_count=len(scheme_ids),
        scheme_ids=scheme_ids,
    )


def list_documents(
    *,
    category: SchemeCategory | None = None,
    lang: LanguageCode = LanguageCode.en,
) -> DocumentListResponse:
    relevant_schemes = [
        record
        for record in SCHEMES_CATALOG
        if category is None or record.category == category
    ]

    usage: dict[str, list[str]] = {}
    for record in relevant_schemes:
        for doc_key in record.required_document_keys:
            usage.setdefault(doc_key, []).append(record.id)

    items = [
        _build_document_item(doc_key, scheme_ids, lang)
        for doc_key, scheme_ids in usage.items()
    ]
    return DocumentListResponse(
        total=len(items),
        lang=lang,
        category=category,
        items=items,
    )


def get_scheme_documents(
    scheme_id: str,
    *,
    lang: LanguageCode = LanguageCode.en,
) -> SchemeDocumentsResponse:
    record = get_scheme_record(scheme_id)

    # Calculate cross-scheme usage so the client knows which docs help multiple schemes.
    usage: dict[str, list[str]] = {}
    for other in SCHEMES_CATALOG:
        for doc_key in other.required_document_keys:
            usage.setdefault(doc_key, []).append(other.id)

    documents = [
        _build_document_item(doc_key, usage.get(doc_key, [record.id]), lang)
        for doc_key in record.required_document_keys
    ]
    return SchemeDocumentsResponse(
        scheme_id=record.id,
        scheme_title=localized_text(record, lang).title,
        lang=lang,
        total=len(documents),
        documents=documents,
    )
