import 'package:flutter/material.dart';
import 'package:gestor_agenda/core/theme/app_theme.dart';
import 'package:gestor_agenda/core/utils/formatters.dart';
import 'package:gestor_agenda/features/planner/domain/entities/categoria.dart';
import 'package:gestor_agenda/features/planner/domain/entities/estado_evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';

import 'prioridad_chip.dart';
import 'prioridad_palette.dart';

/// Tarjeta reutilizable para mostrar un evento en una lista.
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.evento,
    this.categoria,
    this.onTap,
    this.onToggleCompletado,
  });

  final Evento evento;
  final Categoria? categoria;
  final VoidCallback? onTap;
  final VoidCallback? onToggleCompletado;

  bool get _completado => evento.estado == EstadoEvento.completado;

  Color? _colorCategoria() {
    final hex = categoria?.colorHex;
    if (hex == null) {
      return null;
    }

    final limpio = hex.replaceFirst('#', '');
    if (limpio.length != 6) {
      return null;
    }

    final valor = int.tryParse(limpio, radix: 16);
    if (valor == null) {
      return null;
    }

    return Color(0xFF000000 | valor);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final prioridadColor = PrioridadPalette.of(context, evento.prioridad).color;
    final categoriaActual = categoria;
    final categoriaColor = _colorCategoria();
    final descripcion = evento.descripcion?.trim();

    return Semantics(
      button: onTap != null,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(width: 4, color: prioridadColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingMd),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                evento.titulo,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  decoration: _completado
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: _completado
                                      ? colors.onSurfaceVariant
                                      : colors.onSurface,
                                ),
                              ),
                            ),
                            if (onToggleCompletado != null) ...<Widget>[
                              const SizedBox(width: AppTheme.spacingSm),
                              IconButton(
                                tooltip: _completado
                                    ? 'Marcar como pendiente'
                                    : 'Marcar como completado',
                                onPressed: onToggleCompletado,
                                icon: Icon(
                                  _completado
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  color: _completado
                                      ? colors.primary
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: AppTheme.spacingXs),
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.schedule_outlined,
                              size: 16,
                              color: colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: AppTheme.spacingXs),
                            Expanded(
                              child: Text(
                                formatearRangoFechas(
                                  evento.fechaInicio,
                                  evento.fechaFin,
                                ),
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                        if (descripcion != null &&
                            descripcion.isNotEmpty) ...<Widget>[
                          const SizedBox(height: AppTheme.spacingSm),
                          Text(
                            descripcion,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppTheme.spacingSm),
                        Wrap(
                          spacing: AppTheme.spacingSm,
                          runSpacing: AppTheme.spacingXs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            PrioridadChip(prioridad: evento.prioridad),
                            if (categoriaActual != null)
                              _CategoriaBadge(
                                nombre: categoriaActual.nombre,
                                color: categoriaColor ?? colors.primary,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoriaBadge extends StatelessWidget {
  const _CategoriaBadge({required this.nombre, required this.color});

  final String nombre;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              nombre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
