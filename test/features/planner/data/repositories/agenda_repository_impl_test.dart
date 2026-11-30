import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_agenda/core/errors/exceptions.dart';
import 'package:gestor_agenda/core/errors/failures.dart';
import 'package:gestor_agenda/features/planner/data/models/categoria_model.dart';
import 'package:gestor_agenda/features/planner/data/models/evento_model.dart';
import 'package:gestor_agenda/features/planner/data/repositories/agenda_repository_impl.dart';
import 'package:gestor_agenda/features/planner/domain/entities/categoria.dart';
import 'package:gestor_agenda/features/planner/domain/entities/estado_evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/prioridad.dart';

import '../../../../helpers/fake_agenda_remote_datasource.dart';

void main() {
  late FakeAgendaRemoteDataSource fake;
  late AgendaRepositoryImpl repository;

  setUp(() {
    fake = FakeAgendaRemoteDataSource();
    repository = AgendaRepositoryImpl(remoteDataSource: fake);
  });

  EventoModel modeloEvento({
    int? id = 1,
    String titulo = 'Reunión de equipo',
    DateTime? fechaFin,
    Prioridad prioridad = Prioridad.alta,
    EstadoEvento estado = EstadoEvento.pendiente,
    int? categoriaId = 2,
  }) {
    return EventoModel(
      id: id,
      titulo: titulo,
      descripcion: 'Revisión semanal',
      fechaInicio: DateTime(2026, 12, 1, 9),
      fechaFin: fechaFin,
      prioridad: prioridad,
      estado: estado,
      categoriaId: categoriaId,
    );
  }

  group('listarEventos', () {
    test(
      'mapea modelos a entidades y conserva fechaFin nula y estado',
      () async {
        fake.eventos.addAll(<EventoModel>[
          modeloEvento(id: 1, fechaFin: DateTime(2026, 12, 1, 10)),
          modeloEvento(
            id: 2,
            titulo: 'Recordatorio',
            estado: EstadoEvento.completado,
            categoriaId: null,
          ),
        ]);

        final eventos = await repository.listarEventos();

        expect(eventos, hasLength(2));
        expect(eventos.first, isA<Evento>());
        expect(eventos.first.id, 1);
        expect(eventos.first.titulo, 'Reunión de equipo');
        expect(eventos.first.fechaFin, DateTime(2026, 12, 1, 10));
        expect(eventos.first.prioridad, Prioridad.alta);
        expect(eventos.first.estado, EstadoEvento.pendiente);
        expect(eventos.first.categoriaId, 2);
        expect(eventos.last.fechaFin, isNull);
        expect(eventos.last.estado, EstadoEvento.completado);
        expect(eventos.last.categoriaId, isNull);
        expect(fake.llamadasListar, 1);
      },
    );
  });

  group('crearEvento', () {
    test(
      'convierte la entidad, llama al datasource y devuelve el id',
      () async {
        fake.siguienteId = 7;
        final evento = Evento(
          titulo: 'Nuevo evento',
          descripcion: 'Descripción',
          fechaInicio: DateTime(2026, 12, 3, 9),
          fechaFin: DateTime(2026, 12, 3, 10),
          prioridad: Prioridad.media,
          estado: EstadoEvento.pendiente,
          categoriaId: 3,
        );

        final creado = await repository.crearEvento(evento);

        expect(fake.llamadasCrear, 1);
        expect(fake.ultimoCreado, isA<EventoModel>());
        expect(fake.ultimoCreado!.id, isNull);
        expect(fake.ultimoCreado!.titulo, 'Nuevo evento');
        expect(fake.ultimoCreado!.fechaFin, DateTime(2026, 12, 3, 10));
        expect(fake.ultimoCreado!.prioridad, Prioridad.media);
        expect(fake.ultimoCreado!.estado, EstadoEvento.pendiente);
        expect(fake.ultimoCreado!.categoriaId, 3);
        expect(creado.id, 7);
        expect(creado.titulo, 'Nuevo evento');
        expect(creado.fechaFin, DateTime(2026, 12, 3, 10));
      },
    );

    test('conserva fechaFin nula y estado completado', () async {
      fake.siguienteId = 2;
      final evento = Evento(
        titulo: 'Evento sin fin',
        fechaInicio: DateTime(2026, 12, 4, 9),
        estado: EstadoEvento.completado,
      );

      final creado = await repository.crearEvento(evento);

      expect(fake.ultimoCreado!.fechaFin, isNull);
      expect(fake.ultimoCreado!.estado, EstadoEvento.completado);
      expect(creado.fechaFin, isNull);
      expect(creado.estado, EstadoEvento.completado);
    });
  });

  group('actualizarEvento', () {
    test('envía el id y devuelve la entidad actualizada', () async {
      final evento = Evento(
        id: 9,
        titulo: 'Evento actualizado',
        fechaInicio: DateTime(2026, 12, 5, 9),
        fechaFin: null,
        prioridad: Prioridad.baja,
        estado: EstadoEvento.completado,
      );

      final actualizado = await repository.actualizarEvento(evento);

      expect(fake.llamadasActualizar, 1);
      expect(fake.ultimoActualizado!.id, 9);
      expect(fake.ultimoActualizado!.fechaFin, isNull);
      expect(fake.ultimoActualizado!.estado, EstadoEvento.completado);
      expect(actualizado.id, 9);
      expect(actualizado.titulo, 'Evento actualizado');
      expect(actualizado.fechaFin, isNull);
      expect(actualizado.estado, EstadoEvento.completado);
    });
  });

  group('eliminarEvento', () {
    test('reenvía el id al datasource', () async {
      await repository.eliminarEvento(5);

      expect(fake.llamadasEliminar, 1);
      expect(fake.ultimoIdEliminado, 5);
    });

    test('también traduce errores del datasource', () async {
      fake.error = const NetworkException('sin red');

      await expectLater(
        repository.eliminarEvento(1),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });

  group('obtenerCategorias', () {
    test('mapea modelos de categoría a entidades', () async {
      fake.categorias.addAll(const <CategoriaModel>[
        CategoriaModel(id: 1, nombre: 'Trabajo', colorHex: '#1E88E5'),
        CategoriaModel(id: 2, nombre: 'Personal', colorHex: '#43A047'),
      ]);

      final categorias = await repository.obtenerCategorias();

      expect(categorias, hasLength(2));
      expect(categorias.first, isA<Categoria>());
      expect(categorias.first.nombre, 'Trabajo');
      expect(categorias.first.colorHex, '#1E88E5');
      expect(categorias.last.nombre, 'Personal');
      expect(fake.llamadasCategorias, 1);
    });
  });

  group('traducción de errores', () {
    test('NetworkException se convierte en NetworkFailure', () async {
      fake.error = const NetworkException('sin conexión');

      await expectLater(
        repository.listarEventos(),
        throwsA(
          isA<NetworkFailure>().having(
            (fallo) => fallo.mensaje,
            'mensaje',
            'sin conexión',
          ),
        ),
      );
    });

    test('NotFoundException se convierte en NotFoundFailure', () async {
      fake.error = const NotFoundException('no encontrado');

      await expectLater(
        repository.listarEventos(),
        throwsA(
          isA<NotFoundFailure>().having(
            (fallo) => fallo.mensaje,
            'mensaje',
            'no encontrado',
          ),
        ),
      );
    });

    test('ValidationException se convierte en ValidationFailure', () async {
      fake.error = const ValidationException('datos inválidos');

      await expectLater(
        repository.listarEventos(),
        throwsA(
          isA<ValidationFailure>().having(
            (fallo) => fallo.mensaje,
            'mensaje',
            'datos inválidos',
          ),
        ),
      );
    });

    test('ServerException se convierte en ServerFailure', () async {
      fake.error = const ServerException('fallo del servidor');

      await expectLater(
        repository.listarEventos(),
        throwsA(
          isA<ServerFailure>().having(
            (fallo) => fallo.mensaje,
            'mensaje',
            'fallo del servidor',
          ),
        ),
      );
    });

    test('FormatException se convierte en ServerFailure de formato', () async {
      fake.error = const FormatException('JSON inválido');

      await expectLater(
        repository.listarEventos(),
        throwsA(
          isA<ServerFailure>().having(
            (fallo) => fallo.mensaje,
            'mensaje',
            'Error al interpretar la respuesta del servidor.',
          ),
        ),
      );
    });

    test(
      'un error inesperado se convierte en ServerFailure genérico',
      () async {
        fake.error = Exception('inesperado');

        await expectLater(
          repository.listarEventos(),
          throwsA(
            isA<ServerFailure>().having(
              (fallo) => fallo.mensaje,
              'mensaje',
              'Ocurrió un error en el servidor.',
            ),
          ),
        );
      },
    );
  });
}
