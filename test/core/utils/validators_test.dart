import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_agenda/core/utils/validators.dart';

void main() {
  group('validarRequerido', () {
    test('rechaza nulo, vacío y solo espacios', () {
      expect(validarRequerido(null), isNotNull);
      expect(validarRequerido(''), isNotNull);
      expect(validarRequerido('   '), isNotNull);
    });

    test('permite personalizar campo y mensaje', () {
      expect(
        validarRequerido('', campo: 'descripción'),
        'El campo descripción es obligatorio.',
      );
      expect(
        validarRequerido('', mensaje: 'Escribe una nota.'),
        'Escribe una nota.',
      );
    });

    test('acepta texto no vacío y es compatible con FormFieldValidator', () {
      const String? Function(String?) validator = validarRequerido;

      expect(validator('Reunión de equipo'), isNull);
    });
  });

  group('validarTitulo', () {
    test('rechaza título nulo, vacío o con solo espacios', () {
      expect(validarTitulo(null), isNotNull);
      expect(validarTitulo(''), isNotNull);
      expect(validarTitulo('   '), isNotNull);
    });

    test('acepta un título de exactamente 150 caracteres', () {
      expect(validarTitulo('a' * 150), isNull);
    });

    test('rechaza un título de 151 caracteres', () {
      expect(validarTitulo('a' * 151), isNotNull);
    });

    test('valida la longitud de 150 sobre el texto crudo sin trim', () {
      final tituloConEspacios = '${'a' * 149}     ';

      expect(validarTitulo(tituloConEspacios), isNotNull);
    });
  });

  group('validarFechaRequerida', () {
    test('rechaza fecha nula y acepta fecha válida', () {
      expect(validarFechaRequerida(null), isNotNull);
      expect(
        validarFechaRequerida(null, campo: 'la fecha de inicio'),
        'Selecciona la fecha de inicio.',
      );
      expect(validarFechaRequerida(DateTime(2026, 12, 1, 9)), isNull);
    });
  });

  group('validarRangoFechas', () {
    final inicio = DateTime(2026, 12, 1, 10);

    test('rechaza fecha de inicio nula', () {
      expect(validarRangoFechas(null, null), isNotNull);
      expect(validarRangoFechas(null, inicio), isNotNull);
    });

    test('acepta fecha de fin nula cuando inicio es válido', () {
      expect(validarRangoFechas(inicio, null), isNull);
    });

    test('acepta fecha de fin igual o posterior al inicio', () {
      expect(validarRangoFechas(inicio, inicio), isNull);
      expect(
        validarRangoFechas(inicio, DateTime(2026, 12, 1, 11)),
        isNull,
      );
    });

    test('rechaza fecha de fin anterior al inicio', () {
      expect(
        validarRangoFechas(inicio, DateTime(2026, 12, 1, 9)),
        isNotNull,
      );
    });
  });
}
