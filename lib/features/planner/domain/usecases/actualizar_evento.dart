import 'package:gestor_agenda/core/errors/failures.dart';

import '../entities/evento.dart';
import '../repositories/agenda_repository.dart';
import 'validar_evento.dart';

/// Actualiza un evento existente después de validar sus reglas de negocio.
class ActualizarEvento {
  final AgendaRepository _repository;

  ActualizarEvento(this._repository);

  Future<Evento> call(Evento evento) async {
    final id = evento.id;
    if (id == null || id <= 0) {
      throw const ValidationFailure(
        'El evento debe tener un id válido para actualizarse.',
      );
    }

    validarEvento(evento);
    return _repository.actualizarEvento(evento);
  }
}
