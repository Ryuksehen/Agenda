import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_agenda/core/utils/formatters.dart';

void main() {
  group('formatearFecha', () {
    test('formatea fecha con ceros a la izquierda en dd/MM/yyyy', () {
      expect(formatearFecha(DateTime(2026, 1, 5, 9, 30)), '05/01/2026');
      expect(formatearFecha(DateTime(2026, 12, 1, 14)), '01/12/2026');
    });
  });

  group('formatearHora', () {
    test('formatea hora en formato de 24 horas HH:mm', () {
      expect(formatearHora(DateTime(2026, 12, 1)), '00:00');
      expect(formatearHora(DateTime(2026, 12, 1, 9, 5)), '09:05');
      expect(formatearHora(DateTime(2026, 12, 1, 18, 45)), '18:45');
    });
  });

  group('formatearFechaHora', () {
    test('combina fecha y hora en formato legible', () {
      expect(
        formatearFechaHora(DateTime(2026, 12, 1, 14)),
        '01/12/2026 · 14:00',
      );
    });
  });

  group('formatearRangoFechas', () {
    test('muestra solo el inicio cuando fechaFin es nula', () {
      final inicio = DateTime(2026, 12, 10, 12);

      expect(formatearRangoFechas(inicio, null), '10/12/2026 · 12:00');
    });

    test('muestra rango horario compacto cuando ocurre el mismo día', () {
      final inicio = DateTime(2026, 12, 1, 14);
      final fin = DateTime(2026, 12, 1, 15, 30);

      expect(formatearRangoFechas(inicio, fin), '01/12/2026 · 14:00 - 15:30');
    });

    test('no repite la hora cuando inicio y fin coinciden en día y hora', () {
      final inicio = DateTime(2026, 12, 1, 14);
      final fin = DateTime(2026, 12, 1, 14);

      expect(formatearRangoFechas(inicio, fin), '01/12/2026 · 14:00');
    });

    test('muestra ambas fechas y horas cuando abarca distintos días', () {
      final inicio = DateTime(2026, 12, 1, 18);
      final fin = DateTime(2026, 12, 2, 9);

      expect(
        formatearRangoFechas(inicio, fin),
        '01/12/2026 · 18:00 - 02/12/2026 · 09:00',
      );
    });
  });
}
