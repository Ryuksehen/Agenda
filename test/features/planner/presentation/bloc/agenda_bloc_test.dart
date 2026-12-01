import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_agenda/core/errors/failures.dart';
import 'package:gestor_agenda/features/planner/domain/entities/categoria.dart';
import 'package:gestor_agenda/features/planner/domain/entities/estado_evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/prioridad.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/actualizar_evento.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/crear_evento.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/eliminar_evento.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/listar_eventos.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/obtener_categorias.dart';
import 'package:gestor_agenda/features/planner/presentation/bloc/agenda_bloc.dart';

import '../../../../helpers/fake_agenda_repository.dart';

void main() {
  late FakeAgendaRepository repository;
  late AgendaBloc bloc;

  setUp(() {
    repository = FakeAgendaRepository();
    bloc = crearBloc(repository);
  });

  tearDown(() async {
    await bloc.close();
  });

  group('carga', () {
    test('inicia en estado inicial y con listas vacías', () {
      expect(bloc.state.status, AgendaStatus.inicial);
      expect(bloc.state.eventos, isEmpty);
      expect(bloc.state.categorias, isEmpty);
      expect(bloc.state.procesando, isFalse);
    });

    test(
      'emite cargando y cargado, ordena eventos y carga categorías',
      () async {
        final tarde = crearEvento(
          id: 1,
          titulo: 'Tarde',
          inicio: DateTime(2026, 12, 2, 15),
        );
        final manana = crearEvento(
          id: 2,
          titulo: 'Mañana',
          inicio: DateTime(2026, 12, 1, 9),
        );
        const categoria = Categoria(
          id: 1,
          nombre: 'Trabajo',
          colorHex: '#1E88E5',
        );

        repository = FakeAgendaRepository(
          eventos: <Evento>[tarde, manana],
          categorias: <Categoria>[categoria],
        );
        bloc = crearBloc(repository);

        final espera = expectLater(
          bloc.stream,
          emitsInOrder(<Matcher>[
            isA<AgendaState>().having(
              (estado) => estado.status,
              'status',
              AgendaStatus.cargando,
            ),
            isA<AgendaState>()
                .having(
                  (estado) => estado.status,
                  'status',
                  AgendaStatus.cargado,
                )
                .having(
                  (estado) => estado.eventos.first.titulo,
                  'primer evento',
                  'Mañana',
                )
                .having(
                  (estado) => estado.eventos.last.titulo,
                  'último evento',
                  'Tarde',
                )
                .having(
                  (estado) => estado.categorias,
                  'categorías',
                  <Categoria>[categoria],
                ),
          ]),
        );

        bloc.add(const AgendaCargaSolicitada());
        await espera;
      },
    );

    test('carga listas vacías y queda en cargado', () async {
      final espera = expectLater(
        bloc.stream,
        emitsInOrder(<Matcher>[
          isA<AgendaState>().having(
            (estado) => estado.status,
            'status',
            AgendaStatus.cargando,
          ),
          isA<AgendaState>()
              .having((estado) => estado.status, 'status', AgendaStatus.cargado)
              .having((estado) => estado.eventos, 'eventos', isEmpty)
              .having((estado) => estado.categorias, 'categorías', isEmpty),
        ]),
      );

      bloc.add(const AgendaCargaSolicitada());
      await espera;
    });

    test('emite fallo con el mensaje del dominio', () async {
      repository.fallo = const NetworkFailure('sin red');

      final espera = expectLater(
        bloc.stream,
        emitsInOrder(<Matcher>[
          isA<AgendaState>().having(
            (estado) => estado.status,
            'status',
            AgendaStatus.cargando,
          ),
          isA<AgendaState>()
              .having((estado) => estado.status, 'status', AgendaStatus.fallo)
              .having((estado) => estado.mensaje, 'mensaje', 'sin red')
              .having(
                (estado) => estado.tipoMensaje,
                'tipo',
                TipoMensaje.error,
              ),
        ]),
      );

      bloc.add(const AgendaCargaSolicitada());
      await espera;
    });
  });

  group('crear', () {
    test('agrega el evento y emite mensaje de éxito', () async {
      final nuevo = crearEvento(titulo: 'Nuevo evento');

      final espera = expectLater(
        bloc.stream,
        emitsInOrder(<Matcher>[
          isA<AgendaState>().having(
            (estado) => estado.procesando,
            'procesando',
            isTrue,
          ),
          isA<AgendaState>()
              .having((estado) => estado.procesando, 'procesando', isFalse)
              .having((estado) => estado.eventos, 'eventos', hasLength(1))
              .having((estado) => estado.mensaje, 'mensaje', 'Evento creado.')
              .having(
                (estado) => estado.tipoMensaje,
                'tipo',
                TipoMensaje.exito,
              ),
        ]),
      );

      bloc.add(EventoCreacionSolicitada(nuevo));
      await espera;

      expect(bloc.state.eventos.single.id, 1);
      expect(bloc.state.eventos.single.titulo, 'Nuevo evento');
    });

    test('si falla, conserva la lista y emite el error', () async {
      repository.fallo = const ServerFailure('no se pudo crear');

      final espera = expectLater(
        bloc.stream,
        emitsInOrder(<Matcher>[
          isA<AgendaState>().having(
            (estado) => estado.procesando,
            'procesando',
            isTrue,
          ),
          isA<AgendaState>()
              .having((estado) => estado.procesando, 'procesando', isFalse)
              .having((estado) => estado.eventos, 'eventos', isEmpty)
              .having((estado) => estado.mensaje, 'mensaje', 'no se pudo crear')
              .having(
                (estado) => estado.tipoMensaje,
                'tipo',
                TipoMensaje.error,
              ),
        ]),
      );

      bloc.add(EventoCreacionSolicitada(crearEvento(titulo: 'Fallido')));
      await espera;
    });

    test('un error inesperado se convierte en mensaje genérico', () async {
      repository.fallo = Exception('boom');

      final espera = expectLater(
        bloc.stream,
        emitsInOrder(<Matcher>[
          isA<AgendaState>().having(
            (estado) => estado.procesando,
            'procesando',
            isTrue,
          ),
          isA<AgendaState>()
              .having((estado) => estado.procesando, 'procesando', isFalse)
              .having(
                (estado) => estado.mensaje,
                'mensaje',
                'Ocurrió un error inesperado.',
              )
              .having(
                (estado) => estado.tipoMensaje,
                'tipo',
                TipoMensaje.error,
              ),
        ]),
      );

      bloc.add(EventoCreacionSolicitada(crearEvento(titulo: 'Genérico')));
      await espera;
    });
  });

  group('actualizar', () {
    test('reemplaza el evento por id', () async {
      final original = crearEvento(id: 1, titulo: 'Original');
      repository = FakeAgendaRepository(eventos: <Evento>[original]);
      bloc = crearBloc(repository);
      await cargarAgenda(bloc);

      final actualizado = original.copyWith(
        titulo: 'Actualizado',
        estado: EstadoEvento.completado,
      );

      final espera = expectLater(
        bloc.stream,
        emitsInOrder(<Matcher>[
          isA<AgendaState>().having(
            (estado) => estado.procesando,
            'procesando',
            isTrue,
          ),
          isA<AgendaState>()
              .having((estado) => estado.procesando, 'procesando', isFalse)
              .having(
                (estado) => estado.eventos.single.titulo,
                'titulo',
                'Actualizado',
              )
              .having(
                (estado) => estado.mensaje,
                'mensaje',
                'Evento actualizado.',
              ),
        ]),
      );

      bloc.add(EventoActualizacionSolicitada(actualizado));
      await espera;

      expect(bloc.state.eventos.single.estado, EstadoEvento.completado);
    });

    test('si falla, conserva el evento original', () async {
      final original = crearEvento(id: 1, titulo: 'Original');
      repository = FakeAgendaRepository(eventos: <Evento>[original]);
      bloc = crearBloc(repository);
      await cargarAgenda(bloc);
      repository.fallo = const NetworkFailure('sin actualizar');

      final espera = expectLater(
        bloc.stream,
        emitsInOrder(<Matcher>[
          isA<AgendaState>().having(
            (estado) => estado.procesando,
            'procesando',
            isTrue,
          ),
          isA<AgendaState>()
              .having((estado) => estado.procesando, 'procesando', isFalse)
              .having(
                (estado) => estado.eventos.single.titulo,
                'titulo',
                'Original',
              )
              .having((estado) => estado.mensaje, 'mensaje', 'sin actualizar')
              .having(
                (estado) => estado.tipoMensaje,
                'tipo',
                TipoMensaje.error,
              ),
        ]),
      );

      bloc.add(
        EventoActualizacionSolicitada(
          original.copyWith(titulo: 'No se debe guardar'),
        ),
      );
      await espera;
    });
  });

  group('eliminar', () {
    test('quita el evento de la lista', () async {
      final original = crearEvento(id: 1, titulo: 'Eliminar');
      repository = FakeAgendaRepository(eventos: <Evento>[original]);
      bloc = crearBloc(repository);
      await cargarAgenda(bloc);

      final espera = expectLater(
        bloc.stream,
        emitsInOrder(<Matcher>[
          isA<AgendaState>().having(
            (estado) => estado.procesando,
            'procesando',
            isTrue,
          ),
          isA<AgendaState>()
              .having((estado) => estado.procesando, 'procesando', isFalse)
              .having((estado) => estado.eventos, 'eventos', isEmpty)
              .having(
                (estado) => estado.mensaje,
                'mensaje',
                'Evento eliminado.',
              ),
        ]),
      );

      bloc.add(const EventoEliminacionSolicitada(1));
      await espera;
    });

    test('si falla, conserva el evento', () async {
      final original = crearEvento(id: 1, titulo: 'No eliminar');
      repository = FakeAgendaRepository(eventos: <Evento>[original]);
      bloc = crearBloc(repository);
      await cargarAgenda(bloc);
      repository.fallo = const NetworkFailure('sin eliminar');

      final espera = expectLater(
        bloc.stream,
        emitsInOrder(<Matcher>[
          isA<AgendaState>().having(
            (estado) => estado.procesando,
            'procesando',
            isTrue,
          ),
          isA<AgendaState>()
              .having((estado) => estado.procesando, 'procesando', isFalse)
              .having((estado) => estado.eventos, 'eventos', hasLength(1))
              .having((estado) => estado.mensaje, 'mensaje', 'sin eliminar')
              .having(
                (estado) => estado.tipoMensaje,
                'tipo',
                TipoMensaje.error,
              ),
        ]),
      );

      bloc.add(const EventoEliminacionSolicitada(1));
      await espera;
    });
  });

  group('completar', () {
    test('alterna pendiente a completado', () async {
      final original = crearEvento(id: 1, titulo: 'Completar');
      repository = FakeAgendaRepository(eventos: <Evento>[original]);
      bloc = crearBloc(repository);
      await cargarAgenda(bloc);

      final espera = expectLater(
        bloc.stream,
        emitsInOrder(<Matcher>[
          isA<AgendaState>().having(
            (estado) => estado.procesando,
            'procesando',
            isTrue,
          ),
          isA<AgendaState>()
              .having((estado) => estado.procesando, 'procesando', isFalse)
              .having(
                (estado) => estado.eventos.single.estado,
                'estado',
                EstadoEvento.completado,
              )
              .having(
                (estado) => estado.mensaje,
                'mensaje',
                'Evento completado.',
              ),
        ]),
      );

      bloc.add(EventoCompletadoAlternado(original));
      await espera;
    });

    test('alterna completado a pendiente', () async {
      final original = crearEvento(
        id: 1,
        titulo: 'Completado',
        estado: EstadoEvento.completado,
      );
      repository = FakeAgendaRepository(eventos: <Evento>[original]);
      bloc = crearBloc(repository);
      await cargarAgenda(bloc);

      final espera = expectLater(
        bloc.stream,
        emitsInOrder(<Matcher>[
          isA<AgendaState>().having(
            (estado) => estado.procesando,
            'procesando',
            isTrue,
          ),
          isA<AgendaState>()
              .having((estado) => estado.procesando, 'procesando', isFalse)
              .having(
                (estado) => estado.eventos.single.estado,
                'estado',
                EstadoEvento.pendiente,
              )
              .having(
                (estado) => estado.mensaje,
                'mensaje',
                'Evento marcado como pendiente.',
              ),
        ]),
      );

      bloc.add(EventoCompletadoAlternado(original));
      await espera;
    });

    test('si falla, conserva el estado pendiente', () async {
      final original = crearEvento(id: 1, titulo: 'No completar');
      repository = FakeAgendaRepository(eventos: <Evento>[original]);
      bloc = crearBloc(repository);
      await cargarAgenda(bloc);
      repository.fallo = const NetworkFailure('sin completar');

      final espera = expectLater(
        bloc.stream,
        emitsInOrder(<Matcher>[
          isA<AgendaState>().having(
            (estado) => estado.procesando,
            'procesando',
            isTrue,
          ),
          isA<AgendaState>()
              .having((estado) => estado.procesando, 'procesando', isFalse)
              .having(
                (estado) => estado.eventos.single.estado,
                'estado',
                EstadoEvento.pendiente,
              )
              .having((estado) => estado.mensaje, 'mensaje', 'sin completar'),
        ]),
      );

      bloc.add(EventoCompletadoAlternado(original));
      await espera;
    });
  });

  group('día seleccionado', () {
    test('filtra eventos del día, incluido uno de varios días', () async {
      final eventoA = crearEvento(
        id: 1,
        titulo: 'Solo día 1',
        inicio: DateTime(2026, 12, 1, 9),
        fin: DateTime(2026, 12, 1, 10),
      );
      final eventoMultidia = crearEvento(
        id: 2,
        titulo: 'Multidia',
        inicio: DateTime(2026, 12, 1, 20),
        fin: DateTime(2026, 12, 3, 10),
      );
      final eventoC = crearEvento(
        id: 3,
        titulo: 'Solo día 2',
        inicio: DateTime(2026, 12, 2, 9),
        fin: DateTime(2026, 12, 2, 10),
      );

      repository = FakeAgendaRepository(
        eventos: <Evento>[eventoA, eventoMultidia, eventoC],
      );
      bloc = crearBloc(repository);
      await cargarAgenda(bloc);

      final espera = bloc.stream.firstWhere(
        (estado) => estado.diaSeleccionado != null,
      );
      bloc.add(DiaSeleccionado(DateTime(2026, 12, 2)));
      final estado = await espera;

      expect(estado.diaSeleccionado, DateTime(2026, 12, 2));
      expect(
        estado.eventosDelDia.map((evento) => evento.titulo),
        containsAll(<String>['Multidia', 'Solo día 2']),
      );
      expect(estado.eventosDelDia, hasLength(2));
    });

    test('limpiar el día vuelve a mostrar todos los eventos', () async {
      final eventoA = crearEvento(id: 1, titulo: 'Uno');
      final eventoB = crearEvento(id: 2, titulo: 'Dos');
      repository = FakeAgendaRepository(eventos: <Evento>[eventoA, eventoB]);
      bloc = crearBloc(repository);
      await cargarAgenda(bloc);

      final espera = bloc.stream.firstWhere(
        (estado) => estado.diaSeleccionado == null && estado.eventos.isNotEmpty,
      );
      bloc.add(const DiaSeleccionado(null));
      final estado = await espera;

      expect(estado.eventosDelDia, hasLength(2));
      expect(estado.hayFiltros, isFalse);
    });
  });

  group('filtros', () {
    test('filtra por prioridad, estado y categoría', () async {
      final eventoA = crearEvento(
        id: 1,
        titulo: 'Alta pendiente',
        prioridad: Prioridad.alta,
        categoriaId: 1,
      );
      final eventoB = crearEvento(
        id: 2,
        titulo: 'Media completada',
        prioridad: Prioridad.media,
        estado: EstadoEvento.completado,
        categoriaId: 2,
      );
      final eventoC = crearEvento(
        id: 3,
        titulo: 'Baja pendiente',
        prioridad: Prioridad.baja,
        categoriaId: 1,
      );

      repository = FakeAgendaRepository(
        eventos: <Evento>[eventoA, eventoB, eventoC],
        categorias: const <Categoria>[
          Categoria(id: 1, nombre: 'Trabajo', colorHex: '#1E88E5'),
          Categoria(id: 2, nombre: 'Personal', colorHex: '#43A047'),
        ],
      );
      bloc = crearBloc(repository);
      await cargarAgenda(bloc);

      final prioridadEsperada = bloc.stream.firstWhere(
        (estado) => estado.filtroPrioridad == Prioridad.alta,
      );
      bloc.add(const FiltroPrioridadCambiado(Prioridad.alta));
      final porPrioridad = await prioridadEsperada;

      expect(porPrioridad.hayFiltros, isTrue);
      expect(porPrioridad.eventosFiltrados, hasLength(1));
      expect(porPrioridad.eventosFiltrados.single.titulo, 'Alta pendiente');

      final limpiarPrioridad = bloc.stream.firstWhere(
        (estado) => !estado.hayFiltros,
      );
      bloc.add(const FiltrosLimpiados());
      await limpiarPrioridad;

      final estadoEsperado = bloc.stream.firstWhere(
        (estado) => estado.filtroEstado == EstadoEvento.completado,
      );
      bloc.add(const FiltroEstadoCambiado(EstadoEvento.completado));
      final porEstado = await estadoEsperado;

      expect(porEstado.eventosFiltrados, hasLength(1));
      expect(porEstado.eventosFiltrados.single.titulo, 'Media completada');

      final limpiarEstado = bloc.stream.firstWhere(
        (estado) => !estado.hayFiltros,
      );
      bloc.add(const FiltrosLimpiados());
      await limpiarEstado;

      final categoriaEsperada = bloc.stream.firstWhere(
        (estado) => estado.filtroCategoriaId == 1,
      );
      bloc.add(const FiltroCategoriaCambiado(1));
      final porCategoria = await categoriaEsperada;

      expect(porCategoria.eventosFiltrados, hasLength(2));
      expect(
        porCategoria.eventosFiltrados.map((evento) => evento.titulo),
        containsAll(<String>['Alta pendiente', 'Baja pendiente']),
      );
    });

    test('categoriaDe encuentra la categoría o devuelve null', () async {
      const trabajo = Categoria(id: 1, nombre: 'Trabajo', colorHex: '#1E88E5');
      final conCategoria = crearEvento(id: 1, categoriaId: 1);
      final sinCategoria = crearEvento(id: 2);

      repository = FakeAgendaRepository(
        eventos: <Evento>[conCategoria, sinCategoria],
        categorias: const <Categoria>[trabajo],
      );
      bloc = crearBloc(repository);
      await cargarAgenda(bloc);

      expect(bloc.state.categoriaDe(conCategoria), trabajo);
      expect(bloc.state.categoriaDe(sinCategoria), isNull);
    });
  });

  group('mensaje', () {
    test('MensajeMostrado limpia el mensaje y el tipo', () async {
      final esperaCreacion = expectLater(
        bloc.stream,
        emitsInOrder(<Matcher>[
          isA<AgendaState>().having(
            (estado) => estado.procesando,
            'procesando',
            isTrue,
          ),
          isA<AgendaState>().having(
            (estado) => estado.mensaje,
            'mensaje',
            'Evento creado.',
          ),
        ]),
      );
      bloc.add(EventoCreacionSolicitada(crearEvento(titulo: 'Mensaje')));
      await esperaCreacion;

      final esperaLimpieza = bloc.stream.firstWhere(
        (estado) => estado.mensaje == null && estado.tipoMensaje == null,
      );
      bloc.add(const MensajeMostrado());
      final estado = await esperaLimpieza;

      expect(estado.mensaje, isNull);
      expect(estado.tipoMensaje, isNull);
    });
  });
}

AgendaBloc crearBloc(FakeAgendaRepository repository) {
  return AgendaBloc(
    listarEventos: ListarEventos(repository),
    obtenerCategorias: ObtenerCategorias(repository),
    crearEvento: CrearEvento(repository),
    actualizarEvento: ActualizarEvento(repository),
    eliminarEvento: EliminarEvento(repository),
  );
}

Future<void> cargarAgenda(AgendaBloc bloc) async {
  final cargado = bloc.stream.firstWhere(
    (estado) => estado.status == AgendaStatus.cargado,
  );
  bloc.add(const AgendaCargaSolicitada());
  await cargado;
}

Evento crearEvento({
  int? id,
  String titulo = 'Evento',
  DateTime? inicio,
  DateTime? fin,
  Prioridad prioridad = Prioridad.media,
  EstadoEvento estado = EstadoEvento.pendiente,
  int? categoriaId,
}) {
  return Evento(
    id: id,
    titulo: titulo,
    fechaInicio: inicio ?? DateTime(2026, 12, 1, 9),
    fechaFin: fin ?? DateTime(2026, 12, 1, 10),
    prioridad: prioridad,
    estado: estado,
    categoriaId: categoriaId,
  );
}
