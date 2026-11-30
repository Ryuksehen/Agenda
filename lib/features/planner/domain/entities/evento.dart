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

  /// Devuelve una copia con los campos indicados reemplazados.
  ///
  /// Los campos omitidos conservan su valor actual. Los campos nullable
  /// (`id`, `descripcion`, `fechaFin`, `categoriaId`) no se limpian pasando
  /// `null`; para eso se debe construir un [Evento] nuevo.
  Evento copyWith({
    int? id,
    String? titulo,
    String? descripcion,
    DateTime? fechaInicio,
    DateTime? fechaFin,
    Prioridad? prioridad,
    EstadoEvento? estado,
    int? categoriaId,
  }) {
    return Evento(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descripcion: descripcion ?? this.descripcion,
      fechaInicio: fechaInicio ?? this.fechaInicio,
      fechaFin: fechaFin ?? this.fechaFin,
      prioridad: prioridad ?? this.prioridad,
      estado: estado ?? this.estado,
      categoriaId: categoriaId ?? this.categoriaId,
    );
  }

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
