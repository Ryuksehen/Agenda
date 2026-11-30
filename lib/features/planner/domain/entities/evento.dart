import 'estado_evento.dart';
import 'prioridad.dart';

/// Evento de la agenda.
///
/// Es la entidad de dominio, independiente de Flutter y de la base de datos.
/// `id` es nulo mientras el evento no haya sido creado en Neon.
class Evento {
  final int? id;
  final String titulo;
  final String? descripcion;
  final DateTime fechaInicio;
  final DateTime? fechaFin;
  final Prioridad prioridad;
  final EstadoEvento estado;
  final int? categoriaId;

  const Evento({
    this.id,
    required this.titulo,
    this.descripcion,
    required this.fechaInicio,
    this.fechaFin,
    this.prioridad = Prioridad.media,
    this.estado = EstadoEvento.pendiente,
    this.categoriaId,
  });

  /// Un evento es nuevo cuando todavía no tiene id asignado por la base.
  bool get esNuevo => id == null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Evento &&
          id == other.id &&
          titulo == other.titulo &&
          descripcion == other.descripcion &&
          fechaInicio == other.fechaInicio &&
          fechaFin == other.fechaFin &&
          prioridad == other.prioridad &&
          estado == other.estado &&
          categoriaId == other.categoriaId;

  @override
  int get hashCode => Object.hash(
        id,
        titulo,
        descripcion,
        fechaInicio,
        fechaFin,
        prioridad,
        estado,
        categoriaId,
      );

  @override
  String toString() => 'Evento(id: $id, titulo: $titulo)';
}
