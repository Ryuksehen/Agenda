from datetime import datetime

from fastapi import APIRouter, Depends, HTTPException, Query, Response, status
from psycopg import Connection

from app.config import get_settings
from app.db import get_connection
from app.schemas import (
    EstadoEventoEnum,
    EventoOut,
    EventoPayload,
    PrioridadEnum,
    to_utc_naive,
)

router = APIRouter(prefix='/eventos', tags=['Eventos'])

_EVENTO_SELECT = (
    'id, titulo, descripcion, fecha_inicio, fecha_fin, prioridad, '
    'estado, usuario_id, categoria_id, creado_en, actualizado_en'
)


def _validar_categoria_usuario(
    conn: Connection,
    categoria_id: int | None,
    usuario_id: int,
) -> None:
    if categoria_id is None:
        return
    with conn.cursor() as cur:
        cur.execute(
            'SELECT usuario_id FROM categorias WHERE id = %s',
            (categoria_id,),
        )
        row = cur.fetchone()
    if row is None:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail='La categoría especificada no existe.',
        )
    if row['usuario_id'] != usuario_id:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail='La categoría especificada no pertenece al usuario.',
        )


@router.get('', response_model=list[EventoOut])
def listar_eventos(
    usuario_id: int | None = Query(default=None, gt=0),
    estado: EstadoEventoEnum | None = Query(default=None),
    prioridad: PrioridadEnum | None = Query(default=None),
    categoria_id: int | None = Query(default=None, gt=0),
    desde: datetime | None = Query(default=None),
    hasta: datetime | None = Query(default=None),
    conn: Connection = Depends(get_connection),
) -> list[EventoOut]:
    conditions: list[str] = []
    params: list[object] = []

    if usuario_id is not None:
        conditions.append('usuario_id = %s')
        params.append(usuario_id)
    if estado is not None:
        conditions.append('estado = %s')
        params.append(estado.value)
    if prioridad is not None:
        conditions.append('prioridad = %s')
        params.append(prioridad.value)
    if categoria_id is not None:
        conditions.append('categoria_id = %s')
        params.append(categoria_id)
    if desde is not None:
        conditions.append('fecha_inicio >= %s')
        params.append(to_utc_naive(desde))
    if hasta is not None:
        conditions.append('fecha_inicio < %s')
        params.append(to_utc_naive(hasta))

    where_clause = f"WHERE {' AND '.join(conditions)}" if conditions else ''
    sql = (
        f'SELECT {_EVENTO_SELECT} FROM eventos '
        f'{where_clause} ORDER BY fecha_inicio ASC, id ASC'
    )

    with conn.cursor() as cur:
        cur.execute(sql, params)
        rows = cur.fetchall()
    return [EventoOut(**row) for row in rows]


@router.get('/{evento_id}', response_model=EventoOut)
def obtener_evento(
    evento_id: int,
    conn: Connection = Depends(get_connection),
) -> EventoOut:
    with conn.cursor() as cur:
        cur.execute(
            f'SELECT {_EVENTO_SELECT} FROM eventos WHERE id = %s',
            (evento_id,),
        )
        row = cur.fetchone()
    if row is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail='Evento no encontrado.',
        )
    return EventoOut(**row)


@router.post('', response_model=EventoOut, status_code=status.HTTP_201_CREATED)
def crear_evento(
    payload: EventoPayload,
    conn: Connection = Depends(get_connection),
) -> EventoOut:
    settings = get_settings()
    usuario_id = payload.usuario_id or settings.default_usuario_id
    _validar_categoria_usuario(conn, payload.categoria_id, usuario_id)

    fecha_inicio = to_utc_naive(payload.fecha_inicio)
    fecha_fin = (
        to_utc_naive(payload.fecha_fin) if payload.fecha_fin is not None else None
    )

    with conn.cursor() as cur:
        cur.execute(
            f'INSERT INTO eventos '
            '(titulo, descripcion, fecha_inicio, fecha_fin, prioridad, estado, usuario_id, categoria_id) '
            'VALUES (%s, %s, %s, %s, %s, %s, %s, %s) '
            f'RETURNING {_EVENTO_SELECT}',
            (
                payload.titulo.strip(),
                payload.descripcion,
                fecha_inicio,
                fecha_fin,
                payload.prioridad.value,
                payload.estado.value,
                usuario_id,
                payload.categoria_id,
            ),
        )
        row = cur.fetchone()
    conn.commit()
    return EventoOut(**row)


@router.put('/{evento_id}', response_model=EventoOut)
def actualizar_evento(
    evento_id: int,
    payload: EventoPayload,
    conn: Connection = Depends(get_connection),
) -> EventoOut:
    settings = get_settings()
    usuario_id = payload.usuario_id or settings.default_usuario_id
    _validar_categoria_usuario(conn, payload.categoria_id, usuario_id)

    fecha_inicio = to_utc_naive(payload.fecha_inicio)
    fecha_fin = (
        to_utc_naive(payload.fecha_fin) if payload.fecha_fin is not None else None
    )

    with conn.cursor() as cur:
        cur.execute(
            f'UPDATE eventos '
            'SET titulo = %s, descripcion = %s, fecha_inicio = %s, fecha_fin = %s, '
            'prioridad = %s, estado = %s, usuario_id = %s, categoria_id = %s, '
            'actualizado_en = CURRENT_TIMESTAMP '
            'WHERE id = %s '
            f'RETURNING {_EVENTO_SELECT}',
            (
                payload.titulo.strip(),
                payload.descripcion,
                fecha_inicio,
                fecha_fin,
                payload.prioridad.value,
                payload.estado.value,
                usuario_id,
                payload.categoria_id,
                evento_id,
            ),
        )
        row = cur.fetchone()
    if row is None:
        conn.rollback()
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail='Evento no encontrado.',
        )
    conn.commit()
    return EventoOut(**row)


@router.delete('/{evento_id}', status_code=status.HTTP_204_NO_CONTENT)
def eliminar_evento(
    evento_id: int,
    conn: Connection = Depends(get_connection),
) -> Response:
    with conn.cursor() as cur:
        cur.execute(
            'DELETE FROM eventos WHERE id = %s RETURNING id',
            (evento_id,),
        )
        row = cur.fetchone()
    if row is None:
        conn.rollback()
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail='Evento no encontrado.',
        )
    conn.commit()
    return Response(status_code=status.HTTP_204_NO_CONTENT)
