import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:gestor_agenda/core/constants/api_constants.dart';
import 'package:gestor_agenda/core/network/dio_client.dart';
import 'package:gestor_agenda/features/planner/data/datasources/agenda_remote_datasource.dart';
import 'package:gestor_agenda/features/planner/data/repositories/agenda_repository_impl.dart';
import 'package:gestor_agenda/features/planner/domain/repositories/agenda_repository.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/actualizar_evento.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/crear_evento.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/eliminar_evento.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/listar_eventos.dart';
import 'package:gestor_agenda/features/planner/domain/usecases/obtener_categorias.dart';
import 'package:gestor_agenda/features/planner/presentation/bloc/agenda_bloc.dart';

/// Localizador de servicios global (`get_it`).
final GetIt sl = GetIt.instance;

/// Registra todas las dependencias de la app.
///
/// Se llama una vez en `main()` antes de `runApp`. Las capas se registran
/// de abajo hacia arriba: red → datos → dominio → presentación.
///
/// [dioClient] permite inyectar un cliente distinto (por ejemplo en pruebas).
Future<void> init({DioClient? dioClient}) async {
  // Presentación: factory para que cada pantalla reciba un Bloc nuevo.
  sl.registerFactory<AgendaBloc>(
    () => AgendaBloc(
      listarEventos: sl(),
      obtenerCategorias: sl(),
      crearEvento: sl(),
      actualizarEvento: sl(),
      eliminarEvento: sl(),
    ),
  );

  // Dominio: casos de uso.
  sl
    ..registerLazySingleton<ListarEventos>(() => ListarEventos(sl()))
    ..registerLazySingleton<ObtenerCategorias>(() => ObtenerCategorias(sl()))
    ..registerLazySingleton<CrearEvento>(() => CrearEvento(sl()))
    ..registerLazySingleton<ActualizarEvento>(() => ActualizarEvento(sl()))
    ..registerLazySingleton<EliminarEvento>(() => EliminarEvento(sl()));

  // Datos.
  sl
    ..registerLazySingleton<AgendaRepository>(
      () => AgendaRepositoryImpl(remoteDataSource: sl()),
    )
    ..registerLazySingleton<AgendaRemoteDataSource>(
      () => AgendaRemoteDataSourceImpl(client: sl()),
    );

  // Red.
  sl.registerLazySingleton<DioClient>(
    () => dioClient ?? DioClient(dio: _crearDio()),
  );
}

/// Tiempo máximo de espera de la app.
///
/// La API gratuita de Render se duerme tras unos minutos sin uso y tarda
/// 30-50 s en despertar, más que los 15 s por defecto de [ApiConstants].
/// Con 60 s la primera carga espera a que despierte en vez de fallar.
const Duration _timeoutApp = Duration(seconds: 60);

/// Mismo [Dio] que crea [DioClient] por defecto, pero con [_timeoutApp].
Dio _crearDio() {
  var baseUrl = ApiConstants.baseUrl.trim();
  if (baseUrl.endsWith('/')) {
    baseUrl = baseUrl.substring(0, baseUrl.length - 1);
  }
  return Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: _timeoutApp,
      receiveTimeout: _timeoutApp,
      sendTimeout: _timeoutApp,
      headers: const <String, String>{
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=utf-8',
      },
    ),
  );
}
