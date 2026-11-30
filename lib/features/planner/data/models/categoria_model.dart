import 'package:gestor_agenda/core/errors/exceptions.dart';
import 'package:gestor_agenda/features/planner/domain/entities/categoria.dart';

/// Modelo de datos para serializar y deserializar [Categoria] desde JSON.
class CategoriaModel extends Categoria {
  const CategoriaModel({
    required super.id,
    required super.nombre,
    required super.colorHex,
  });

  factory CategoriaModel.fromEntity(Categoria categoria) {
    if (categoria is CategoriaModel) return categoria;
    return CategoriaModel(
      id: categoria.id,
      nombre: categoria.nombre,
      colorHex: categoria.colorHex,
    );
  }

  /// Acepta tanto `color` (alias usado en la API) como `color_hex`.
  factory CategoriaModel.fromJson(Map<String, dynamic> json) {
    final id = _parseInt(json['id'], 'id');
    final nombre = _parseString(json['nombre'], 'nombre');
    final rawColor = json['color'] ?? json['color_hex'];
    final colorHex = _parseString(rawColor, 'color');

    return CategoriaModel(
      id: id,
      nombre: nombre,
      colorHex: colorHex,
    );
  }

  Categoria toEntity() => Categoria(
    id: id,
    nombre: nombre,
    colorHex: colorHex,
  );

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'nombre': nombre,
      'color': colorHex,
    };
  }

  static int _parseInt(Object? value, String field) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw ValidationException('Campo "$field" inválido en CategoriaModel.');
  }

  static String _parseString(Object? value, String field) {
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
    throw ValidationException('Campo "$field" inválido en CategoriaModel.');
  }
}
