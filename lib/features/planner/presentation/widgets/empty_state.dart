import 'package:flutter/material.dart';
import 'package:gestor_agenda/core/theme/app_theme.dart';

/// Estado vacío reutilizable con icono destacado, jerarquía de texto clara
/// y acción principal opcional para orientar al usuario.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final subtitle = message;
    final ctaLabel = actionLabel;
    final ctaCallback = onAction;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingLg,
          vertical: AppTheme.spacingXl,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: ExcludeSemantics(
                  child: Icon(
                    icon,
                    size: 32,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingMd),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              if (subtitle != null && subtitle.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: AppTheme.spacingSm),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (ctaLabel != null &&
                  ctaLabel.trim().isNotEmpty &&
                  ctaCallback != null) ...<Widget>[
                const SizedBox(height: AppTheme.spacingLg),
                FilledButton(
                  onPressed: ctaCallback,
                  child: Text(ctaLabel),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
