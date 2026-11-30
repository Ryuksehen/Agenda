from contextlib import asynccontextmanager

from fastapi import FastAPI, Request, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from psycopg.errors import (
    CheckViolation,
    ForeignKeyViolation,
    NotNullViolation,
    UniqueViolation,
)

from app.config import get_settings
from app.db import close_pool, init_pool
from app.routes.categorias import router as categorias_router
from app.routes.eventos import router as eventos_router
from app.routes.health import router as health_router


@asynccontextmanager
async def lifespan(_app: FastAPI):
    settings = get_settings()
    if settings.database_url:
        init_pool()
    yield
    close_pool()


def create_app() -> FastAPI:
    settings = get_settings()

    app = FastAPI(
        title='Gestor de Agenda API',
        description='API REST con FastAPI y Neon PostgreSQL para el Taller 3.',
        version='0.2.0',
        lifespan=lifespan,
    )

    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origins,
        allow_credentials=False,
        allow_methods=['*'],
        allow_headers=['*'],
    )

    @app.exception_handler(UniqueViolation)
    async def unique_violation_handler(
        _request: Request,
        _exc: UniqueViolation,
    ) -> JSONResponse:
        return JSONResponse(
            status_code=status.HTTP_409_CONFLICT,
            content={'detail': 'Ya existe un registro con ese valor único.'},
        )

    @app.exception_handler(ForeignKeyViolation)
    async def fk_violation_handler(
        _request: Request,
        _exc: ForeignKeyViolation,
    ) -> JSONResponse:
        return JSONResponse(
            status_code=status.HTTP_400_BAD_REQUEST,
            content={'detail': 'Referencia inválida: usuario o categoría inexistente.'},
        )

    @app.exception_handler(CheckViolation)
    @app.exception_handler(NotNullViolation)
    async def constraint_violation_handler(
        _request: Request,
        _exc: Exception,
    ) -> JSONResponse:
        return JSONResponse(
            status_code=status.HTTP_400_BAD_REQUEST,
            content={'detail': 'Los datos incumplen las restricciones de la base de datos.'},
        )

    @app.exception_handler(Exception)
    async def generic_error_handler(
        _request: Request,
        _exc: Exception,
    ) -> JSONResponse:
        return JSONResponse(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            content={'detail': 'Error interno del servidor.'},
        )

    app.include_router(health_router)
    app.include_router(categorias_router)
    app.include_router(eventos_router)

    return app


app = create_app()
