/// Constantes de conexión para la API REST (FastAPI) que conecta con Neon.
///
/// La URL base se configura en tiempo de compilación con `--dart-define=API_URL=...`
/// (por ejemplo `http://10.0.2.2:8000` en emulador Android o la URL de Render).
abstract final class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://agenda-hs33.onrender.com',
  );

  static const String healthEndpoint = '/health';
  static const String eventosEndpoint = '/eventos';
  static const String categoriasEndpoint = '/categorias';

  static const int defaultUsuarioId = 1;

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);
}
