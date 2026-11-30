import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestor_agenda/core/errors/failures.dart';
import 'package:gestor_agenda/features/planner/domain/entities/categoria.dart';
import 'package:gestor_agenda/features/planner/domain/entities/estado_evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/prioridad.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/actualizar_evento.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/crear_evento.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/eliminar_evento.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/listar_eventos.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/obtener_categorias.dart';

part 'agenda_event.dart';
part 'agenda_state.dart';

/// Gestiona el estado de la agenda.
///
/// Flujo: evento de la UI → caso de uso → repositorio → nuevo [AgendaState].
/// Los errores del dominio ([Failure]) se convierten en un mensaje en el
/// estado para que la UI lo muestre en un SnackBar.
class AgendaBloc extends Bloc<AgendaEvent, AgendaState> {
  AgendaBloc({
    required this._listarEventos,
    required this._obtenerCategorias,
    required this._crearEvento,
    required this._actualizarEvento,
    required this._eliminarEvento,
  }) : super(const AgendaState()) {
    on<AgendaCargaSolicitada>(_onCargaSolicitada);
    on<EventoCreacionSolicitada>(_onCreacionSolicitada);
    on<EventoActualizacionSolicitada>(_onActualizacionSolicitada);
    on<EventoEliminacionSolicitada>(_onEliminacionSolicitada);
    on<EventoCompletadoAlternado>(_onCompletadoAlternado);
    on<DiaSeleccionado>(_onDiaSeleccionado);
    on<FiltroPrioridadCambiado>(_onFiltroPrioridadCambiado);
    on<FiltroEstadoCambiado>(_onFiltroEstadoCambiado);
    on<FiltroCategoriaCambiado>(_onFiltroCategoriaCambiado);
    on<FiltrosLimpiados>(_onFiltrosLimpiados);
    on<MensajeMostrado>(_onMensajeMostrado);
  }

  final ListarEventos _listarEventos;
  final ObtenerCategorias _obtenerCategorias;
  final CrearEvento _crearEvento;
  final ActualizarEvento _actualizarEvento;
  final EliminarEvento _eliminarEvento;

  Future<void> _onCargaSolicitada(
    AgendaCargaSolicitada event,
    Emitter<AgendaState> emit,
  ) async {
    emit(state.copyWith(status: AgendaStatus.cargando, mensaje: () => null));
    try {
      final resultados = await Future.wait<Object>(<Future<Object>>[
        _listarEventos(),
        _obtenerCategorias(),
      ]);
      emit(
        state.copyWith(
          status: AgendaStatus.cargado,
          eventos: _ordenar(resultados[0] as List<Evento>),
          categorias: List<Categoria>.unmodifiable(
            resultados[1] as List<Categoria>,
          ),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: AgendaStatus.fallo,
          mensaje: () => _mensajeDe(error),
          tipoMensaje: () => TipoMensaje.error,
        ),
      );
    }
  }

  Future<void> _onCreacionSolicitada(
    EventoCreacionSolicitada event,
    Emitter<AgendaState> emit,
  ) {
    return _ejecutar(
      emit,
      accion: () => _crearEvento(event.evento),
      alTerminar: (Evento creado) => <Evento>[...state.eventos, creado],
      mensajeExito: 'Evento creado.',
    );
  }

  Future<void> _onActualizacionSolicitada(
    EventoActualizacionSolicitada event,
    Emitter<AgendaState> emit,
  ) {
    return _ejecutar(
      emit,
      accion: () => _actualizarEvento(event.evento),
      alTerminar: _reemplazar,
      mensajeExito: 'Evento actualizado.',
    );
  }

  Future<void> _onEliminacionSolicitada(
    EventoEliminacionSolicitada event,
    Emitter<AgendaState> emit,
  ) {
    return _ejecutar(
      emit,
      accion: () => _eliminarEvento(event.id),
      alTerminar: (_) =>
          state.eventos.where((e) => e.id != event.id).toList(),
      mensajeExito: 'Evento eliminado.',
    );
  }

  Future<void> _onCompletadoAlternado(
    EventoCompletadoAlternado event,
    Emitter<AgendaState> emit,
  ) {
    final completado = event.evento.estado == EstadoEvento.completado;
    return _ejecutar(
      emit,
      accion: () => _actualizarEvento(
        event.evento.copyWith(
          estado: completado ? EstadoEvento.pendiente : EstadoEvento.completado,
        ),
      ),
      alTerminar: _reemplazar,
      mensajeExito: completado
          ? 'Evento marcado como pendiente.'
          : 'Evento completado.',
    );
  }

  void _onDiaSeleccionado(DiaSeleccionado event, Emitter<AgendaState> emit) {
    final dia = event.dia;
    emit(
      state.copyWith(
        diaSeleccionado: () =>
            dia == null ? null : DateTime(dia.year, dia.month, dia.day),
      ),
    );
  }

  void _onFiltroPrioridadCambiado(
    FiltroPrioridadCambiado event,
    Emitter<AgendaState> emit,
  ) {
    emit(state.copyWith(filtroPrioridad: () => event.prioridad));
  }

  void _onFiltroEstadoCambiado(
    FiltroEstadoCambiado event,
    Emitter<AgendaState> emit,
  ) {
    emit(state.copyWith(filtroEstado: () => event.estado));
  }

  void _onFiltroCategoriaCambiado(
    FiltroCategoriaCambiado event,
    Emitter<AgendaState> emit,
  ) {
    emit(state.copyWith(filtroCategoriaId: () => event.categoriaId));
  }

  void _onFiltrosLimpiados(FiltrosLimpiados event, Emitter<AgendaState> emit) {
    emit(
      state.copyWith(
        filtroPrioridad: () => null,
        filtroEstado: () => null,
        filtroCategoriaId: () => null,
      ),
    );
  }

  void _onMensajeMostrado(MensajeMostrado event, Emitter<AgendaState> emit) {
    emit(state.copyWith(mensaje: () => null, tipoMensaje: () => null));
  }

  /// Plantilla común de crear, actualizar, eliminar y completar:
  /// marca `procesando`, ejecuta el caso de uso y actualiza la lista local
  /// sin volver a pedir todos los eventos a la API.
  Future<void> _ejecutar<T>(
    Emitter<AgendaState> emit, {
    required Future<T> Function() accion,
    required List<Evento> Function(T resultado) alTerminar,
    required String mensajeExito,
  }) async {
    emit(state.copyWith(procesando: true, mensaje: () => null));
    try {
      final resultado = await accion();
      emit(
        state.copyWith(
          procesando: false,
          eventos: _ordenar(alTerminar(resultado)),
          mensaje: () => mensajeExito,
          tipoMensaje: () => TipoMensaje.exito,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          procesando: false,
          mensaje: () => _mensajeDe(error),
          tipoMensaje: () => TipoMensaje.error,
        ),
      );
    }
  }

  List<Evento> _reemplazar(Evento actualizado) => state.eventos
      .map((e) => e.id == actualizado.id ? actualizado : e)
      .toList();

  static List<Evento> _ordenar(List<Evento> eventos) {
    final copia = List<Evento>.of(eventos)
      ..sort((a, b) => a.fechaInicio.compareTo(b.fechaInicio));
    return List<Evento>.unmodifiable(copia);
  }

  static String _mensajeDe(Object error) {
    if (error is Failure) return error.mensaje;
    return 'Ocurrió un error inesperado.';
  }
}
