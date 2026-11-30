import '../entities/categoria.dart';
import '../entities/evento.dart';

/// Contrato de acceso a los datos de la agenda.
///
/// La implementación real vive en `data/repositories/agenda_repository_impl.dart`
/// y traduce los errores de Dio/API a [Failure] del dominio.
abstract class AgendaRepository {
  Future<List<Evento>> listarEventos();

  Future<Evento> crearEvento(Evento evento);

  Future<Evento> actualizarEvento(Evento evento);

  Future<void> eliminarEvento(int id);

  Future<List<Categoria>> obtenerCategorias();
}
