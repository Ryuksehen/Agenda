import 'package:gestor_agenda/core/errors/failures.dart';

import '../repositories/agenda_repository.dart';

/// Elimina un evento por su id.
class EliminarEvento {
  final AgendaRepository _repository;

  EliminarEvento(this._repository);

  Future<void> call(int id) async {
    if (id <= 0) {
      throw const ValidationFailure('El id del evento no es válido.');
    }

    await _repository.eliminarEvento(id);
  }
}
