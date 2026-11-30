import '../entities/categoria.dart';
import '../repositories/agenda_repository.dart';

/// Devuelve las categorías disponibles para clasificar eventos.
class ObtenerCategorias {
  final AgendaRepository _repository;

  ObtenerCategorias(this._repository);

  Future<List<Categoria>> call() => _repository.obtenerCategorias();
}
