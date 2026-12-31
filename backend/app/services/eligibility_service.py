"""Eligibility evaluation matching the Flutter app's EligibilityEvaluator rules."""

from __future__ import annotations

from ..data.schemes_data import (
    CRITERION_LABELS,
    ELIGIBILITY_DISCLAIMER,
    SCHEMES_CATALOG,
    SchemeRecord,
)
from ..schemas.common import LanguageCode
from ..schemas.eligibility import (
    CriterionEvaluation,
    EligibilityCriterion,
    EligibilityRequest,
    EligibilityResponse,
    EligibilityResultItem,
    IncomeBracket,
)
from .scheme_service import to_scheme_summary


def _criterion_label(
    criterion: EligibilityCriterion,
    min_age: int,
    lang: LanguageCode,
) -> str:
    template = CRITERION_LABELS[lang][criterion]
    return template.format(min_age=min_age)


def evaluate_scheme(record: SchemeRecord, payload: EligibilityRequest) -> EligibilityResultItem:
    matched: list[CriterionEvaluation] = []
    unmet: list[CriterionEvaluation] = []

    def check(ok: bool, criterion: EligibilityCriterion) -> None:
        item = CriterionEvaluation(
            code=criterion,
            label=_criterion_label(criterion, record.min_age, payload.lang),
        )
        if ok:
            matched.append(item)
        else:
            unmet.append(item)

    check(payload.age >= record.min_age, EligibilityCriterion.min_age)

    if record.requires_gov_id:
        check(payload.has_gov_id, EligibilityCriterion.gov_id)
    if record.requires_low_income:
        check(payload.income_bracket == IncomeBracket.below_limit, EligibilityCriterion.low_income)
    if record.requires_bank_account:
        check(payload.has_bank_account, EligibilityCriterion.bank_account)
    if record.requires_local_residency:
        check(payload.is_local_resident, EligibilityCriterion.local_residency)
    if record.requires_prescription:
        check(payload.has_prescription, EligibilityCriterion.prescription)
    if record.requires_utility_holder:
        check(payload.has_utility_in_name, EligibilityCriterion.utility_holder)

    return EligibilityResultItem(
        scheme=to_scheme_summary(record, payload.lang),
        is_potentially_suitable=len(unmet) == 0,
        matched_criteria=matched,
        unmet_criteria=unmet,
    )


def check_eligibility(payload: EligibilityRequest) -> EligibilityResponse:
    records = [
        record
        for record in SCHEMES_CATALOG
        if payload.category is None or record.category == payload.category
    ]
    results = [evaluate_scheme(record, payload) for record in records]
    suitable = [item for item in results if item.is_potentially_suitable]
    other = sorted(
        (item for item in results if not item.is_potentially_suitable),
        key=lambda item: len(item.unmet_criteria),
    )

    return EligibilityResponse(
        lang=payload.lang,
        age=payload.age,
        total_evaluated=len(results),
        suitable_count=len(suitable),
        suitable_schemes=suitable,
        other_schemes=other,
        disclaimer=ELIGIBILITY_DISCLAIMER[payload.lang],
    )
