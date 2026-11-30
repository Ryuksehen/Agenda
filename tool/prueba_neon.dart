import 'dart:io';

import 'package:gestor_agenda/core/constants/api_constants.dart';
import 'package:gestor_agenda/core/errors/failures.dart';
import 'package:gestor_agenda/core/network/dio_client.dart';
import 'package:gestor_agenda/features/planner/data/datasources/agenda_remote_datasource.dart';
import 'package:gestor_agenda/features/planner/data/repositories/agenda_repository_impl.dart';
import 'package:gestor_agenda/features/planner/domain/entities/estado_evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/prioridad.dart';

/// Script de verificación real de lectura y escritura contra la API y Neon.
///
/// Uso:
///   dart run tool/prueba_neon.dart
///   dart run tool/prueba_neon.dart --limpiar
///   dart run --define=API_URL=https://tu-api.onrender.com tool/prueba_neon.dart
Future<void> main(List<String> args) async {
  final limpiar = args.contains('--limpiar');
  stdout.writeln(
    '=== Prueba de integración contra API: ${ApiConstants.baseUrl} ===',
  );

  final client = DioClient();
  final dataSource = AgendaRemoteDataSourceImpl(client: client);
  final repository = AgendaRepositoryImpl(remoteDataSource: dataSource);

  try {
    final categorias = await repository.obtenerCategorias();
    stdout.writeln('1. Categorías obtenidas: ${categorias.length}');
    for (final c in categorias) {
      stdout.writeln('   - [${c.id}] ${c.nombre} (${c.colorHex})');
    }

    final inicio = DateTime.now().toUtc().add(const Duration(days: 1));
    final nuevo = Evento(
      titulo: 'Prueba Neon desde tool/prueba_neon.dart',
      descripcion: 'Verificación real de lectura y escritura',
      fechaInicio: inicio,
      fechaFin: inicio.add(const Duration(hours: 1)),
      prioridad: Prioridad.alta,
      estado: EstadoEvento.pendiente,
      categoriaId: categorias.isNotEmpty ? categorias.first.id : null,
    );

    final creado = await repository.crearEvento(nuevo);
    stdout.writeln('2. Evento creado con id=${creado.id}');

    final listado = await repository.listarEventos();
    stdout.writeln('3. Total eventos listados: ${listado.length}');

    final actualizado = await repository.actualizarEvento(
      creado.copyWith(
        titulo: 'Prueba Neon actualizada',
        estado: EstadoEvento.completado,
      ),
    );
    stdout.writeln(
      '4. Evento actualizado: id=${actualizado.id}, estado=${actualizado.estado.name}',
    );

    final idCreado = creado.id;
    if (limpiar && idCreado != null) {
      await repository.eliminarEvento(idCreado);
      stdout.writeln('5. Evento eliminado id=$idCreado (--limpiar)');
    } else {
      stdout.writeln(
        '5. Evento conservado en Neon con id=$idCreado '
        '(usa --limpiar para eliminarlo al finalizar)',
      );
    }

    stdout.writeln('=== Prueba completada correctamente ===');
  } on Failure catch (failure) {
    stderr.writeln('Fallo controlado (${failure.runtimeType}): ${failure.mensaje}');
    exitCode = 1;
  } catch (error) {
    stderr.writeln('Error inesperado: $error');
    exitCode = 1;
  }
}
