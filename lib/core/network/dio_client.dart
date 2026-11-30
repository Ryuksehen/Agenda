import 'package:dio/dio.dart';

import 'package:gestor_agenda/core/constants/api_constants.dart';
import 'package:gestor_agenda/core/errors/exceptions.dart';

/// Cliente HTTP basado en [Dio] para consumir la API FastAPI de Agenda.
///
/// Centraliza la configuración base y traduce [DioException] en excepciones
/// tipadas de la capa de datos ([AppException]).
class DioClient {
  DioClient({
    Dio? dio,
    String? baseUrl,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: _normalizeBaseUrl(baseUrl ?? ApiConstants.baseUrl),
               connectTimeout: ApiConstants.connectTimeout,
               receiveTimeout: ApiConstants.receiveTimeout,
               sendTimeout: ApiConstants.sendTimeout,
               headers: const <String, String>{
                 'Accept': 'application/json',
                 'Content-Type': 'application/json; charset=utf-8',
               },
             ),
           );

  final Dio _dio;

  static String _normalizeBaseUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return _guard(
      () => _dio.get<T>(path, queryParameters: queryParameters),
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
  }) {
    return _guard(() => _dio.post<T>(path, data: data));
  }

  Future<Response<T>> put<T>(
    String path, {
    Object? data,
  }) {
    return _guard(() => _dio.put<T>(path, data: data));
  }

  Future<Response<T>> delete<T>(String path) {
    return _guard(() => _dio.delete<T>(path));
  }

  Future<Response<T>> _guard<T>(
    Future<Response<T>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  AppException _mapDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const NetworkException(
          'Tiempo de espera agotado al conectar con el servidor.',
        );
      case DioExceptionType.connectionError:
        return const NetworkException(
          'No se pudo establecer conexión con el servidor.',
        );
      case DioExceptionType.badCertificate:
        return const NetworkException(
          'Error de certificado SSL al conectar con el servidor.',
        );
      case DioExceptionType.cancel:
        return const NetworkException('La solicitud fue cancelada.');
      case DioExceptionType.badResponse:
        return _mapBadResponse(exception.response);
      case DioExceptionType.unknown:
        return const NetworkException(
          'Error de red inesperado al comunicarse con el servidor.',
        );
    }
  }

  AppException _mapBadResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final message = _extractErrorMessage(response?.data);

    if (statusCode == 404) {
      return NotFoundException(
        message ?? 'El recurso solicitado no existe.',
      );
    }

    if (statusCode == 400 || statusCode == 422) {
      return ValidationException(
        message ?? 'Los datos enviados no son válidos.',
        statusCode: statusCode,
      );
    }

    return ServerException(
      message ?? 'Ocurrió un error en el servidor.',
      statusCode,
    );
  }

  String? _extractErrorMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final detail = data['detail'] ?? data['error'] ?? data['message'];
      if (detail is String && detail.trim().isNotEmpty) {
        return detail;
      }
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map<String, dynamic> && first['msg'] is String) {
          return first['msg'] as String;
        }
      }
    }
    if (data is String && data.trim().isNotEmpty) {
      return data;
    }
    return null;
  }
}
