import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_agenda/core/errors/failures.dart';
import 'package:gestor_agenda/features/planner/domain/entities/categoria.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/obtener_categorias.dart';

import '../../../../helpers/fake_agenda_repository.dart';

void main() {
  late FakeAgendaRepository repository;
  late ObtenerCategorias obtenerCategorias;

  const categorias = [
    Categoria(id: 1, nombre: 'Trabajo', colorHex: '#1E88E5'),
    Categoria(id: 2, nombre: 'Personal', colorHex: '#43A047'),
  ];

  setUp(() {
    repository = FakeAgendaRepository(categorias: categorias);
    obtenerCategorias = ObtenerCategorias(repository);
  });

  group('ObtenerCategorias', () {
    test('devuelve las categorías del repositorio', () async {
      final resultado = await obtenerCategorias();

      expect(resultado, hasLength(2));
      expect(
        resultado.map((categoria) => categoria.nombre),
        ['Trabajo', 'Personal'],
      );
    });

    test('devuelve una lista vacía cuando no hay categorías', () async {
      final sinCategorias = ObtenerCategorias(FakeAgendaRepository());

      final resultado = await sinCategorias();

      expect(resultado, isEmpty);
    });

    test('propaga un fallo del repositorio', () async {
      repository.fallo = const ServerFailure();

      await expectLater(
        obtenerCategorias(),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
