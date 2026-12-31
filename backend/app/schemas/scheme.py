"""Schemas for government schemes and scheme detail endpoints."""

from __future__ import annotations

from pydantic import BaseModel, Field

from .common import LanguageCode, SchemeCategory


class SchemeApplicationLink(BaseModel):
    label: str
    url: str


class EligibilityRules(BaseModel):
    min_age: int = Field(..., ge=0, le=120)
    requires_gov_id: bool = True
    requires_low_income: bool = False
    requires_bank_account: bool = False
    requires_local_residency: bool = False
    requires_prescription: bool = False
    requires_utility_holder: bool = False


class SchemeSummary(BaseModel):
    id: str
    title: str
    category: SchemeCategory
    category_label: str
    provider: str
    summary: str
    benefits: str
    min_age: int = Field(..., ge=0, le=120)
    required_documents_count: int = Field(..., ge=0)


class SchemeDetail(BaseModel):
    id: str
    title: str
    category: SchemeCategory
    category_label: str
    provider: str
    summary: str
    benefits: str
    eligibility_summary: str
    conditions: list[str]
    required_documents: list[str]
    required_document_keys: list[str]
    application_links: list[SchemeApplicationLink]
    min_age: int = Field(..., ge=0, le=120)
    eligibility_rules: EligibilityRules


class SchemeListResponse(BaseModel):
    total: int = Field(..., ge=0)
    limit: int = Field(..., ge=1)
    offset: int = Field(..., ge=0)
    lang: LanguageCode
    items: list[SchemeSummary]
    data_notice: str
