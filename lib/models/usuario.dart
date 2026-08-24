class Usuario {
  final int? id;
  final String nombre;
  final String email;
  final String contrasena;
  final String fechaCreacion;
  final bool notificacionesActivas;

  Usuario({
    this.id,
    required this.nombre,
    required this.email,
    required this.contrasena,
    required this.fechaCreacion,
    this.notificacionesActivas = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'email': email,
      'contrasena': contrasena,
      'fechaCreacion': fechaCreacion,
      'notificacionesActivas': notificacionesActivas ? 1 : 0,
    };
  }

  factory Usuario.fromMap(Map<String, dynamic> map) {
    return Usuario(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      email: map['email'] as String,
      contrasena: map['contrasena'] as String,
      fechaCreacion: map['fechaCreacion'] as String,
      notificacionesActivas: (map['notificacionesActivas'] as int? ?? 1) == 1,
    );
  }
}
