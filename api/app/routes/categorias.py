from fastapi import APIRouter, Depends, HTTPException, Query, status
from psycopg import Connection

from app.db import get_connection
from app.schemas import CategoriaOut

router = APIRouter(prefix='/categorias', tags=['Categorías'])


@router.get('', response_model=list[CategoriaOut])
def listar_categorias(
    usuario_id: int | None = Query(default=None, gt=0),
    conn: Connection = Depends(get_connection),
) -> list[CategoriaOut]:
    with conn.cursor() as cur:
        if usuario_id is None:
            cur.execute(
                'SELECT id, nombre, color_hex AS color, usuario_id '
                'FROM categorias ORDER BY id ASC'
            )
        else:
            cur.execute(
                'SELECT id, nombre, color_hex AS color, usuario_id '
                'FROM categorias WHERE usuario_id = %s ORDER BY id ASC',
                (usuario_id,),
            )
        rows = cur.fetchall()
    return [CategoriaOut(**row) for row in rows]


@router.get('/{categoria_id}', response_model=CategoriaOut)
def obtener_categoria(
    categoria_id: int,
    conn: Connection = Depends(get_connection),
) -> CategoriaOut:
    with conn.cursor() as cur:
        cur.execute(
            'SELECT id, nombre, color_hex AS color, usuario_id '
            'FROM categorias WHERE id = %s',
            (categoria_id,),
        )
        row = cur.fetchone()
    if row is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail='Categoría no encontrada.',
        )
    return CategoriaOut(**row)
