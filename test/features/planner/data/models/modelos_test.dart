import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_agenda/core/errors/exceptions.dart';
import 'package:gestor_agenda/features/planner/data/models/categoria_model.dart';
import 'package:gestor_agenda/features/planner/data/models/evento_model.dart';
import 'package:gestor_agenda/features/planner/domain/entities/estado_evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/prioridad.dart';

void main() {
  group('EventoModel.fromJson', () {
    test('lee una respuesta completa de la API con fechas en UTC (Z)', () {
      final modelo = EventoModel.fromJson(<String, dynamic>{
        'id': 8,
        'titulo': 'Reunión de equipo',
        'descripcion': 'Revisión semanal',
        'fecha_inicio': '2026-12-01T14:00:00Z',
        'fecha_fin': '2026-12-01T15:30:00Z',
        'prioridad': 'alta',
        'estado': 'completado',
        'categoria_id': 2,
      });

      expect(modelo.id, 8);
      expect(modelo.titulo, 'Reunión de equipo');
      expect(modelo.descripcion, 'Revisión semanal');
      expect(modelo.fechaInicio.isUtc, isFalse);
      expect(
        modelo.fechaInicio.toUtc(),
        DateTime.utc(2026, 12, 1, 14),
      );
      expect(modelo.fechaFin!.toUtc(), DateTime.utc(2026, 12, 1, 15, 30));
      expect(modelo.prioridad, Prioridad.alta);
      expect(modelo.estado, EstadoEvento.completado);
      expect(modelo.categoriaId, 2);
    });

    test('acepta campos opcionales nulos y usa valores por defecto', () {
      final modelo = EventoModel.fromJson(<String, dynamic>{
        'id': 1,
        'titulo': 'Recordatorio',
        'descripcion': null,
        'fecha_inicio': '2026-12-02T09:00:00Z',
        'fecha_fin': null,
        'prioridad': null,
        'estado': null,
        'categoria_id': null,
      });

      expect(modelo.descripcion, isNull);
      expect(modelo.fechaFin, isNull);
      expect(modelo.prioridad, Prioridad.media);
      expect(modelo.estado, EstadoEvento.pendiente);
      expect(modelo.categoriaId, isNull);
    });

    test('lanza ValidationException si falta el título', () {
      expect(
        () => EventoModel.fromJson(<String, dynamic>{
          'id': 1,
          'fecha_inicio': '2026-12-02T09:00:00Z',
        }),
        throwsA(isA<ValidationException>()),
      );
    });

    test('lanza ValidationException con una fecha inválida', () {
      expect(
        () => EventoModel.fromJson(<String, dynamic>{
          'titulo': 'Evento',
          'fecha_inicio': 'no-es-fecha',
        }),
        throwsA(isA<ValidationException>()),
      );
    });

    test('lanza ValidationException con una prioridad desconocida', () {
      expect(
        () => EventoModel.fromJson(<String, dynamic>{
          'titulo': 'Evento',
          'fecha_inicio': '2026-12-02T09:00:00Z',
          'prioridad': 'urgente',
        }),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('EventoModel.toPayloadJson', () {
    test('envía las fechas en UTC y no incluye el id', () {
      final local = DateTime(2026, 12, 3, 9);
      final modelo = EventoModel(
        id: 5,
        titulo: 'Nuevo evento',
        descripcion: 'Descripción',
        fechaInicio: local,
        fechaFin: local.add(const Duration(hours: 1)),
        prioridad: Prioridad.baja,
        estado: EstadoEvento.pendiente,
        categoriaId: 3,
      );

      final json = modelo.toPayloadJson();

      expect(json.containsKey('id'), isFalse);
      expect(json['titulo'], 'Nuevo evento');
      expect(json['descripcion'], 'Descripción');
      expect(json['fecha_inicio'], local.toUtc().toIso8601String());
      expect(json['fecha_inicio'] as String, endsWith('Z'));
      expect(
        json['fecha_fin'],
        local.add(const Duration(hours: 1)).toUtc().toIso8601String(),
      );
      expect(json['prioridad'], 'baja');
      expect(json['estado'], 'pendiente');
      expect(json['categoria_id'], 3);
    });

    test('envía fecha_fin y categoria_id nulos cuando no existen', () {
      final modelo = EventoModel(
        titulo: 'Sin fin',
        fechaInicio: DateTime(2026, 12, 4, 9),
      );

      final json = modelo.toPayloadJson();

      expect(json['fecha_fin'], isNull);
      expect(json['categoria_id'], isNull);
    });

    test('ida y vuelta: toJson y fromJson conservan el instante', () {
      final original = EventoModel(
        id: 9,
        titulo: 'Ida y vuelta',
        fechaInicio: DateTime(2026, 12, 5, 18, 45),
        prioridad: Prioridad.alta,
        estado: EstadoEvento.completado,
      );

      final copia = EventoModel.fromJson(original.toJson());

      expect(copia.id, 9);
      expect(copia.fechaInicio, original.fechaInicio);
      expect(copia.prioridad, Prioridad.alta);
      expect(copia.estado, EstadoEvento.completado);
    });
  });

  group('CategoriaModel.fromJson', () {
    test('acepta la clave color de la API', () {
      final modelo = CategoriaModel.fromJson(<String, dynamic>{
        'id': 1,
        'nombre': 'Trabajo',
        'color': '#1E88E5',
      });

      expect(modelo.id, 1);
      expect(modelo.nombre, 'Trabajo');
      expect(modelo.colorHex, '#1E88E5');
    });

    test('acepta la clave color_hex', () {
      final modelo = CategoriaModel.fromJson(<String, dynamic>{
        'id': '2',
        'nombre': 'Personal',
        'color_hex': '#43A047',
      });

      expect(modelo.id, 2);
      expect(modelo.colorHex, '#43A047');
    });

    test('lanza ValidationException si falta el nombre', () {
      expect(
        () => CategoriaModel.fromJson(<String, dynamic>{
          'id': 1,
          'color': '#1E88E5',
        }),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}
