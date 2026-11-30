/// Categoría a la que puede pertenecer un evento.
///
/// `colorHex` llega en formato `#RRGGBB`, igual que en la tabla
/// `categorias` de Neon.
class Categoria {
  final int id;
  final String nombre;
  final String colorHex;

  const Categoria({
    required this.id,
    required this.nombre,
    required this.colorHex,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Categoria &&
          id == other.id &&
          nombre == other.nombre &&
          colorHex == other.colorHex;

  @override
  int get hashCode => Object.hash(id, nombre, colorHex);

  @override
  String toString() => 'Categoria(id: $id, nombre: $nombre)';
}
