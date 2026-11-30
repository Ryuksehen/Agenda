from datetime import datetime, timezone
from enum import Enum
from typing import Annotated

from pydantic import BaseModel, ConfigDict, Field, PlainSerializer, model_validator


def _serialize_utc(value: datetime) -> str:
    if value.tzinfo is None:
        aware = value.replace(tzinfo=timezone.utc)
    else:
        aware = value.astimezone(timezone.utc)
    return aware.isoformat(timespec='milliseconds').replace('+00:00', 'Z')


UtcDateTime = Annotated[
    datetime,
    PlainSerializer(_serialize_utc, return_type=str, when_used='json'),
]


def to_utc_naive(value: datetime) -> datetime:
    if value.tzinfo is None:
        return value
    return value.astimezone(timezone.utc).replace(tzinfo=None)


class PrioridadEnum(str, Enum):
    baja = 'baja'
    media = 'media'
    alta = 'alta'


class EstadoEventoEnum(str, Enum):
    pendiente = 'pendiente'
    completado = 'completado'


class HealthOut(BaseModel):
    status: str


class CategoriaOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    nombre: str
    color: str
    usuario_id: int


class EventoPayload(BaseModel):
    titulo: str = Field(..., max_length=150)
    descripcion: str | None = None
    fecha_inicio: datetime
    fecha_fin: datetime | None = None
    prioridad: PrioridadEnum = PrioridadEnum.media
    estado: EstadoEventoEnum = EstadoEventoEnum.pendiente
    categoria_id: int | None = Field(default=None, gt=0)
    usuario_id: int | None = Field(default=None, gt=0)

    @model_validator(mode='after')
    def validate_business_rules(self) -> 'EventoPayload':
        if not self.titulo.strip():
            raise ValueError('El título es obligatorio.')
        if len(self.titulo) > 150:
            raise ValueError('El título no puede superar los 150 caracteres.')

        if self.fecha_fin is not None:
            inicio = to_utc_naive(self.fecha_inicio)
            fin = to_utc_naive(self.fecha_fin)
            if fin < inicio:
                raise ValueError(
                    'La fecha de fin no puede ser anterior a la fecha de inicio.'
                )
        return self


class EventoOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    titulo: str
    descripcion: str | None
    fecha_inicio: UtcDateTime
    fecha_fin: UtcDateTime | None
    prioridad: PrioridadEnum
    estado: EstadoEventoEnum
    usuario_id: int
    categoria_id: int | None
    creado_en: UtcDateTime
    actualizado_en: UtcDateTime
