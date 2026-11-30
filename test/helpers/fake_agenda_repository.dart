import 'package:gestor_agenda/core/errors/failures.dart';
import 'package:gestor_agenda/features/planner/domain/entities/categoria.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';
import 'package:gestor_agenda/features/planner/domain/repositories/agenda_repository.dart';

/// Implementación en memoria de [AgendaRepository] para pruebas.
///
/// Vive en `test/helpers/` porque no debe llegar al código de producción.
class FakeAgendaRepository implements AgendaRepository {
  FakeAgendaRepository({
    List<Evento>? eventos,
    List<Categoria>? categorias,
    this.fallo,
  })  : _eventos = List<Evento>.of(eventos ?? const <Evento>[]),
        _categorias = List<Categoria>.of(categorias ?? const <Categoria>[]) {
    for (final evento in _eventos) {
      final id = evento.id;
      if (id != null && id >= _siguienteId) {
        _siguienteId = id + 1;
      }
    }
  }

  final List<Evento> _eventos;
  final List<Categoria> _categorias;

  /// Si se asigna, todas las operaciones lanzan este fallo.
  Failure? fallo;

  int _siguienteId = 1;

  List<Evento> get eventos => List<Evento>.unmodifiable(_eventos);

  List<Categoria> get categorias => List<Categoria>.unmodifiable(_categorias);

  void _lanzarSiHayFallo() {
    final falloActual = fallo;
    if (falloActual != null) {
      throw falloActual;
    }
  }

  @override
  Future<List<Evento>> listarEventos() async {
    _lanzarSiHayFallo();
    return List<Evento>.unmodifiable(_eventos);
  }

  @override
  Future<Evento> crearEvento(Evento evento) async {
    _lanzarSiHayFallo();
    final creado = Evento(
      id: _siguienteId++,
      titulo: evento.titulo,
      descripcion: evento.descripcion,
      fechaInicio: evento.fechaInicio,
      fechaFin: evento.fechaFin,
      prioridad: evento.prioridad,
      estado: evento.estado,
      categoriaId: evento.categoriaId,
    );
    _eventos.add(creado);
    return creado;
  }

  @override
  Future<Evento> actualizarEvento(Evento evento) async {
    _lanzarSiHayFallo();
    final indice = _eventos.indexWhere((e) => e.id == evento.id);
    if (indice == -1) {
      throw const NotFoundFailure('No se encontró el evento a actualizar.');
    }
    _eventos[indice] = evento;
    return evento;
  }

  @override
  Future<void> eliminarEvento(int id) async {
    _lanzarSiHayFallo();
    final cantidadAntes = _eventos.length;
    _eventos.removeWhere((evento) => evento.id == id);
    if (_eventos.length == cantidadAntes) {
      throw const NotFoundFailure('No se encontró el evento a eliminar.');
    }
  }

  @override
  Future<List<Categoria>> obtenerCategorias() async {
    _lanzarSiHayFallo();
    return List<Categoria>.unmodifiable(_categorias);
  }
}
