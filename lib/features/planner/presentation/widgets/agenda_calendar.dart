import 'package:flutter/material.dart';
import 'package:gestor_agenda/features/planner/domain/entities/evento.dart';
import 'package:table_calendar/table_calendar.dart';

/// Calendario mensual con marcadores para los días que tienen eventos.
///
/// Requiere que `main.dart` haya ejecutado
/// `initializeDateFormatting('es_ES')` antes de construir la app.
class AgendaCalendar extends StatelessWidget {
  const AgendaCalendar({
    super.key,
    required this.eventos,
    required this.focusedDay,
    required this.onDaySelected,
    this.selectedDay,
    this.onPageChanged,
    this.firstDay,
    this.lastDay,
  });

  final List<Evento> eventos;
  final DateTime focusedDay;
  final DateTime? selectedDay;
  final void Function(DateTime selectedDay, DateTime focusedDay) onDaySelected;
  final void Function(DateTime focusedDay)? onPageChanged;
  final DateTime? firstDay;
  final DateTime? lastDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final eventosPorDia = _agruparPorDia(eventos);
    final baseTextStyle = theme.textTheme.bodyMedium ?? const TextStyle();

    return TableCalendar<Evento>(
      locale: 'es_ES',
      firstDay: firstDay ?? DateTime(2020),
      lastDay: lastDay ?? DateTime(2035, 12, 31),
      focusedDay: focusedDay,
      calendarFormat: CalendarFormat.month,
      availableCalendarFormats: const <CalendarFormat, String>{
        CalendarFormat.month: 'Mes',
      },
      startingDayOfWeek: StartingDayOfWeek.monday,
      selectedDayPredicate: (day) =>
          selectedDay != null && isSameDay(selectedDay, day),
      onDaySelected: onDaySelected,
      onPageChanged: onPageChanged,
      eventLoader: (day) => eventosPorDia[_normalizar(day)] ?? const <Evento>[],
      headerStyle: HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
        titleTextStyle: theme.textTheme.titleMedium ?? const TextStyle(),
        leftChevronIcon: Semantics(
          label: 'Mes anterior',
          button: true,
          child: Icon(Icons.chevron_left, color: colors.onSurfaceVariant),
        ),
        rightChevronIcon: Semantics(
          label: 'Mes siguiente',
          button: true,
          child: Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
        ),
      ),
      daysOfWeekStyle: DaysOfWeekStyle(
        weekdayStyle: theme.textTheme.labelSmall ?? const TextStyle(),
        weekendStyle: (theme.textTheme.labelSmall ?? const TextStyle())
            .copyWith(color: colors.onSurfaceVariant),
      ),
      calendarStyle: CalendarStyle(
        outsideDaysVisible: false,
        todayDecoration: BoxDecoration(
          color: colors.primaryContainer,
          shape: BoxShape.circle,
        ),
        todayTextStyle: TextStyle(
          color: colors.onPrimaryContainer,
          fontWeight: FontWeight.w600,
        ),
        selectedDecoration: BoxDecoration(
          color: colors.primary,
          shape: BoxShape.circle,
        ),
        selectedTextStyle: TextStyle(
          color: colors.onPrimary,
          fontWeight: FontWeight.w600,
        ),
        markerDecoration: BoxDecoration(
          color: colors.tertiary,
          shape: BoxShape.circle,
        ),
        markerSize: 5,
        markersMaxCount: 3,
        cellMargin: const EdgeInsets.all(4),
        defaultTextStyle: baseTextStyle,
        weekendTextStyle: baseTextStyle.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
      rowHeight: 48,
      daysOfWeekHeight: 24,
    );
  }

  static DateTime _normalizar(DateTime fecha) {
    return DateTime(fecha.year, fecha.month, fecha.day);
  }

  static Map<DateTime, List<Evento>> _agruparPorDia(List<Evento> eventos) {
    final mapa = <DateTime, List<Evento>>{};

    for (final evento in eventos) {
      final inicio = _normalizar(evento.fechaInicio);
      final fin = evento.fechaFin == null
          ? inicio
          : _normalizar(evento.fechaFin!);
      final finAjustado = fin.isBefore(inicio) ? inicio : fin;
      final diferencia = finAjustado.difference(inicio).inDays;
      final limite = diferencia > 366 ? 366 : diferencia;

      for (var i = 0; i <= limite; i++) {
        final dia = DateTime(inicio.year, inicio.month, inicio.day + i);
        mapa.putIfAbsent(dia, () => <Evento>[]).add(evento);
      }
    }

    return mapa;
  }
}
