import 'package:gestor_agenda/features/planner/data/datasources/agenda_remote_datasource.dart';
import 'package:gestor_agenda/features/planner/data/models/categoria_model.dart';
import 'package:gestor_agenda/features/planner/data/models/evento_model.dart';

/// Implementación en memoria de [AgendaRemoteDataSource] para pruebas.
///
/// Permite simular respuestas exitosas y errores sin hacer HTTP.
class FakeAgendaRemoteDataSource implements AgendaRemoteDataSource {
  FakeAgendaRemoteDataSource({
    List<EventoModel>? eventos,
    List<CategoriaModel>? categorias,
    this.error,
    this.siguienteId = 1,
  }) : eventos = List<EventoModel>.of(eventos ?? const <EventoModel>[]),
       categorias = List<CategoriaModel>.of(
         categorias ?? const <CategoriaModel>[],
       );

  final List<EventoModel> eventos;
  final List<CategoriaModel> categorias;

  /// Si se asigna, todos los métodos lanzan este objeto.
  Object? error;

  /// Id que se asigna al siguiente evento creado.
  int siguienteId;

  int llamadasListar = 0;
  int llamadasCrear = 0;
  int llamadasActualizar = 0;
  int llamadasEliminar = 0;
  int llamadasCategorias = 0;

  EventoModel? ultimoCreado;
  EventoModel? ultimoActualizado;
  int? ultimoIdEliminado;

  void _lanzarSiHayError() {
    final errorActual = error;
    if (errorActual != null) {
      throw errorActual;
    }
  }

  @override
  Future<List<EventoModel>> listarEventos() async {
    llamadasListar++;
    _lanzarSiHayError();
    return List<EventoModel>.unmodifiable(eventos);
  }

  @override
  Future<EventoModel> crearEvento(EventoModel evento) async {
    llamadasCrear++;
    _lanzarSiHayError();
    ultimoCreado = evento;

    final creado = EventoModel(
      id: siguienteId++,
      titulo: evento.titulo,
      descripcion: evento.descripcion,
      fechaInicio: evento.fechaInicio,
      fechaFin: evento.fechaFin,
      prioridad: evento.prioridad,
      estado: evento.estado,
      categoriaId: evento.categoriaId,
    );
    eventos.add(creado);
    return creado;
  }

  @override
  Future<EventoModel> actualizarEvento(EventoModel evento) async {
    llamadasActualizar++;
    _lanzarSiHayError();
    ultimoActualizado = evento;

    final indice = eventos.indexWhere((item) => item.id == evento.id);
    if (indice != -1) {
      eventos[indice] = evento;
    }
    return evento;
  }

  @override
  Future<void> eliminarEvento(int id) async {
    llamadasEliminar++;
    _lanzarSiHayError();
    ultimoIdEliminado = id;
    eventos.removeWhere((evento) => evento.id == id);
  }

  @override
  Future<List<CategoriaModel>> obtenerCategorias() async {
    llamadasCategorias++;
    _lanzarSiHayError();
    return List<CategoriaModel>.unmodifiable(categorias);
  }
}
