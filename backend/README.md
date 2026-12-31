# SeniorHub Backend (FastAPI)

Modular Python **FastAPI** backend providing bilingual (`en` / `ta`) APIs for **SeniorHub**: government schemes, scheme details, eligibility checking, and required documents, with strict Pydantic validation and consistent JSON error handling.

## Project Structure

```text
backend/
├── requirements.txt
├── .env.example
├── .gitignore
├── app/
│   ├── main.py                  # App factory, CORS, X-Request-ID middleware, /health
│   ├── core/
│   │   ├── config.py            # Environment settings (pydantic-settings)
│   │   └── exceptions.py        # Domain exceptions & structured JSON error handlers
│   ├── data/
│   │   └── schemes_data.py      # Bilingual sample schemes & documents catalog
│   ├── schemas/
│   │   ├── common.py            # Enums, HealthResponse, ErrorResponse
│   │   ├── scheme.py            # SchemeSummary, SchemeDetail, SchemeListResponse
│   │   ├── eligibility.py       # EligibilityRequest / EligibilityResponse
│   │   └── document.py          # DocumentItem / DocumentListResponse / SchemeDocumentsResponse
│   ├── services/
│   │   ├── scheme_service.py    # Search, filtering, pagination, localization
│   │   ├── eligibility_service.py # Rule evaluation matching Flutter EligibilityEvaluator
│   │   └── document_service.py  # Required document aggregation & per-scheme lookup
│   └── routers/
│       ├── schemes.py           # /api/v1/schemes endpoints
│       ├── eligibility.py       # /api/v1/eligibility/check endpoint
│       └── documents.py         # /api/v1/documents endpoints
└── tests/
    └── test_api.py              # pytest + TestClient API tests
```

## Endpoints

| Method | Path | Description |
|---|---|---|
| `GET` | `/health` | Service health check & total schemes count |
| `GET` | `/api/v1/schemes` | List/filter/search schemes (`category`, `q`, `min_age`, `lang`, `limit`, `offset`) |
| `GET` | `/api/v1/schemes/{scheme_id}` | Full scheme details including department, conditions, required docs, links & rules (`lang`) |
| `POST` | `/api/v1/eligibility/check` | Validate applicant age & answers and return `suitable_schemes` + `other_schemes` |
| `GET` | `/api/v1/documents` | Unique required documents across schemes (`category`, `lang`) |
| `GET` | `/api/v1/schemes/{scheme_id}/documents` | Required documents for a specific scheme (`lang`) |

Interactive OpenAPI documentation is available at `/docs` and `/redoc`.

## Consistent Error Format

All errors (`400`, `404`, `422`, `500`) return:

```json
{
  "error": {
    "code": "SCHEME_NOT_FOUND",
    "message": "Scheme 'does_not_exist' was not found.",
    "details": [{ "field": "scheme_id", "value": "does_not_exist" }],
    "request_id": "a1b2c3d4e5f6"
  }
}
```

## Setup & Run (Requires Python 3.11+)

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

Run tests:

```powershell
pytest -v
```

> **Note:** All scheme records and portal URLs in `app/data/schemes_data.py` are offline sample data mirroring `Source-Code/lib/services/seed_data_service.dart`. Replace with verified official department records before production release.
