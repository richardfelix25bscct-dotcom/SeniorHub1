"""Schemas for the eligibility checker endpoint."""

from __future__ import annotations

from enum import Enum

from pydantic import BaseModel, Field

from .common import LanguageCode, SchemeCategory
from .scheme import SchemeSummary


class IncomeBracket(str, Enum):
    below_limit = "below_limit"
    above_limit = "above_limit"
    unsure = "unsure"


class EligibilityCriterion(str, Enum):
    min_age = "min_age"
    gov_id = "gov_id"
    low_income = "low_income"
    bank_account = "bank_account"
    local_residency = "local_residency"
    prescription = "prescription"
    utility_holder = "utility_holder"


class CriterionEvaluation(BaseModel):
    code: EligibilityCriterion
    label: str


class EligibilityRequest(BaseModel):
    age: int = Field(..., ge=0, le=120, description="Applicant age in full years (0-120).")
    income_bracket: IncomeBracket = IncomeBracket.below_limit
    has_gov_id: bool = True
    has_bank_account: bool = True
    is_local_resident: bool = True
    has_prescription: bool = False
    has_utility_in_name: bool = False
    category: SchemeCategory | None = Field(
        default=None,
        description="Optional filter to check eligibility for a single scheme category.",
    )
    lang: LanguageCode = LanguageCode.en


class EligibilityResultItem(BaseModel):
    scheme: SchemeSummary
    is_potentially_suitable: bool
    matched_criteria: list[CriterionEvaluation]
    unmet_criteria: list[CriterionEvaluation]


class EligibilityResponse(BaseModel):
    lang: LanguageCode
    age: int
    total_evaluated: int = Field(..., ge=0)
    suitable_count: int = Field(..., ge=0)
    suitable_schemes: list[EligibilityResultItem]
    other_schemes: list[EligibilityResultItem]
    disclaimer: str
