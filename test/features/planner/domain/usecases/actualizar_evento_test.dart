import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_agenda/core/errors/failures.dart';
import 'package:gestor_agenda/features/planner/domain/entities/estado_evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/prioridad.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/actualizar_evento.dart';

import '../../../../helpers/fake_agenda_repository.dart';

void main() {
  late FakeAgendaRepository repository;
  late ActualizarEvento actualizarEvento;

  final existente = Evento(
    id: 1,
    titulo: 'Reunión de equipo',
    fechaInicio: DateTime(2026, 12, 1, 9),
    fechaFin: DateTime(2026, 12, 1, 10),
  );

  setUp(() {
    repository = FakeAgendaRepository(eventos: [existente]);
    actualizarEvento = ActualizarEvento(repository);
  });

  group('ActualizarEvento', () {
    test('actualiza un evento existente', () async {
      final actualizado = Evento(
        id: 1,
        titulo: 'Reunión de equipo (actualizada)',
        fechaInicio: DateTime(2026, 12, 1, 9),
        fechaFin: DateTime(2026, 12, 1, 11),
        prioridad: Prioridad.alta,
      );

      final resultado = await actualizarEvento(actualizado);

      expect(resultado.titulo, 'Reunión de equipo (actualizada)');
      expect(repository.eventos.single.titulo, 'Reunión de equipo (actualizada)');
      expect(repository.eventos.single.prioridad, Prioridad.alta);
    });

    test('permite marcar un evento como completado', () async {
      final completado = Evento(
        id: 1,
        titulo: 'Reunión de equipo',
        fechaInicio: DateTime(2026, 12, 1, 9),
        fechaFin: DateTime(2026, 12, 1, 10),
        estado: EstadoEvento.completado,
      );

      final resultado = await actualizarEvento(completado);

      expect(resultado.estado, EstadoEvento.completado);
      expect(repository.eventos.single.estado, EstadoEvento.completado);
    });

    test('permite quitar la fecha de fin', () async {
      final sinFin = Evento(
        id: 1,
        titulo: 'Reunión de equipo',
        fechaInicio: DateTime(2026, 12, 1, 9),
      );

      final resultado = await actualizarEvento(sinFin);

      expect(resultado.fechaFin, isNull);
    });

    test('rechaza un evento sin id', () async {
      final sinId = Evento(
        titulo: 'Reunión de equipo',
        fechaInicio: DateTime(2026, 12, 1, 9),
        fechaFin: DateTime(2026, 12, 1, 10),
      );

      await expectLater(
        actualizarEvento(sinId),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza un evento con id inválido', () async {
      final idInvalido = Evento(
        id: 0,
        titulo: 'Reunión de equipo',
        fechaInicio: DateTime(2026, 12, 1, 9),
        fechaFin: DateTime(2026, 12, 1, 10),
      );

      await expectLater(
        actualizarEvento(idInvalido),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza una fecha de fin anterior a la de inicio', () async {
      final invalido = Evento(
        id: 1,
        titulo: 'Reunión de equipo',
        fechaInicio: DateTime(2026, 12, 1, 10),
        fechaFin: DateTime(2026, 12, 1, 9),
      );

      await expectLater(
        actualizarEvento(invalido),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('propaga un evento inexistente', () async {
      final inexistente = Evento(
        id: 99,
        titulo: 'Evento que no existe',
        fechaInicio: DateTime(2026, 12, 1, 9),
        fechaFin: DateTime(2026, 12, 1, 10),
      );

      await expectLater(
        actualizarEvento(inexistente),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('propaga un fallo del repositorio', () async {
      repository.fallo = const ServerFailure();

      await expectLater(
        actualizarEvento(existente),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
