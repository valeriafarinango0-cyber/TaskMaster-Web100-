class Notificacion {
  final int? id;

  final int idTarea;

  final String fechaProgramada;

  final bool activa;

  // Puede ser:
  // recordatorio
  // atrasada
  final String tipo;

  Notificacion({
    this.id,
    required this.idTarea,
    required this.fechaProgramada,
    this.activa = true,
    this.tipo = 'recordatorio',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'idTarea': idTarea,
      'fechaProgramada': fechaProgramada,
      'activa': activa ? 1 : 0,
      'tipo': tipo,
    };
  }

  factory Notificacion.fromMap(
      Map<String, dynamic> map,
      ) {
    return Notificacion(
      id: map['id'] as int?,
      idTarea: map['idTarea'] as int,
      fechaProgramada:
      map['fechaProgramada'] as String,
      activa:
      (map['activa'] as int) == 1,

      // Compatibilidad con registros antiguos.
      tipo:
      map['tipo'] as String? ??
          'recordatorio',
    );
  }
}