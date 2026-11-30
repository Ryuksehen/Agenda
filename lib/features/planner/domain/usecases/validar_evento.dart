import 'package:gestor_agenda/core/errors/failures.dart';

import '../entities/evento.dart';

/// Reglas de negocio que debe cumplir un evento antes de crearse o actualizarse.
void validarEvento(Evento evento) {
  final titulo = evento.titulo.trim();

  if (titulo.isEmpty) {
    throw const ValidationFailure('El título es obligatorio.');
  }

  if (evento.titulo.length > 150) {
    throw const ValidationFailure(
      'El título no puede superar los 150 caracteres.',
    );
  }

  final fechaFin = evento.fechaFin;
  if (fechaFin != null && fechaFin.isBefore(evento.fechaInicio)) {
    throw const ValidationFailure(
      'La fecha de fin no puede ser anterior a la fecha de inicio.',
    );
  }
}
