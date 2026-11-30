import 'package:flutter/material.dart';
import 'package:gestor_agenda/core/theme/app_theme.dart';
import 'package:gestor_agenda/features/planner/domain/entities/categoria.dart';
import 'package:gestor_agenda/features/planner/domain/entities/estado_evento.dart';
import 'package:gestor_agenda/features/planner/domain/entities/prioridad.dart';

import 'prioridad_palette.dart';

/// Barra horizontal de filtros por prioridad, estado y categoría.
class FiltrosBar extends StatelessWidget {
  const FiltrosBar({
    super.key,
    required this.categorias,
    required this.onPrioridadChanged,
    required this.onEstadoChanged,
    required this.onCategoriaChanged,
    this.prioridad,
    this.estado,
    this.categoriaId,
    this.onLimpiar,
  });

  final List<Categoria> categorias;
  final Prioridad? prioridad;
  final EstadoEvento? estado;
  final int? categoriaId;
  final ValueChanged<Prioridad?> onPrioridadChanged;
  final ValueChanged<EstadoEvento?> onEstadoChanged;
  final ValueChanged<int?> onCategoriaChanged;
  final VoidCallback? onLimpiar;

  bool get _hayFiltros =>
      prioridad != null || estado != null || categoriaId != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingMd,
        vertical: AppTheme.spacingSm,
      ),
      child: Row(
        children: <Widget>[
          for (final valor in Prioridad.values) ...<Widget>[
            _FiltroPrioridad(
              prioridad: valor,
              seleccionada: prioridad == valor,
              onSelected: () =>
                  onPrioridadChanged(prioridad == valor ? null : valor),
            ),
            const SizedBox(width: AppTheme.spacingSm),
          ],
          for (final valor in EstadoEvento.values) ...<Widget>[
            FilterChip(
              label: Text(
                valor == EstadoEvento.pendiente ? 'Pendientes' : 'Completados',
              ),
              selected: estado == valor,
              onSelected: (_) =>
                  onEstadoChanged(estado == valor ? null : valor),
              selectedColor: colors.secondaryContainer,
              labelStyle: theme.textTheme.labelMedium?.copyWith(
                color: estado == valor
                    ? colors.onSecondaryContainer
                    : colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
              side: BorderSide(color: colors.outlineVariant),
              showCheckmark: false,
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: AppTheme.spacingSm),
          ],
          _CategoriaDropdown(
            categorias: categorias,
            categoriaId: categoriaId,
            onChanged: onCategoriaChanged,
          ),
          if (_hayFiltros && onLimpiar != null) ...<Widget>[
            const SizedBox(width: AppTheme.spacingSm),
            TextButton.icon(
              onPressed: onLimpiar,
              icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
              label: const Text('Limpiar'),
            ),
          ],
        ],
      ),
    );
  }
}

class _FiltroPrioridad extends StatelessWidget {
  const _FiltroPrioridad({
    required this.prioridad,
    required this.seleccionada,
    required this.onSelected,
  });

  final Prioridad prioridad;
  final bool seleccionada;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = PrioridadPalette.of(context, prioridad);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return FilterChip(
      label: Text(palette.etiqueta),
      selected: seleccionada,
      onSelected: (_) => onSelected(),
      avatar: _PuntoColor(color: palette.color),
      selectedColor: palette.container,
      labelStyle: theme.textTheme.labelMedium?.copyWith(
        color: seleccionada ? palette.onContainer : colors.onSurface,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(
        color: seleccionada
            ? palette.color.withValues(alpha: 0.45)
            : colors.outlineVariant,
      ),
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
    );
  }
}

class _CategoriaDropdown extends StatelessWidget {
  const _CategoriaDropdown({
    required this.categorias,
    required this.categoriaId,
    required this.onChanged,
  });

  final List<Categoria> categorias;
  final int? categoriaId;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SizedBox(
      height: 48,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            value: categoriaId ?? 0,
            isDense: true,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            icon: Icon(
              Icons.keyboard_arrow_down,
              size: 18,
              color: colors.onSurfaceVariant,
            ),
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurface,
            ),
            items: <DropdownMenuItem<int>>[
              const DropdownMenuItem<int>(value: 0, child: Text('Categoría')),
              for (final categoria in categorias)
                DropdownMenuItem<int>(
                  value: categoria.id,
                  child: Text(categoria.nombre),
                ),
            ],
            onChanged: (value) => onChanged(value == 0 ? null : value),
          ),
        ),
      ),
    );
  }
}

class _PuntoColor extends StatelessWidget {
  const _PuntoColor({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 12,
      height: 12,
      child: Center(
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}
