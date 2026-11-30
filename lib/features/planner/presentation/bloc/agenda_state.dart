part of 'agenda_bloc.dart';

/// Situación de la carga inicial de la agenda.
enum AgendaStatus {
  /// Todavía no se ha pedido la carga.
  inicial,

  /// Cargando eventos y categorías.
  cargando,

  /// Datos cargados; la lista puede estar vacía.
  cargado,

  /// La carga falló; ver [AgendaState.mensaje].
  fallo,
}

/// Tipo de mensaje para que la interfaz elija el estilo del SnackBar.
enum TipoMensaje { exito, error }

/// Estado único e inmutable del [AgendaBloc].
///
/// Guarda los datos (`eventos`, `categorias`), los filtros activos y un
/// mensaje opcional para el usuario. Las listas filtradas se calculan con
/// [eventosFiltrados] y [eventosDelDia].
class AgendaState {
  const AgendaState({
    this.status = AgendaStatus.inicial,
    this.eventos = const <Evento>[],
    this.categorias = const <Categoria>[],
    this.procesando = false,
    this.diaSeleccionado,
    this.filtroPrioridad,
    this.filtroEstado,
    this.filtroCategoriaId,
    this.mensaje,
    this.tipoMensaje,
  });

  final AgendaStatus status;

  /// Todos los eventos, ordenados por `fechaInicio`.
  final List<Evento> eventos;

  final List<Categoria> categorias;

  /// `true` mientras se crea, actualiza o elimina un evento.
  final bool procesando;

  /// Día elegido en el calendario (sin hora). `null` = todos los días.
  final DateTime? diaSeleccionado;

  final Prioridad? filtroPrioridad;
  final EstadoEvento? filtroEstado;
  final int? filtroCategoriaId;

  /// Mensaje pendiente de mostrar al usuario. Se limpia con [MensajeMostrado].
  final String? mensaje;
  final TipoMensaje? tipoMensaje;

  bool get hayFiltros =>
      filtroPrioridad != null ||
      filtroEstado != null ||
      filtroCategoriaId != null;

  /// Eventos que cumplen los filtros de prioridad, estado y categoría.
  List<Evento> get eventosFiltrados => eventos
      .where(
        (e) =>
            (filtroPrioridad == null || e.prioridad == filtroPrioridad) &&
            (filtroEstado == null || e.estado == filtroEstado) &&
            (filtroCategoriaId == null || e.categoriaId == filtroCategoriaId),
      )
      .toList(growable: false);

  /// [eventosFiltrados] que ocurren en [diaSeleccionado].
  ///
  /// Un evento de varios días aparece en cada día entre su inicio y su fin,
  /// igual que los marcadores de `AgendaCalendar`.
  List<Evento> get eventosDelDia {
    final dia = diaSeleccionado;
    if (dia == null) return eventosFiltrados;
    return eventosFiltrados
        .where((e) => ocurreEnDia(e, dia))
        .toList(growable: false);
  }

  /// Busca la categoría de un evento para pintarla en `EventCard`.
  Categoria? categoriaDe(Evento evento) {
    final id = evento.categoriaId;
    if (id == null) return null;
    for (final categoria in categorias) {
      if (categoria.id == id) return categoria;
    }
    return null;
  }

  /// Devuelve una copia con los campos indicados reemplazados.
  ///
  /// Los campos nullable se pasan como función para poder limpiarlos:
  /// `copyWith(filtroEstado: () => null)`.
  AgendaState copyWith({
    AgendaStatus? status,
    List<Evento>? eventos,
    List<Categoria>? categorias,
    bool? procesando,
    DateTime? Function()? diaSeleccionado,
    Prioridad? Function()? filtroPrioridad,
    EstadoEvento? Function()? filtroEstado,
    int? Function()? filtroCategoriaId,
    String? Function()? mensaje,
    TipoMensaje? Function()? tipoMensaje,
  }) {
    return AgendaState(
      status: status ?? this.status,
      eventos: eventos ?? this.eventos,
      categorias: categorias ?? this.categorias,
      procesando: procesando ?? this.procesando,
      diaSeleccionado:
          diaSeleccionado != null ? diaSeleccionado() : this.diaSeleccionado,
      filtroPrioridad:
          filtroPrioridad != null ? filtroPrioridad() : this.filtroPrioridad,
      filtroEstado: filtroEstado != null ? filtroEstado() : this.filtroEstado,
      filtroCategoriaId: filtroCategoriaId != null
          ? filtroCategoriaId()
          : this.filtroCategoriaId,
      mensaje: mensaje != null ? mensaje() : this.mensaje,
      tipoMensaje: tipoMensaje != null ? tipoMensaje() : this.tipoMensaje,
    );
  }

  @override
  String toString() =>
      'AgendaState(status: $status, eventos: ${eventos.length}, '
      'procesando: $procesando, mensaje: $mensaje)';
}

/// Indica si [evento] ocurre en el día [dia] (se ignora la hora).
bool ocurreEnDia(Evento evento, DateTime dia) {
  final d = DateTime(dia.year, dia.month, dia.day);
  final inicio = DateTime(
    evento.fechaInicio.year,
    evento.fechaInicio.month,
    evento.fechaInicio.day,
  );
  final finOriginal = evento.fechaFin;
  var fin = finOriginal == null
      ? inicio
      : DateTime(finOriginal.year, finOriginal.month, finOriginal.day);
  if (fin.isBefore(inicio)) fin = inicio;
  return !d.isBefore(inicio) && !d.isAfter(fin);
}
