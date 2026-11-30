import 'package:flutter/material.dart';
import 'package:gestor_agenda/core/theme/app_theme.dart';
import 'package:gestor_agenda/features/planner/domain/entities/prioridad.dart';

/// Traduce una [Prioridad] del dominio a tokens visuales del tema.
class PrioridadPalette {
  const PrioridadPalette({
    required this.etiqueta,
    required this.color,
    required this.container,
    required this.onContainer,
  });

  final String etiqueta;
  final Color color;
  final Color container;
  final Color onContainer;

  /// Resuelve la paleta según el tema activo.
  static PrioridadPalette of(BuildContext context, Prioridad prioridad) {
    final colors = AgendaColors.of(context);
    return switch (prioridad) {
      Prioridad.baja => PrioridadPalette(
        etiqueta: 'Baja',
        color: colors.success,
        container: colors.successContainer,
        onContainer: colors.onSuccessContainer,
      ),
      Prioridad.media => PrioridadPalette(
        etiqueta: 'Media',
        color: colors.warning,
        container: colors.warningContainer,
        onContainer: colors.onWarningContainer,
      ),
      Prioridad.alta => PrioridadPalette(
        etiqueta: 'Alta',
        color: colors.danger,
        container: colors.dangerContainer,
        onContainer: colors.onDangerContainer,
      ),
    };
  }
}
