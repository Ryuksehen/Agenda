/// Excepción base lanzada por la capa de datos y red antes de traducirse
/// a [Failure] en el repositorio.
sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => '$runtimeType(statusCode: $statusCode, message: $message)';
}

/// Error de servidor o respuesta inesperada de la API.
final class ServerException extends AppException {
  const ServerException([
    super.message = 'Ocurrió un error en el servidor.',
    int? statusCode,
  ]) : super(statusCode: statusCode);
}

/// Sin conexión a internet o tiempo de espera agotado.
final class NetworkException extends AppException {
  const NetworkException([
    super.message = 'No hay conexión con el servidor.',
  ]);
}

/// Recurso no encontrado en la API (HTTP 404).
final class NotFoundException extends AppException {
  const NotFoundException([
    super.message = 'El recurso solicitado no existe.',
  ]) : super(statusCode: 404);
}

/// Datos rechazados por validación en la API o formato inválido (HTTP 400/422).
final class ValidationException extends AppException {
  const ValidationException(
    super.message, {
    super.statusCode,
  });
}
