import 'package:gestor_agenda/core/errors/failures.dart';

import '../entities/evento.dart';
import '../repositories/agenda_repository.dart';
import 'validar_evento.dart';

/// Crea un evento después de validar sus reglas de negocio.
class CrearEvento {
  final AgendaRepository _repository;

  CrearEvento(this._repository);

  Future<Evento> call(Evento evento) async {
    if (!evento.esNuevo) {
      throw const ValidationFailure(
        'El evento ya tiene un id; use ActualizarEvento.',
      );
    }

    validarEvento(evento);
    return _repository.crearEvento(evento);
  }
}
