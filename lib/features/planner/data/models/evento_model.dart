import 'package:gestor_agenda/core/errors/exceptions.dart';
import 'package:gestor_agenda/features/planner/domain/entities/estado_evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/prioridad.dart';

/// Modelo de datos para serializar y deserializar [Evento] desde JSON.
class EventoModel extends Evento {
  const EventoModel({
    super.id,
    required super.titulo,
    super.descripcion,
    required super.fechaInicio,
    super.fechaFin,
    super.prioridad = Prioridad.media,
    super.estado = EstadoEvento.pendiente,
    super.categoriaId,
  });

  factory EventoModel.fromEntity(Evento evento) {
    if (evento is EventoModel) return evento;
    return EventoModel(
      id: evento.id,
      titulo: evento.titulo,
      descripcion: evento.descripcion,
      fechaInicio: evento.fechaInicio,
      fechaFin: evento.fechaFin,
      prioridad: evento.prioridad,
      estado: evento.estado,
      categoriaId: evento.categoriaId,
    );
  }

  factory EventoModel.fromJson(Map<String, dynamic> json) {
    return EventoModel(
      id: _parseOptionalInt(json['id'], 'id'),
      titulo: _parseRequiredString(json['titulo'], 'titulo'),
      descripcion: _parseOptionalString(json['descripcion'], 'descripcion'),
      fechaInicio: _parseRequiredDateTime(
        json['fecha_inicio'],
        'fecha_inicio',
      ),
      fechaFin: _parseOptionalDateTime(json['fecha_fin'], 'fecha_fin'),
      prioridad: _parsePrioridad(json['prioridad']),
      estado: _parseEstado(json['estado']),
      categoriaId: _parseOptionalInt(json['categoria_id'], 'categoria_id'),
    );
  }

  Evento toEntity() => Evento(
    id: id,
    titulo: titulo,
    descripcion: descripcion,
    fechaInicio: fechaInicio,
    fechaFin: fechaFin,
    prioridad: prioridad,
    estado: estado,
    categoriaId: categoriaId,
  );

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (id != null) 'id': id,
      ...toPayloadJson(),
    };
  }

  /// Cuerpo JSON enviado en `POST /eventos` y `PUT /eventos/{id}`.
  Map<String, dynamic> toPayloadJson() {
    return <String, dynamic>{
      'titulo': titulo,
      'descripcion': descripcion,
      'fecha_inicio': fechaInicio.toUtc().toIso8601String(),
      'fecha_fin': fechaFin?.toUtc().toIso8601String(),
      'prioridad': prioridad.name,
      'estado': estado.name,
      'categoria_id': categoriaId,
    };
  }

  static String _parseRequiredString(Object? value, String field) {
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
    throw ValidationException('Campo "$field" inválido en EventoModel.');
  }

  static String? _parseOptionalString(Object? value, String field) {
    if (value == null) return null;
    if (value is String) return value;
    throw ValidationException('Campo "$field" debe ser texto o null.');
  }

  static int? _parseOptionalInt(Object? value, String field) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw ValidationException('Campo "$field" debe ser entero o null.');
  }

  static DateTime _parseRequiredDateTime(Object? value, String field) {
    final parsed = _parseOptionalDateTime(value, field);
    if (parsed != null) return parsed;
    throw ValidationException('Campo "$field" requerido y en formato ISO-8601.');
  }

  static DateTime? _parseOptionalDateTime(Object? value, String field) {
    if (value == null) return null;
    if (value is DateTime) return value.toLocal();
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed.toLocal();
    }
    throw ValidationException('Campo "$field" debe ser una fecha ISO-8601 válida.');
  }

  static Prioridad _parsePrioridad(Object? value) {
    if (value == null) return Prioridad.media;
    if (value is String) {
      for (final item in Prioridad.values) {
        if (item.name == value) return item;
      }
    }
    throw const ValidationException('Campo "prioridad" inválido en EventoModel.');
  }

  static EstadoEvento _parseEstado(Object? value) {
    if (value == null) return EstadoEvento.pendiente;
    if (value is String) {
      for (final item in EstadoEvento.values) {
        if (item.name == value) return item;
      }
    }
    throw const ValidationException('Campo "estado" inválido en EventoModel.');
  }
}
