import 'package:gestor_agenda/core/constants/api_constants.dart';
import 'package:gestor_agenda/core/errors/exceptions.dart';
import 'package:gestor_agenda/core/network/dio_client.dart';
import 'package:gestor_agenda/features/planner/data/models/categoria_model.dart';
import 'package:gestor_agenda/features/planner/data/models/evento_model.dart';

/// Fuente de datos remota que consume la API REST (FastAPI + Neon).
abstract interface class AgendaRemoteDataSource {
  Future<List<EventoModel>> listarEventos();

  Future<EventoModel> crearEvento(EventoModel evento);

  Future<EventoModel> actualizarEvento(EventoModel evento);

  Future<void> eliminarEvento(int id);

  Future<List<CategoriaModel>> obtenerCategorias();
}

/// Implementación de [AgendaRemoteDataSource] usando [DioClient].
class AgendaRemoteDataSourceImpl implements AgendaRemoteDataSource {
  const AgendaRemoteDataSourceImpl({
    required this._client,
  });

  final DioClient _client;

  @override
  Future<List<EventoModel>> listarEventos() async {
    final response = await _client.get<dynamic>(
      ApiConstants.eventosEndpoint,
      queryParameters: const <String, dynamic>{
        'usuario_id': ApiConstants.defaultUsuarioId,
      },
    );
    final items = _expectList(response.data, 'eventos');
    return items.map(EventoModel.fromJson).toList();
  }

  @override
  Future<EventoModel> crearEvento(EventoModel evento) async {
    final response = await _client.post<dynamic>(
      ApiConstants.eventosEndpoint,
      data: evento.toPayloadJson(),
    );
    return EventoModel.fromJson(_expectMap(response.data, 'evento creado'));
  }

  @override
  Future<EventoModel> actualizarEvento(EventoModel evento) async {
    final id = evento.id;
    if (id == null || id <= 0) {
      throw const ValidationException(
        'El evento debe tener un id válido para actualizarse.',
      );
    }

    final response = await _client.put<dynamic>(
      '${ApiConstants.eventosEndpoint}/$id',
      data: evento.toPayloadJson(),
    );
    return EventoModel.fromJson(
      _expectMap(response.data, 'evento actualizado'),
    );
  }

  @override
  Future<void> eliminarEvento(int id) async {
    if (id <= 0) {
      throw const ValidationException(
        'El id del evento debe ser mayor a cero.',
      );
    }
    await _client.delete<dynamic>('${ApiConstants.eventosEndpoint}/$id');
  }

  @override
  Future<List<CategoriaModel>> obtenerCategorias() async {
    final response = await _client.get<dynamic>(
      ApiConstants.categoriasEndpoint,
      queryParameters: const <String, dynamic>{
        'usuario_id': ApiConstants.defaultUsuarioId,
      },
    );
    final items = _expectList(response.data, 'categorías');
    return items.map(CategoriaModel.fromJson).toList();
  }

  List<Map<String, dynamic>> _expectList(dynamic data, String context) {
    if (data is! List) {
      throw ServerException(
        'Formato de respuesta inesperado al obtener $context.',
      );
    }
    return data
        .map((item) => _expectMap(item, 'elemento de $context'))
        .toList();
  }

  Map<String, dynamic> _expectMap(dynamic data, String context) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    throw ServerException(
      'Formato de objeto inesperado en $context.',
    );
  }
}
