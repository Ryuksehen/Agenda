from collections.abc import Generator

from psycopg import Connection
from psycopg.rows import dict_row
from psycopg_pool import ConnectionPool

from app.config import get_settings

_pool: ConnectionPool | None = None


def init_pool() -> ConnectionPool:
    global _pool
    if _pool is not None:
        return _pool

    settings = get_settings()
    if not settings.database_url:
        raise RuntimeError('La variable de entorno DATABASE_URL es obligatoria.')

    _pool = ConnectionPool(
        conninfo=settings.database_url,
        min_size=1,
        max_size=5,
        check=ConnectionPool.check_connection,
        kwargs={
            'row_factory': dict_row,
            'options': '-c timezone=UTC',
            'connect_timeout': 15,
        },
    )
    return _pool


def close_pool() -> None:
    global _pool
    if _pool is not None:
        _pool.close()
        _pool = None


def get_connection() -> Generator[Connection, None, None]:
    pool = init_pool()
    with pool.connection() as conn:
        yield conn
