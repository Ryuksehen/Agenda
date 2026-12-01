import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestor_agenda/core/theme/app_theme.dart';
import 'package:gestor_agenda/core/utils/validators.dart';
import 'package:gestor_agenda/features/planner/domain/entities/estado_evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/prioridad.dart';
import 'package:gestor_agenda/features/planner/presentation/bloc/agenda_bloc.dart';
import 'package:gestor_agenda/features/planner/presentation/widgets/custom_input.dart';
import 'package:gestor_agenda/features/planner/presentation/widgets/date_time_field.dart';
import 'package:gestor_agenda/features/planner/presentation/widgets/prioridad_palette.dart';

/// Formulario para crear un evento nuevo o editar uno existente.
///
/// Si [evento] es `null` crea; si no, edita y permite eliminar.
/// Envía los cambios al [AgendaBloc] y se cierra cuando la operación
/// termina bien. Si falla, se queda abierto y `AgendaPage` muestra el error.
class EventoFormPage extends StatefulWidget {
  const EventoFormPage({super.key, this.evento, this.fechaInicial});

  final Evento? evento;

  /// Día sugerido para un evento nuevo (por ejemplo, el día del calendario).
  final DateTime? fechaInicial;

  @override
  State<EventoFormPage> createState() => _EventoFormPageState();
}

class _EventoFormPageState extends State<EventoFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tituloController;
  late final TextEditingController _descripcionController;
  late DateTime? _fechaInicio;
  late DateTime? _fechaFin;
  late Prioridad _prioridad;
  late EstadoEvento _estado;
  late int? _categoriaId;

  /// `true` desde que este formulario envía algo al Bloc hasta que termina.
  bool _enviado = false;

  bool get _esEdicion => widget.evento != null;

  @override
  void initState() {
    super.initState();
    final evento = widget.evento;
    _tituloController = TextEditingController(text: evento?.titulo ?? '');
    _descripcionController = TextEditingController(
      text: evento?.descripcion ?? '',
    );
    _fechaInicio = evento?.fechaInicio ?? _fechaSugerida(widget.fechaInicial);
    _fechaFin = evento?.fechaFin;
    _prioridad = evento?.prioridad ?? Prioridad.media;
    _estado = evento?.estado ?? EstadoEvento.pendiente;
    _categoriaId = evento?.categoriaId;
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  /// Usa el día indicado con la próxima hora en punto.
  static DateTime _fechaSugerida(DateTime? dia) {
    final ahora = DateTime.now();
    final base = dia ?? ahora;
    return DateTime(base.year, base.month, base.day, ahora.hour + 1);
  }

  void _guardar() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final descripcion = _descripcionController.text.trim();
    final evento = Evento(
      id: widget.evento?.id,
      titulo: _tituloController.text.trim(),
      descripcion: descripcion.isEmpty ? null : descripcion,
      fechaInicio: _fechaInicio!,
      fechaFin: _fechaFin,
      prioridad: _prioridad,
      estado: _estado,
      categoriaId: _categoriaId,
    );

    setState(() => _enviado = true);
    context.read<AgendaBloc>().add(
      _esEdicion
          ? EventoActualizacionSolicitada(evento)
          : EventoCreacionSolicitada(evento),
    );
  }

  Future<void> _eliminar() async {
    final id = widget.evento?.id;
    if (id == null) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar evento'),
        content: Text(
          '¿Seguro que quieres eliminar "${widget.evento!.titulo}"? '
          'Esta acción no se puede deshacer.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;
    setState(() => _enviado = true);
    context.read<AgendaBloc>().add(EventoEliminacionSolicitada(id));
  }

  void _alTerminarOperacion(BuildContext context, AgendaState state) {
    if (!_enviado) return;
    setState(() => _enviado = false);
    if (state.tipoMensaje == TipoMensaje.exito) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AgendaBloc, AgendaState>(
      listenWhen: (anterior, actual) =>
          anterior.procesando && !actual.procesando,
      listener: _alTerminarOperacion,
      child: BlocBuilder<AgendaBloc, AgendaState>(
        buildWhen: (anterior, actual) =>
            anterior.procesando != actual.procesando ||
            anterior.categorias != actual.categorias,
        builder: (context, state) {
          final ocupado = state.procesando;
          return Scaffold(
            appBar: AppBar(
              title: Text(_esEdicion ? 'Editar evento' : 'Nuevo evento'),
              actions: <Widget>[
                if (_esEdicion)
                  IconButton(
                    tooltip: 'Eliminar evento',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: ocupado ? null : _eliminar,
                  ),
              ],
              bottom: ocupado
                  ? const PreferredSize(
                      preferredSize: Size.fromHeight(4),
                      child: LinearProgressIndicator(),
                    )
                  : null,
            ),
            body: SafeArea(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(AppTheme.spacingMd),
                  children: <Widget>[
                    CustomInput(
                      controller: _tituloController,
                      label: 'Título',
                      hint: 'Ej.: Reunión de equipo',
                      prefixIcon: const Icon(Icons.title),
                      maxLength: maxLongitudTitulo,
                      validator: validarTitulo,
                      enabled: !ocupado,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppTheme.spacingMd),
                    CustomInput(
                      controller: _descripcionController,
                      label: 'Descripción (opcional)',
                      prefixIcon: const Icon(Icons.notes),
                      maxLines: 4,
                      minLines: 2,
                      enabled: !ocupado,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: AppTheme.spacingMd),
                    DateTimeField(
                      label: 'Inicio',
                      value: _fechaInicio,
                      enabled: !ocupado,
                      onChanged: (fecha) => setState(() => _fechaInicio = fecha),
                      validator: (fecha) =>
                          validarFechaRequerida(fecha, campo: 'la fecha de inicio'),
                    ),
                    const SizedBox(height: AppTheme.spacingMd),
                    DateTimeField(
                      label: 'Fin (opcional)',
                      value: _fechaFin,
                      hint: 'Sin fecha de fin',
                      permitirLimpiar: true,
                      enabled: !ocupado,
                      onChanged: (fecha) => setState(() => _fechaFin = fecha),
                      validator: (fecha) =>
                          validarRangoFechas(_fechaInicio, fecha),
                    ),
                    const SizedBox(height: AppTheme.spacingLg),
                    Text(
                      'Prioridad',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppTheme.spacingSm),
                    SegmentedButton<Prioridad>(
                      segments: <ButtonSegment<Prioridad>>[
                        for (final p in Prioridad.values)
                          ButtonSegment<Prioridad>(
                            value: p,
                            label: Text(PrioridadPalette.of(context, p).etiqueta),
                          ),
                      ],
                      selected: <Prioridad>{_prioridad},
                      onSelectionChanged: ocupado
                          ? null
                          : (seleccion) =>
                                setState(() => _prioridad = seleccion.first),
                    ),
                    const SizedBox(height: AppTheme.spacingLg),
                    DropdownButtonFormField<int?>(
                      isExpanded: true,
                      initialValue: state.categorias.any(
                            (c) => c.id == _categoriaId,
                          )
                          ? _categoriaId
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Categoría',
                        prefixIcon: Icon(Icons.label_outline),
                      ),
                      items: <DropdownMenuItem<int?>>[
                        const DropdownMenuItem<int?>(
                          child: Text('Sin categoría'),
                        ),
                        for (final categoria in state.categorias)
                          DropdownMenuItem<int?>(
                            value: categoria.id,
                            child: Text(categoria.nombre),
                          ),
                      ],
                      onChanged: ocupado
                          ? null
                          : (id) => setState(() => _categoriaId = id),
                    ),
                    if (_esEdicion) ...<Widget>[
                      const SizedBox(height: AppTheme.spacingMd),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Completado'),
                        value: _estado == EstadoEvento.completado,
                        onChanged: ocupado
                            ? null
                            : (valor) => setState(
                                () => _estado = valor
                                    ? EstadoEvento.completado
                                    : EstadoEvento.pendiente,
                              ),
                      ),
                    ],
                    const SizedBox(height: AppTheme.spacingLg),
                    FilledButton.icon(
                      onPressed: ocupado ? null : _guardar,
                      icon: const Icon(Icons.check),
                      label: Text(
                        _esEdicion ? 'Guardar cambios' : 'Crear evento',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
