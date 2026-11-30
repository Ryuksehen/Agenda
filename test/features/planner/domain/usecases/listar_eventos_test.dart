import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_agenda/core/errors/failures.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/listar_eventos.dart';

import '../../../../helpers/fake_agenda_repository.dart';

void main() {
  late FakeAgendaRepository repository;
  late ListarEventos listarEventos;

  final eventos = [
    Evento(
      id: 1,
      titulo: 'Reunión de equipo',
      fechaInicio: DateTime(2026, 12, 1, 9),
      fechaFin: DateTime(2026, 12, 1, 10),
    ),
    Evento(
      id: 2,
      titulo: 'Control médico',
      fechaInicio: DateTime(2026, 12, 3, 13, 30),
      fechaFin: DateTime(2026, 12, 3, 14, 30),
    ),
  ];

  setUp(() {
    repository = FakeAgendaRepository(eventos: eventos);
    listarEventos = ListarEventos(repository);
  });

  group('ListarEventos', () {
    test('devuelve los eventos del repositorio', () async {
      final resultado = await listarEventos();

      expect(resultado, hasLength(2));
      expect(
        resultado.map((evento) => evento.titulo),
        ['Reunión de equipo', 'Control médico'],
      );
    });

    test('devuelve una lista vacía cuando no hay eventos', () async {
      final sinEventos = ListarEventos(FakeAgendaRepository());

      final resultado = await sinEventos();

      expect(resultado, isEmpty);
    });

    test('propaga un fallo del repositorio', () async {
      repository.fallo = const NetworkFailure();

      await expectLater(
        listarEventos(),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });
}
