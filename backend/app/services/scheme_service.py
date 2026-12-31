"""Scheme listing, bilingual search, filtering, and detail retrieval."""

from __future__ import annotations

from ..core.exceptions import SchemeNotFoundError
from ..data.schemes_data import (
    DATA_NOTICE,
    DOCUMENT_CATALOG,
    SCHEMES_BY_ID,
    SCHEMES_CATALOG,
    LocalizedText,
    SchemeRecord,
)
from ..schemas.common import CATEGORY_LABELS, LanguageCode, SchemeCategory
from ..schemas.scheme import (
    EligibilityRules,
    SchemeApplicationLink,
    SchemeDetail,
    SchemeListResponse,
    SchemeSummary,
)


def localized_text(record: SchemeRecord, lang: LanguageCode) -> LocalizedText:
    return record.ta if lang == LanguageCode.ta else record.en


def localized_document_title(doc_key: str, lang: LanguageCode) -> str:
    entry = DOCUMENT_CATALOG.get(doc_key)
    if entry is None:
        return doc_key
    return entry[lang][0]


def to_scheme_summary(record: SchemeRecord, lang: LanguageCode) -> SchemeSummary:
    text = localized_text(record, lang)
    return SchemeSummary(
        id=record.id,
        title=text.title,
        category=record.category,
        category_label=CATEGORY_LABELS[lang][record.category],
        provider=text.provider,
        summary=text.summary,
        benefits=text.benefits,
        min_age=record.min_age,
        required_documents_count=len(record.required_document_keys),
    )


def to_scheme_detail(record: SchemeRecord, lang: LanguageCode) -> SchemeDetail:
    text = localized_text(record, lang)
    links = [
        SchemeApplicationLink(label=label, url=url)
        for label, url in zip(text.link_labels, record.application_urls, strict=True)
    ]
    return SchemeDetail(
        id=record.id,
        title=text.title,
        category=record.category,
        category_label=CATEGORY_LABELS[lang][record.category],
        provider=text.provider,
        summary=text.summary,
        benefits=text.benefits,
        eligibility_summary=text.eligibility_summary,
        conditions=list(text.conditions),
        required_documents=[
            localized_document_title(key, lang) for key in record.required_document_keys
        ],
        required_document_keys=list(record.required_document_keys),
        application_links=links,
        min_age=record.min_age,
        eligibility_rules=EligibilityRules(
            min_age=record.min_age,
            requires_gov_id=record.requires_gov_id,
            requires_low_income=record.requires_low_income,
            requires_bank_account=record.requires_bank_account,
            requires_local_residency=record.requires_local_residency,
            requires_prescription=record.requires_prescription,
            requires_utility_holder=record.requires_utility_holder,
        ),
    )


def _matches_search(record: SchemeRecord, query: str) -> bool:
    tokens = [token for token in query.strip().lower().split() if token]
    if not tokens:
        return True

    # Search across both English and Tamil fields so bilingual users find matches reliably.
    searchable = " ".join(
        [
            record.id,
            record.category.value,
            CATEGORY_LABELS[LanguageCode.en][record.category],
            CATEGORY_LABELS[LanguageCode.ta][record.category],
            record.en.title,
            record.en.provider,
            record.en.summary,
            record.en.benefits,
            record.en.eligibility_summary,
            *record.en.conditions,
            record.ta.title,
            record.ta.provider,
            record.ta.summary,
            record.ta.benefits,
            record.ta.eligibility_summary,
            *record.ta.conditions,
            *record.required_document_keys,
            *(localized_document_title(k, LanguageCode.ta) for k in record.required_document_keys),
        ]
    ).lower()

    return all(token in searchable for token in tokens)


def list_schemes(
    *,
    category: SchemeCategory | None = None,
    q: str | None = None,
    min_age: int | None = None,
    lang: LanguageCode = LanguageCode.en,
    limit: int = 50,
    offset: int = 0,
) -> SchemeListResponse:
    filtered = [
        record
        for record in SCHEMES_CATALOG
        if (category is None or record.category == category)
        and (min_age is None or record.min_age <= min_age)
        and (not q or _matches_search(record, q))
    ]
    total = len(filtered)
    page = filtered[offset : offset + limit]

    return SchemeListResponse(
        total=total,
        limit=limit,
        offset=offset,
        lang=lang,
        items=[to_scheme_summary(record, lang) for record in page],
        data_notice=DATA_NOTICE[lang],
    )


def get_scheme_record(scheme_id: str) -> SchemeRecord:
    record = SCHEMES_BY_ID.get(scheme_id)
    if record is None:
        raise SchemeNotFoundError(scheme_id)
    return record


def get_scheme_detail(scheme_id: str, *, lang: LanguageCode = LanguageCode.en) -> SchemeDetail:
    record = get_scheme_record(scheme_id)
    return to_scheme_detail(record, lang)
