import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_agenda/core/errors/failures.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/eliminar_evento.dart';

import '../../../../helpers/fake_agenda_repository.dart';

void main() {
  late FakeAgendaRepository repository;
  late EliminarEvento eliminarEvento;

  final existente = Evento(
    id: 1,
    titulo: 'Reunión de equipo',
    fechaInicio: DateTime(2026, 12, 1, 9),
    fechaFin: DateTime(2026, 12, 1, 10),
  );

  setUp(() {
    repository = FakeAgendaRepository(eventos: [existente]);
    eliminarEvento = EliminarEvento(repository);
  });

  group('EliminarEvento', () {
    test('elimina un evento existente', () async {
      await eliminarEvento(1);

      expect(repository.eventos, isEmpty);
    });

    test('rechaza un id cero', () async {
      await expectLater(
        eliminarEvento(0),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza un id negativo', () async {
      await expectLater(
        eliminarEvento(-1),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('propaga un evento inexistente', () async {
      await expectLater(
        eliminarEvento(99),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('propaga un fallo del repositorio', () async {
      repository.fallo = const NetworkFailure();

      await expectLater(
        eliminarEvento(1),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });
}
