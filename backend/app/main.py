"""SeniorHub FastAPI application entrypoint."""

from __future__ import annotations

import uuid
from collections.abc import Awaitable, Callable

from fastapi import FastAPI, Request, Response
from fastapi.middleware.cors import CORSMiddleware

from .core.config import get_settings
from .core.exceptions import register_exception_handlers
from .data.schemes_data import SCHEMES_CATALOG
from .routers import auth, documents, eligibility, schemes, user_data
from .schemas.common import HealthResponse


def create_app() -> FastAPI:
    settings = get_settings()

    app = FastAPI(
        title=settings.app_name,
        version=settings.app_version,
        debug=settings.debug,
        description=(
            "Modular REST API for SeniorHub providing bilingual (English/Tamil) "
            "government schemes, full scheme details, eligibility checking, and "
            "required documents checklists."
        ),
        docs_url="/docs",
        redoc_url="/redoc",
    )

    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origins,
        allow_credentials=False,
        allow_methods=["GET", "POST", "OPTIONS"],
        allow_headers=["Authorization", "Content-Type", "X-Request-ID"],
    )

    @app.middleware("http")
    async def attach_request_id(
        request: Request,
        call_next: Callable[[Request], Awaitable[Response]],
    ) -> Response:
        request_id = request.headers.get("X-Request-ID") or uuid.uuid4().hex[:12]
        request.state.request_id = request_id
        response = await call_next(request)
        response.headers["X-Request-ID"] = request_id
        return response

    register_exception_handlers(app)

    @app.get("/health", response_model=HealthResponse, tags=["Health"])
    def health_check() -> HealthResponse:
        return HealthResponse(
            status="ok",
            app_name=settings.app_name,
            version=settings.app_version,
            schemes_count=len(SCHEMES_CATALOG),
        )

    prefix = settings.api_prefix.rstrip("/")
    app.include_router(schemes.router, prefix=prefix)
    app.include_router(eligibility.router, prefix=prefix)
    app.include_router(documents.router, prefix=prefix)
    app.include_router(auth.router, prefix=prefix)
    app.include_router(user_data.router, prefix=prefix)

    return app


app = create_app()
