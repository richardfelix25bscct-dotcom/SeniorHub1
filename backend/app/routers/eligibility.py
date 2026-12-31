"""Routes for evaluating senior citizen scheme eligibility."""

from __future__ import annotations

from fastapi import APIRouter

from ..schemas.common import ErrorResponse
from ..schemas.eligibility import EligibilityRequest, EligibilityResponse
from ..services.eligibility_service import check_eligibility

router = APIRouter(prefix="/eligibility", tags=["Eligibility"])


@router.post(
    "/check",
    response_model=EligibilityResponse,
    responses={422: {"model": ErrorResponse}},
    summary="Evaluate applicant answers against scheme eligibility rules",
)
def evaluate_eligibility(payload: EligibilityRequest) -> EligibilityResponse:
    return check_eligibility(payload)
