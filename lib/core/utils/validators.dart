/// Longitud máxima permitida para `eventos.titulo` en `database/schema.sql`
/// y `validarEvento`.
const int maxLongitudTitulo = 150;

/// Valida que un campo de texto no sea nulo ni contenga solo espacios.
///
/// Devuelve un mensaje legible para `TextFormField.validator` o `null` si es
/// válido.
String? validarRequerido(
  String? valor, {
  String? campo,
  String? mensaje,
}) {
  if (valor == null || valor.trim().isEmpty) {
    if (mensaje != null) {
      return mensaje;
    }
    if (campo != null && campo.trim().isNotEmpty) {
      return 'El campo ${campo.trim()} es obligatorio.';
    }
    return 'Este campo es obligatorio.';
  }
  return null;
}

/// Valida el título de un evento en formularios.
///
/// Refleja exactamente las reglas de `validarEvento` y `VARCHAR(150)`:
/// rechaza valores vacíos o solo con espacios, y valida el límite de 150
/// caracteres sobre el texto crudo (sin recortar espacios).
String? validarTitulo(String? valor) {
  if (valor == null || valor.trim().isEmpty) {
    return 'El título es obligatorio.';
  }
  if (valor.length > maxLongitudTitulo) {
    return 'El título no puede superar los $maxLongitudTitulo caracteres.';
  }
  return null;
}

/// Valida que una fecha obligatoria haya sido seleccionada.
String? validarFechaRequerida(
  DateTime? fecha, {
  String? campo,
  String? mensaje,
}) {
  if (fecha == null) {
    if (mensaje != null) {
      return mensaje;
    }
    if (campo != null && campo.trim().isNotEmpty) {
      return 'Selecciona ${campo.trim()}.';
    }
    return 'La fecha es obligatoria.';
  }
  return null;
}

/// Valida el rango entre [inicio] y [fin].
///
/// [inicio] es obligatorio. [fin] puede ser nula (permitido por el esquema
/// `fecha_fin TIMESTAMP` nullable), pero si se informa no puede ser anterior
/// a [inicio].
String? validarRangoFechas(DateTime? inicio, DateTime? fin) {
  if (inicio == null) {
    return 'La fecha de inicio es obligatoria.';
  }
  if (fin != null && fin.isBefore(inicio)) {
    return 'La fecha de fin no puede ser anterior a la fecha de inicio.';
  }
  return null;
}
