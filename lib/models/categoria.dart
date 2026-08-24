class Categoria {
  final int? id;
  final String nombre;
  final String color;
  final int idUsuario;

  Categoria({
    this.id,
    required this.nombre,
    required this.color,
    required this.idUsuario,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'color': color,
      'idUsuario': idUsuario,
    };
  }

  factory Categoria.fromMap(Map<String, dynamic> map) {
    return Categoria(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      color: map['color'] as String,
      idUsuario: map['idUsuario'] as int,
    );
  }
}
