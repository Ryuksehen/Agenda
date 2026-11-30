from fastapi import APIRouter, Depends
from psycopg import Connection

from app.db import get_connection
from app.schemas import HealthOut

router = APIRouter(tags=['Health'])


@router.get('/health', response_model=HealthOut)
def health() -> HealthOut:
    return HealthOut(status='ok')


@router.get('/health/db', response_model=HealthOut)
def health_db(conn: Connection = Depends(get_connection)) -> HealthOut:
    with conn.cursor() as cur:
        cur.execute('SELECT 1')
        cur.fetchone()
    return HealthOut(status='ok')
