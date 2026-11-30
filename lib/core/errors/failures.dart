/// Errores de negocio que la capa de dominio puede lanzar.
///
/// La capa de datos los produce al traducir errores de Dio/API, y la capa de
/// presentación los captura para mostrar un mensaje al usuario.
abstract class Failure implements Exception {
  final String mensaje;

  const Failure(this.mensaje);

  @override
  String toString() => mensaje;
}

/// Error producido por la API o por la base de datos.
class ServerFailure extends Failure {
  const ServerFailure([String mensaje = 'Ocurrió un error en el servidor.'])
      : super(mensaje);
}

/// No hay conexión o la petición agotó el tiempo de espera.
class NetworkFailure extends Failure {
  const NetworkFailure([String mensaje = 'No hay conexión con el servidor.'])
      : super(mensaje);
}

/// Los datos enviados no cumplen las reglas del dominio.
class ValidationFailure extends Failure {
  const ValidationFailure(super.mensaje);
}

/// El recurso solicitado no existe.
class NotFoundFailure extends Failure {
  const NotFoundFailure([String mensaje = 'El recurso solicitado no existe.'])
      : super(mensaje);
}
