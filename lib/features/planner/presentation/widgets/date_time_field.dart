import 'package:flutter/material.dart';
import 'package:gestor_agenda/core/theme/app_theme.dart';
import 'package:gestor_agenda/core/utils/formatters.dart';

/// Campo de formulario para seleccionar fecha y, opcionalmente, hora.
class DateTimeField extends StatelessWidget {
  const DateTimeField({
    super.key,
    required this.label,
    required this.value,
    this.onChanged,
    this.hint = 'Selecciona una fecha',
    this.incluirHora = true,
    this.permitirLimpiar = false,
    this.enabled = true,
    this.firstDate,
    this.lastDate,
    this.validator,
    this.autovalidateMode,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?>? onChanged;
  final String hint;
  final bool incluirHora;
  final bool permitirLimpiar;
  final bool enabled;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final FormFieldValidator<DateTime>? validator;
  final AutovalidateMode? autovalidateMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final primera = firstDate ?? DateTime(2000);
    final ultima = lastDate ?? DateTime(2100);

    return FormField<DateTime>(
      initialValue: value,
      validator: validator,
      autovalidateMode: autovalidateMode,
      builder: (state) {
        final actual = state.value;
        final texto = actual == null
            ? ''
            : incluirHora
            ? formatearFechaHora(actual)
            : formatearFecha(actual);

        Future<void> seleccionar() async {
          final base = actual ?? DateTime.now();
          final inicial = base.isBefore(primera)
              ? primera
              : base.isAfter(ultima)
              ? ultima
              : base;
          final fecha = await showDatePicker(
            context: context,
            initialDate: inicial,
            firstDate: primera,
            lastDate: ultima,
          );
          if (fecha == null || !context.mounted) {
            return;
          }

          var seleccionada = fecha;
          if (incluirHora) {
            final hora = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.fromDateTime(actual ?? DateTime.now()),
            );
            if (hora == null || !context.mounted) {
              return;
            }
            seleccionada = DateTime(
              fecha.year,
              fecha.month,
              fecha.day,
              hora.hour,
              hora.minute,
            );
          }

          state.didChange(seleccionada);
          onChanged?.call(seleccionada);
        }

        void limpiar() {
          state.didChange(null);
          onChanged?.call(null);
        }

        return Semantics(
          button: true,
          label: '$label, ${actual == null ? hint : texto}',
          child: InkWell(
            onTap: enabled ? seleccionar : null,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            child: InputDecorator(
              isEmpty: actual == null,
              decoration: InputDecoration(
                labelText: label,
                hintText: hint,
                floatingLabelBehavior: FloatingLabelBehavior.always,
                errorText: state.errorText,
                enabled: enabled,
                prefixIcon: const Icon(Icons.event_outlined),
                suffixIcon: actual != null && permitirLimpiar
                    ? IconButton(
                        tooltip: 'Limpiar fecha',
                        onPressed: enabled ? limpiar : null,
                        icon: const Icon(Icons.clear),
                      )
                    : const Icon(Icons.arrow_drop_down),
              ),
              child: Text(
                texto,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: actual == null
                      ? colors.onSurfaceVariant
                      : colors.onSurface,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
