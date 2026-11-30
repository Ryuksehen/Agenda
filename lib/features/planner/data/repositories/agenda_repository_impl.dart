import 'package:gestor_agenda/core/errors/exceptions.dart';
import 'package:gestor_agenda/core/errors/failures.dart';
import 'package:gestor_agenda/features/planner/data/datasources/agenda_remote_datasource.dart';
import 'package:gestor_agenda/features/planner/data/models/evento_model.dart';
import 'package:gestor_agenda/features/planner/domain/entities/categoria.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';
import 'package:gestor_agenda/features/planner/domain/repositories/agenda_repository.dart';

/// Implementación concreta de [AgendaRepository] respaldada por la API remota.
///
/// Traduce cualquier [AppException] o error de formato a un [Failure] del dominio.
class AgendaRepositoryImpl implements AgendaRepository {
  const AgendaRepositoryImpl({
    required this._remoteDataSource,
  });

  final AgendaRemoteDataSource _remoteDataSource;

  @override
  Future<List<Evento>> listarEventos() {
    return _execute(() async {
      final modelos = await _remoteDataSource.listarEventos();
      return modelos.map((m) => m.toEntity()).toList();
    });
  }

  @override
  Future<Evento> crearEvento(Evento evento) {
    return _execute(() async {
      final creado = await _remoteDataSource.crearEvento(
        EventoModel.fromEntity(evento),
      );
      return creado.toEntity();
    });
  }

  @override
  Future<Evento> actualizarEvento(Evento evento) {
    return _execute(() async {
      final actualizado = await _remoteDataSource.actualizarEvento(
        EventoModel.fromEntity(evento),
      );
      return actualizado.toEntity();
    });
  }

  @override
  Future<void> eliminarEvento(int id) {
    return _execute(() => _remoteDataSource.eliminarEvento(id));
  }

  @override
  Future<List<Categoria>> obtenerCategorias() {
    return _execute(() async {
      final modelos = await _remoteDataSource.obtenerCategorias();
      return modelos.map((m) => m.toEntity()).toList();
    });
  }

  Future<T> _execute<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } on NotFoundException catch (e) {
      throw NotFoundFailure(e.message);
    } on ValidationException catch (e) {
      throw ValidationFailure(e.message);
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } on FormatException {
      throw const ServerFailure('Error al interpretar la respuesta del servidor.');
    } catch (_) {
      throw const ServerFailure();
    }
  }
}
