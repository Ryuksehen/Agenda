import 'package:intl/intl.dart';

final DateFormat _formatoFecha = DateFormat('dd/MM/yyyy');
final DateFormat _formatoHora = DateFormat('HH:mm');

/// Formatea una fecha con patrón numérico `dd/MM/yyyy` sin depender de locale.
String formatearFecha(DateTime fecha) => _formatoFecha.format(fecha);

/// Formatea una hora en formato de 24 horas (`HH:mm`).
String formatearHora(DateTime fecha) => _formatoHora.format(fecha);

/// Formatea fecha y hora como `dd/MM/yyyy · HH:mm`.
String formatearFechaHora(DateTime fecha) {
  return '${formatearFecha(fecha)} · ${formatearHora(fecha)}';
}

/// Formatea un rango entre [inicio] y una fecha [fin] opcional.
///
/// Cuando [fin] es nula, o coincide en día y hora (`HH:mm`) con [inicio],
/// muestra únicamente la fecha y hora de inicio. Si ocurren el mismo día con
/// distinta hora, muestra `dd/MM/yyyy · HH:mm - HH:mm`; si abarcan distintos
/// días, muestra ambas fechas con su hora.
String formatearRangoFechas(DateTime inicio, DateTime? fin) {
  if (fin == null) {
    return formatearFechaHora(inicio);
  }

  final mismoDia =
      inicio.year == fin.year &&
      inicio.month == fin.month &&
      inicio.day == fin.day;

  if (mismoDia) {
    final horaInicio = formatearHora(inicio);
    final horaFin = formatearHora(fin);
    if (horaInicio == horaFin) {
      return formatearFechaHora(inicio);
    }
    return '${formatearFecha(inicio)} · $horaInicio - $horaFin';
  }

  return '${formatearFechaHora(inicio)} - ${formatearFechaHora(fin)}';
}
