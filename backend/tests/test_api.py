"""Endpoint, validation, localization, and error-handling tests for SeniorHub API."""

from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_health_check() -> None:
    response = client.get("/health")
    assert response.status_code == 200
    body = response.json()
    assert body["status"] == "ok"
    assert body["schemes_count"] == 8
    assert "X-Request-ID" in response.headers


def test_list_schemes_and_filters() -> None:
    res = client.get("/api/v1/schemes")
    assert res.status_code == 200
    data = res.json()
    assert data["total"] == 8
    assert len(data["items"]) == 8

    travel = client.get("/api/v1/schemes", params={"category": "travel"}).json()
    assert travel["total"] == 2
    assert all(item["category"] == "travel" for item in travel["items"])

    search = client.get("/api/v1/schemes", params={"q": "cashless inpatient"}).json()
    assert search["total"] == 1
    assert search["items"][0]["id"] == "scheme_health_1"

    tamil = client.get("/api/v1/schemes", params={"category": "pension", "lang": "ta"}).json()
    assert tamil["total"] == 2
    assert tamil["items"][0]["category_label"] == "ஓய்வூதியம்"


def test_scheme_details_and_404_error() -> None:
    ok = client.get("/api/v1/schemes/scheme_pension_1")
    assert ok.status_code == 200
    detail = ok.json()
    assert detail["title"] == "Old Age Monthly Pension Scheme"
    assert len(detail["conditions"]) >= 1
    assert len(detail["required_documents"]) == 4
    assert len(detail["application_links"]) >= 1
    assert detail["eligibility_rules"]["requires_low_income"] is True

    missing = client.get("/api/v1/schemes/does_not_exist")
    assert missing.status_code == 404
    err = missing.json()["error"]
    assert err["code"] == "SCHEME_NOT_FOUND"
    assert err["request_id"] == missing.headers["X-Request-ID"]


def test_scheme_id_pattern_validation() -> None:
    bad = client.get("/api/v1/schemes/INVALID!ID")
    assert bad.status_code == 422
    err = bad.json()["error"]
    assert err["code"] == "VALIDATION_ERROR"
    assert len(err["details"]) >= 1


def test_eligibility_check_matching_and_validation() -> None:
    under_age = client.post("/api/v1/eligibility/check", json={"age": 55})
    assert under_age.status_code == 200
    assert under_age.json()["suitable_count"] == 0

    senior = client.post(
        "/api/v1/eligibility/check",
        json={
            "age": 68,
            "income_bracket": "below_limit",
            "has_gov_id": True,
            "has_bank_account": True,
            "is_local_resident": True,
            "has_prescription": True,
            "has_utility_in_name": True,
        },
    )
    assert senior.status_code == 200
    assert senior.json()["suitable_count"] == 8

    partial = client.post(
        "/api/v1/eligibility/check",
        json={
            "age": 62,
            "income_bracket": "above_limit",
            "has_gov_id": True,
            "has_bank_account": False,
            "is_local_resident": True,
        },
    )
    assert partial.status_code == 200
    body = partial.json()
    pension = next(
        item for item in body["other_schemes"] if item["scheme"]["id"] == "scheme_pension_1"
    )
    unmet_codes = {c["code"] for c in pension["unmet_criteria"]}
    assert {"low_income", "bank_account"}.issubset(unmet_codes)

    invalid = client.post("/api/v1/eligibility/check", json={"age": 150})
    assert invalid.status_code == 422
    assert invalid.json()["error"]["code"] == "VALIDATION_ERROR"


def test_documents_endpoints() -> None:
    all_docs = client.get("/api/v1/documents")
    assert all_docs.status_code == 200
    assert all_docs.json()["total"] == 4

    scheme_docs = client.get("/api/v1/schemes/scheme_health_2/documents", params={"lang": "ta"})
    assert scheme_docs.status_code == 200
    payload = scheme_docs.json()
    assert payload["total"] == 2
    assert payload["documents"][0]["title"] == "அடையாளச் சான்று"

    missing = client.get("/api/v1/schemes/missing_scheme/documents")
    assert missing.status_code == 404
    assert missing.json()["error"]["code"] == "SCHEME_NOT_FOUND"


def test_protected_routes_require_bearer_token() -> None:
    for path in ["/api/v1/auth/me", "/api/v1/me/favourites", "/api/v1/me/documents/progress"]:
        res = client.get(path)
        assert res.status_code == 401
        assert res.json()["error"]["code"] == "UNAUTHORIZED"

    bad_header = client.get("/api/v1/auth/me", headers={"Authorization": "Basic abc"})
    assert bad_header.status_code == 401
    assert bad_header.json()["error"]["code"] == "UNAUTHORIZED"
