enum Prioridad {
  alta,
  media,
  baja,
}

enum EstadoTarea {
  pendiente,
  completada,
}

enum TipoRepeticion {
  ninguna,
  diaria,
  semanal,
  mensual,
}

// ==============================
// PRIORIDAD
// ==============================

extension PrioridadTexto on Prioridad {
  String get valor {
    switch (this) {
      case Prioridad.alta:
        return 'Alta';

      case Prioridad.media:
        return 'Media';

      case Prioridad.baja:
        return 'Baja';
    }
  }

  static Prioridad desde(String valor) {
    return Prioridad.values.firstWhere(
          (p) => p.valor == valor,
      orElse: () => Prioridad.media,
    );
  }
}

// ==============================
// ESTADO DE LA TAREA
// ==============================

extension EstadoTareaTexto on EstadoTarea {
  String get valor {
    switch (this) {
      case EstadoTarea.pendiente:
        return 'Pendiente';

      case EstadoTarea.completada:
        return 'Completada';
    }
  }

  static EstadoTarea desde(String valor) {
    return EstadoTarea.values.firstWhere(
          (e) => e.valor == valor,
      orElse: () => EstadoTarea.pendiente,
    );
  }
}

// ==============================
// REPETICIÓN
// ==============================

extension TipoRepeticionTexto on TipoRepeticion {
  String get valor {
    switch (this) {
      case TipoRepeticion.ninguna:
        return 'Ninguna';

      case TipoRepeticion.diaria:
        return 'Diaria';

      case TipoRepeticion.semanal:
        return 'Semanal';

      case TipoRepeticion.mensual:
        return 'Mensual';
    }
  }

  static TipoRepeticion desde(String valor) {
    return TipoRepeticion.values.firstWhere(
          (tipo) => tipo.valor == valor,
      orElse: () => TipoRepeticion.ninguna,
    );
  }
}

// ==============================
// MODELO TAREA
// ==============================

class Tarea {
  final int? id;

  final String titulo;

  final String? descripcion;

  // ==============================
  // FECHA DE INICIO GENERAL
  // ==============================
  //
  // Aplica tanto a tareas normales
  // como a tareas cíclicas.
  //
  final String? fechaInicio;

  // ==============================
  // FECHA LÍMITE
  // ==============================
  //
  // Solo la usa una tarea normal.
  //
  // Tarea normal:
  // fechaLimite != null
  //
  // Tarea cíclica:
  // fechaLimite == null
  //
  final String? fechaLimite;

  final Prioridad prioridad;

  final EstadoTarea estado;

  final int idUsuario;

  final int? idCategoria;

  // ==============================
  // REPETICIÓN
  // ==============================

  final TipoRepeticion repeticion;

  // Inicio específico del ciclo.
  // Solo para tareas cíclicas.
  final String? fechaInicioRepeticion;

  // Fecha final del ciclo.
  // Solo para tareas cíclicas.
  final String? repetirHasta;

  // ==============================
  // RETROALIMENTACIÓN
  // ==============================

  final String? retroalimentacion;

  Tarea({
    this.id,
    required this.titulo,
    this.descripcion,
    this.fechaInicio,
    this.fechaLimite,
    required this.prioridad,
    this.estado = EstadoTarea.pendiente,
    required this.idUsuario,
    this.idCategoria,
    this.repeticion = TipoRepeticion.ninguna,
    this.fechaInicioRepeticion,
    this.repetirHasta,
    this.retroalimentacion,
  });

  // ==============================
  // TAREA -> SQLITE
  // ==============================

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descripcion': descripcion,

      'fechaInicio':
      fechaInicio,

      'fechaLimite':
      fechaLimite,

      'prioridad':
      prioridad.valor,

      'estado':
      estado.valor,

      'repeticion':
      repeticion.valor,

      'fechaInicioRepeticion':
      fechaInicioRepeticion,

      'repetirHasta':
      repetirHasta,

      'retroalimentacion':
      retroalimentacion,

      'idUsuario':
      idUsuario,

      'idCategoria':
      idCategoria,
    };
  }

  // ==============================
  // SQLITE -> TAREA
  // ==============================

  factory Tarea.fromMap(
      Map<String, dynamic> map,
      ) {
    return Tarea(
      id:
      map['id'] as int?,

      titulo:
      map['titulo'] as String,

      descripcion:
      map['descripcion'] as String?,

      fechaInicio:
      map['fechaInicio'] as String?,

      fechaLimite:
      map['fechaLimite'] as String?,

      prioridad:
      PrioridadTexto.desde(
        map['prioridad'] as String,
      ),

      estado:
      EstadoTareaTexto.desde(
        map['estado'] as String,
      ),

      idUsuario:
      map['idUsuario'] as int,

      idCategoria:
      map['idCategoria'] as int?,

      repeticion:
      TipoRepeticionTexto.desde(
        map['repeticion'] as String? ??
            'Ninguna',
      ),

      fechaInicioRepeticion:
      map['fechaInicioRepeticion']
      as String?,

      repetirHasta:
      map['repetirHasta']
      as String?,

      retroalimentacion:
      map['retroalimentacion']
      as String?,
    );
  }

  // ==============================
  // COPY WITH
  // ==============================

  Tarea copyWith({
    int? id,
    String? titulo,
    String? descripcion,

    String? fechaInicio,
    bool limpiarFechaInicio = false,

    String? fechaLimite,
    bool limpiarFechaLimite = false,

    Prioridad? prioridad,

    EstadoTarea? estado,

    int? idUsuario,

    int? idCategoria,

    TipoRepeticion? repeticion,

    String? fechaInicioRepeticion,
    bool limpiarFechaInicioRepeticion = false,

    String? repetirHasta,
    bool limpiarRepetirHasta = false,

    String? retroalimentacion,
    bool limpiarRetroalimentacion = false,
  }) {
    return Tarea(
      id:
      id ?? this.id,

      titulo:
      titulo ?? this.titulo,

      descripcion:
      descripcion ?? this.descripcion,

      fechaInicio:
      limpiarFechaInicio
          ? null
          : fechaInicio ??
          this.fechaInicio,

      fechaLimite:
      limpiarFechaLimite
          ? null
          : fechaLimite ??
          this.fechaLimite,

      prioridad:
      prioridad ??
          this.prioridad,

      estado:
      estado ??
          this.estado,

      idUsuario:
      idUsuario ??
          this.idUsuario,

      idCategoria:
      idCategoria ??
          this.idCategoria,

      repeticion:
      repeticion ??
          this.repeticion,

      fechaInicioRepeticion:
      limpiarFechaInicioRepeticion
          ? null
          : fechaInicioRepeticion ??
          this.fechaInicioRepeticion,

      repetirHasta:
      limpiarRepetirHasta
          ? null
          : repetirHasta ??
          this.repetirHasta,

      retroalimentacion:
      limpiarRetroalimentacion
          ? null
          : retroalimentacion ??
          this.retroalimentacion,
    );
  }

  // ==============================
  // AYUDAS
  // ==============================

  bool get esCiclica {
    return repeticion !=
        TipoRepeticion.ninguna;
  }

  bool get esNormal {
    return repeticion ==
        TipoRepeticion.ninguna;
  }

  bool get tieneFechaInicio {
    return fechaInicio != null &&
        fechaInicio!
            .trim()
            .isNotEmpty;
  }

  bool get tieneFechaLimite {
    return fechaLimite != null &&
        fechaLimite!
            .trim()
            .isNotEmpty;
  }

  bool get tienePeriodoNormal {
    return esNormal &&
        tieneFechaInicio &&
        tieneFechaLimite;
  }

  bool get tienePeriodoRepeticion {
    return esCiclica &&
        fechaInicioRepeticion != null &&
        fechaInicioRepeticion!
            .trim()
            .isNotEmpty &&
        repetirHasta != null &&
        repetirHasta!
            .trim()
            .isNotEmpty;
  }

  bool get tienePeriodoCompleto {
    if (esNormal) {
      return tienePeriodoNormal;
    }

    return tieneFechaInicio &&
        tienePeriodoRepeticion;
  }
}