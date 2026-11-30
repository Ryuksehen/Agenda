import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_agenda/core/errors/failures.dart';
import 'package:gestor_agenda/features/planner/domain/entities/estado_evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/crear_evento.dart';

import '../../../../helpers/fake_agenda_repository.dart';

void main() {
  late FakeAgendaRepository repository;
  late CrearEvento crearEvento;

  setUp(() {
    repository = FakeAgendaRepository();
    crearEvento = CrearEvento(repository);
  });

  Evento eventoValido({String titulo = 'Reunión de equipo'}) => Evento(
        titulo: titulo,
        descripcion: 'Revisión semanal',
        fechaInicio: DateTime(2026, 12, 1, 9),
        fechaFin: DateTime(2026, 12, 1, 10),
      );

  group('CrearEvento', () {
    test('crea un evento válido y le asigna id', () async {
      final creado = await crearEvento(eventoValido());

      expect(creado.id, 1);
      expect(creado.titulo, 'Reunión de equipo');
      expect(repository.eventos, hasLength(1));
    });

    test('crea un evento sin fecha de fin', () async {
      final sinFin = Evento(
        titulo: 'Recordatorio',
        fechaInicio: DateTime(2026, 12, 1, 9),
      );

      final creado = await crearEvento(sinFin);

      expect(creado.fechaFin, isNull);
      expect(creado.estado, EstadoEvento.pendiente);
    });

    test('conserva el estado al crear un evento', () async {
      final completado = Evento(
        titulo: 'Reunión pasada',
        fechaInicio: DateTime(2026, 12, 1, 9),
        fechaFin: DateTime(2026, 12, 1, 10),
        estado: EstadoEvento.completado,
      );

      final creado = await crearEvento(completado);

      expect(creado.estado, EstadoEvento.completado);
    });

    test('rechaza un título vacío', () async {
      await expectLater(
        crearEvento(eventoValido(titulo: '')),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza un título con solo espacios', () async {
      await expectLater(
        crearEvento(eventoValido(titulo: '   ')),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza un título de más de 150 caracteres', () async {
      await expectLater(
        crearEvento(eventoValido(titulo: 'a' * 151)),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza un título que supera 150 caracteres contando espacios',
        () async {
      final titulo = '${'a' * 149}     ';

      await expectLater(
        crearEvento(eventoValido(titulo: titulo)),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza un evento que ya tiene id', () async {
      final conId = Evento(
        id: 5,
        titulo: 'Reunión de equipo',
        fechaInicio: DateTime(2026, 12, 1, 9),
        fechaFin: DateTime(2026, 12, 1, 10),
      );

      await expectLater(
        crearEvento(conId),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza una fecha de fin anterior a la de inicio', () async {
      final evento = Evento(
        titulo: 'Reunión de equipo',
        fechaInicio: DateTime(2026, 12, 1, 10),
        fechaFin: DateTime(2026, 12, 1, 9),
      );

      await expectLater(
        crearEvento(evento),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('propaga un fallo del repositorio', () async {
      repository.fallo = const NetworkFailure();

      await expectLater(
        crearEvento(eventoValido()),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });
}
