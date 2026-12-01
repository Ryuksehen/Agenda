import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestor_agenda/core/theme/app_theme.dart';
import 'package:gestor_agenda/core/utils/formatters.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';
import 'package:gestor_agenda/features/planner/presentation/bloc/agenda_bloc.dart';
import 'package:gestor_agenda/features/planner/presentation/widgets/agenda_calendar.dart';
import 'package:gestor_agenda/features/planner/presentation/widgets/empty_state.dart';
import 'package:gestor_agenda/features/planner/presentation/widgets/event_card.dart';
import 'package:gestor_agenda/features/planner/presentation/widgets/filtros_bar.dart';

import 'evento_form_page.dart';

/// Pantalla principal: calendario, filtros y lista de eventos.
///
/// Desde aquí se crea (botón +), edita y elimina (tocando una tarjeta) y se
/// completa un evento (botón de la tarjeta). Muestra en un SnackBar el
/// mensaje que deja el [AgendaBloc] tras cada operación.
class AgendaPage extends StatefulWidget {
  const AgendaPage({super.key});

  @override
  State<AgendaPage> createState() => _AgendaPageState();
}

class _AgendaPageState extends State<AgendaPage> {
  /// Mes visible del calendario. Es estado de la vista, no del negocio.
  DateTime _mesVisible = DateTime.now();

  void _abrirFormulario({Evento? evento}) {
    final dia = context.read<AgendaBloc>().state.diaSeleccionado;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EventoFormPage(evento: evento, fechaInicial: dia),
      ),
    );
  }

  void _mostrarMensaje(BuildContext context, AgendaState state) {
    final mensaje = state.mensaje;
    if (mensaje == null) return;

    final colors = Theme.of(context).colorScheme;
    final esError = state.tipoMensaje == TipoMensaje.error;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: esError ? colors.error : null,
          behavior: SnackBarBehavior.floating,
        ),
      );
    context.read<AgendaBloc>().add(const MensajeMostrado());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AgendaBloc, AgendaState>(
      listenWhen: (anterior, actual) =>
          actual.mensaje != null && anterior.mensaje != actual.mensaje,
      listener: _mostrarMensaje,
      builder: (context, state) {
        final bloc = context.read<AgendaBloc>();
        return Scaffold(
          appBar: AppBar(
            title: const Text('Mi agenda'),
            actions: <Widget>[
              if (state.diaSeleccionado != null)
                IconButton(
                  tooltip: 'Ver todos los días',
                  icon: const Icon(Icons.calendar_view_month),
                  onPressed: () => bloc.add(const DiaSeleccionado(null)),
                ),
              IconButton(
                tooltip: 'Recargar',
                icon: const Icon(Icons.refresh),
                onPressed: state.status == AgendaStatus.cargando
                    ? null
                    : () => bloc.add(const AgendaCargaSolicitada()),
              ),
            ],
            bottom: state.procesando
                ? const PreferredSize(
                    preferredSize: Size.fromHeight(4),
                    child: LinearProgressIndicator(),
                  )
                : null,
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _abrirFormulario(),
            icon: const Icon(Icons.add),
            label: const Text('Nuevo evento'),
          ),
          body: SafeArea(child: _cuerpo(context, state)),
        );
      },
    );
  }

  Widget _cuerpo(BuildContext context, AgendaState state) {
    final bloc = context.read<AgendaBloc>();
    final cargaInicial = state.eventos.isEmpty &&
        (state.status == AgendaStatus.inicial ||
            state.status == AgendaStatus.cargando);

    if (cargaInicial) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == AgendaStatus.fallo && state.eventos.isEmpty) {
      return EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'No se pudo cargar la agenda',
        message: 'Revisa tu conexión e inténtalo de nuevo.',
        actionLabel: 'Reintentar',
        onAction: () => bloc.add(const AgendaCargaSolicitada()),
      );
    }

    final eventos = state.eventosDelDia;
    final dia = state.diaSeleccionado;

    return RefreshIndicator(
      onRefresh: () async {
        bloc.add(const AgendaCargaSolicitada());
        await bloc.stream.firstWhere(
          (s) => s.status != AgendaStatus.cargando,
        );
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: AgendaCalendar(
              eventos: state.eventosFiltrados,
              focusedDay: _mesVisible,
              selectedDay: dia,
              onDaySelected: (seleccionado, enfocado) {
                setState(() => _mesVisible = enfocado);
                // Tocar otra vez el día elegido vuelve a mostrar todos.
                final mismoDia = dia != null &&
                    dia.year == seleccionado.year &&
                    dia.month == seleccionado.month &&
                    dia.day == seleccionado.day;
                bloc.add(DiaSeleccionado(mismoDia ? null : seleccionado));
              },
              onPageChanged: (enfocado) => _mesVisible = enfocado,
            ),
          ),
          SliverToBoxAdapter(
            child: FiltrosBar(
              categorias: state.categorias,
              prioridad: state.filtroPrioridad,
              estado: state.filtroEstado,
              categoriaId: state.filtroCategoriaId,
              onPrioridadChanged: (p) => bloc.add(FiltroPrioridadCambiado(p)),
              onEstadoChanged: (e) => bloc.add(FiltroEstadoCambiado(e)),
              onCategoriaChanged: (c) => bloc.add(FiltroCategoriaCambiado(c)),
              onLimpiar: () => bloc.add(const FiltrosLimpiados()),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacingMd,
              AppTheme.spacingSm,
              AppTheme.spacingMd,
              AppTheme.spacingSm,
            ),
            sliver: SliverToBoxAdapter(
              child: Text(
                dia == null
                    ? 'Todos los eventos (${eventos.length})'
                    : 'Eventos del ${formatearFecha(dia)} (${eventos.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          if (eventos.isEmpty)
            SliverToBoxAdapter(child: _vacio(state))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.spacingMd,
                0,
                AppTheme.spacingMd,
                96,
              ),
              sliver: SliverList.separated(
                itemCount: eventos.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppTheme.spacingSm),
                itemBuilder: (context, index) {
                  final evento = eventos[index];
                  return EventCard(
                    key: ValueKey<int?>(evento.id),
                    evento: evento,
                    categoria: state.categoriaDe(evento),
                    onTap: () => _abrirFormulario(evento: evento),
                    onToggleCompletado: state.procesando
                        ? null
                        : () => bloc.add(EventoCompletadoAlternado(evento)),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _vacio(AgendaState state) {
    final bloc = context.read<AgendaBloc>();
    if (state.hayFiltros) {
      return EmptyState(
        icon: Icons.filter_alt_off_outlined,
        title: 'Ningún evento coincide',
        message: 'Prueba con otros filtros.',
        actionLabel: 'Limpiar filtros',
        onAction: () => bloc.add(const FiltrosLimpiados()),
      );
    }
    return EmptyState(
      icon: Icons.event_available_outlined,
      title: state.diaSeleccionado == null
          ? 'Aún no tienes eventos'
          : 'Nada programado este día',
      message: 'Crea uno con el botón "Nuevo evento".',
      actionLabel: 'Crear evento',
      onAction: _abrirFormulario,
    );
  }
}
