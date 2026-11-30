part of 'agenda_bloc.dart';

/// Acciones que la interfaz envía al [AgendaBloc].
///
/// Los nombres terminan en participio (`Solicitada`, `Cambiado`...) para no
/// chocar con los casos de uso del dominio (`CrearEvento`, `EliminarEvento`...).
sealed class AgendaEvent {
  const AgendaEvent();
}

/// Carga (o recarga) los eventos y las categorías desde el repositorio.
final class AgendaCargaSolicitada extends AgendaEvent {
  const AgendaCargaSolicitada();
}

/// Crea un evento nuevo (sin `id`).
final class EventoCreacionSolicitada extends AgendaEvent {
  const EventoCreacionSolicitada(this.evento);

  final Evento evento;
}

/// Guarda los cambios de un evento existente (con `id`).
final class EventoActualizacionSolicitada extends AgendaEvent {
  const EventoActualizacionSolicitada(this.evento);

  final Evento evento;
}

/// Elimina el evento con el `id` indicado.
final class EventoEliminacionSolicitada extends AgendaEvent {
  const EventoEliminacionSolicitada(this.id);

  final int id;
}

/// Cambia un evento entre `pendiente` y `completado`.
final class EventoCompletadoAlternado extends AgendaEvent {
  const EventoCompletadoAlternado(this.evento);

  final Evento evento;
}

/// Selecciona un día en el calendario. `null` muestra todos los días.
final class DiaSeleccionado extends AgendaEvent {
  const DiaSeleccionado(this.dia);

  final DateTime? dia;
}

/// Filtra por prioridad. `null` quita el filtro.
final class FiltroPrioridadCambiado extends AgendaEvent {
  const FiltroPrioridadCambiado(this.prioridad);

  final Prioridad? prioridad;
}

/// Filtra por estado. `null` quita el filtro.
final class FiltroEstadoCambiado extends AgendaEvent {
  const FiltroEstadoCambiado(this.estado);

  final EstadoEvento? estado;
}

/// Filtra por categoría. `null` quita el filtro.
final class FiltroCategoriaCambiado extends AgendaEvent {
  const FiltroCategoriaCambiado(this.categoriaId);

  final int? categoriaId;
}

/// Quita los filtros de prioridad, estado y categoría.
final class FiltrosLimpiados extends AgendaEvent {
  const FiltrosLimpiados();
}

/// La interfaz ya mostró el [AgendaState.mensaje] (por ejemplo en un SnackBar).
final class MensajeMostrado extends AgendaEvent {
  const MensajeMostrado();
}
