import '../entities/evento.dart';
import '../repositories/agenda_repository.dart';

/// Devuelve todos los eventos de la agenda.
class ListarEventos {
  final AgendaRepository _repository;

  ListarEventos(this._repository);

  Future<List<Evento>> call() => _repository.listarEventos();
}
