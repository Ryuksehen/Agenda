import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_agenda/features/planner/domain/entities/categoria.dart';
import 'package:gestor_agenda/features/planner/domain/entities/estado_evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/prioridad.dart';

void main() {
  final inicio = DateTime(2026, 12, 1, 9);
  final fin = DateTime(2026, 12, 1, 10);

  group('Evento', () {
    test('es nuevo cuando no tiene id', () {
      final evento = Evento(
        titulo: 'Reunión de equipo',
        fechaInicio: inicio,
        fechaFin: fin,
      );

      expect(evento.esNuevo, isTrue);
    });

    test('no es nuevo cuando tiene id', () {
      final evento = Evento(
        id: 1,
        titulo: 'Reunión de equipo',
        fechaInicio: inicio,
        fechaFin: fin,
      );

      expect(evento.esNuevo, isFalse);
    });

    test('usa prioridad media por defecto', () {
      final evento = Evento(
        titulo: 'Reunión de equipo',
        fechaInicio: inicio,
        fechaFin: fin,
      );

      expect(evento.prioridad, Prioridad.media);
    });

    test('usa estado pendiente por defecto', () {
      final evento = Evento(
        titulo: 'Reunión de equipo',
        fechaInicio: inicio,
        fechaFin: fin,
      );

      expect(evento.estado, EstadoEvento.pendiente);
    });

    test('permite fecha de fin nula', () {
      final evento = Evento(
        titulo: 'Recordatorio',
        fechaInicio: inicio,
      );

      expect(evento.fechaFin, isNull);
    });

    test('dos eventos con estado distinto no son iguales', () {
      final pendiente = Evento(
        titulo: 'Reunión de equipo',
        fechaInicio: inicio,
        fechaFin: fin,
      );
      final completado = Evento(
        titulo: 'Reunión de equipo',
        fechaInicio: inicio,
        fechaFin: fin,
        estado: EstadoEvento.completado,
      );

      expect(pendiente, isNot(equals(completado)));
    });

    test('dos eventos con los mismos datos son iguales', () {
      final primero = Evento(
        id: 1,
        titulo: 'Reunión de equipo',
        descripcion: 'Revisión semanal',
        fechaInicio: inicio,
        fechaFin: fin,
        prioridad: Prioridad.alta,
        categoriaId: 2,
      );
      final segundo = Evento(
        id: 1,
        titulo: 'Reunión de equipo',
        descripcion: 'Revisión semanal',
        fechaInicio: inicio,
        fechaFin: fin,
        prioridad: Prioridad.alta,
        categoriaId: 2,
      );

      expect(primero, equals(segundo));
      expect(primero.hashCode, equals(segundo.hashCode));
    });

    test('dos eventos con títulos distintos no son iguales', () {
      final primero = Evento(
        titulo: 'Reunión de equipo',
        fechaInicio: inicio,
        fechaFin: fin,
      );
      final segundo = Evento(
        titulo: 'Control médico',
        fechaInicio: inicio,
        fechaFin: fin,
      );

      expect(primero, isNot(equals(segundo)));
    });

    test('copyWith cambia solo los campos indicados', () {
      final original = Evento(
        id: 1,
        titulo: 'Reunión de equipo',
        descripcion: 'Revisión semanal',
        fechaInicio: inicio,
        fechaFin: fin,
        prioridad: Prioridad.alta,
        estado: EstadoEvento.pendiente,
        categoriaId: 2,
      );

      final copia = original.copyWith(
        titulo: 'Reunión actualizada',
        fechaFin: DateTime(2026, 12, 1, 11),
        prioridad: Prioridad.media,
        estado: EstadoEvento.completado,
      );

      expect(copia.id, 1);
      expect(copia.titulo, 'Reunión actualizada');
      expect(copia.descripcion, 'Revisión semanal');
      expect(copia.fechaInicio, inicio);
      expect(copia.fechaFin, DateTime(2026, 12, 1, 11));
      expect(copia.prioridad, Prioridad.media);
      expect(copia.estado, EstadoEvento.completado);
      expect(copia.categoriaId, 2);
    });

    test('copyWith permite marcar un evento como completado', () {
      final original = Evento(
        id: 1,
        titulo: 'Reunión de equipo',
        fechaInicio: inicio,
        fechaFin: fin,
      );

      final completado = original.copyWith(estado: EstadoEvento.completado);

      expect(completado.estado, EstadoEvento.completado);
      expect(completado.titulo, original.titulo);
      expect(completado.fechaInicio, original.fechaInicio);
      expect(completado.fechaFin, original.fechaFin);
    });
  });

  group('Categoria', () {
    test('dos categorías con los mismos datos son iguales', () {
      const primera = Categoria(id: 1, nombre: 'Trabajo', colorHex: '#1E88E5');
      const segunda = Categoria(id: 1, nombre: 'Trabajo', colorHex: '#1E88E5');

      expect(primera, equals(segunda));
      expect(primera.hashCode, equals(segunda.hashCode));
    });

    test('dos categorías con color distinto no son iguales', () {
      const primera = Categoria(id: 1, nombre: 'Trabajo', colorHex: '#1E88E5');
      const segunda = Categoria(id: 1, nombre: 'Trabajo', colorHex: '#43A047');

      expect(primera, isNot(equals(segunda)));
    });
  });
}
