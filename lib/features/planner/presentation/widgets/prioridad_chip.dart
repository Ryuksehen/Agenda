import 'package:flutter/material.dart';
import 'package:gestor_agenda/features/planner/domain/entities/prioridad.dart';

import 'prioridad_palette.dart';

/// Chip compacto que representa visualmente una [Prioridad].
class PrioridadChip extends StatelessWidget {
  const PrioridadChip({super.key, required this.prioridad});

  final Prioridad prioridad;

  @override
  Widget build(BuildContext context) {
    final palette = PrioridadPalette.of(context, prioridad);
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      label: 'Prioridad ${palette.etiqueta}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: palette.container,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: palette.color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: palette.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              palette.etiqueta,
              style: textTheme.labelMedium?.copyWith(
                color: palette.onContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
