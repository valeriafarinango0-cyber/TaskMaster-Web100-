import '../data/database_helper.dart';
import '../models/tarea.dart';

class TareaRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instancia;

  Future<int> crear(Tarea tarea) async {
    final db = await _dbHelper.database;

    final datos = tarea.toMap();

    // Aseguramos que una tarea nueva nunca nazca eliminada.
    datos['eliminada'] = 0;

    return db.insert(
      'tareas',
      datos,
    );
  }

  Future<int> actualizar(Tarea tarea) async {
    final db = await _dbHelper.database;

    final datos = tarea.toMap();

    // No modificamos el estado de papelera
    // al editar una tarea normal.
    datos.remove('eliminada');

    return db.update(
      'tareas',
      datos,
      where: 'id = ?',
      whereArgs: [tarea.id],
    );
  }

  // =========================================
  // RETROALIMENTACIÓN
  // =========================================
  Future<int> guardarRetroalimentacion({
    required int idTarea,
    required String retroalimentacion,
  }) async {
    final db = await _dbHelper.database;

    return db.update(
      'tareas',
      {
        'retroalimentacion':
        retroalimentacion.trim(),
      },
      where: 'id = ?',
      whereArgs: [idTarea],
    );
  }

  // =========================================
  // PAPELERA
  // =========================================

  // "Eliminar" ya no borra físicamente.
  // Solo marca la tarea como eliminada.
  Future<int> eliminar(int id) async {
    final db = await _dbHelper.database;

    return db.update(
      'tareas',
      {
        'eliminada': 1,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> restaurar(int id) async {
    final db = await _dbHelper.database;

    return db.update(
      'tareas',
      {
        'eliminada': 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> eliminarDefinitivamente(
      int id,
      ) async {
    final db = await _dbHelper.database;

    return db.delete(
      'tareas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =========================================
  // OBTENER POR ID
  // =========================================

  Future<Tarea?> obtenerPorId(
      int id,
      ) async {
    final db = await _dbHelper.database;

    final filas = await db.query(
      'tareas',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (filas.isEmpty) {
      return null;
    }

    return Tarea.fromMap(
      filas.first,
    );
  }

  // =========================================
  // TAREAS ACTIVAS
  // =========================================

  Future<List<Tarea>> obtenerPorUsuario(
      int idUsuario,
      ) async {
    final db = await _dbHelper.database;

    final filas = await db.query(
      'tareas',
      where:
      'idUsuario = ? AND eliminada = 0',
      whereArgs: [idUsuario],
      orderBy: 'fechaLimite',
    );

    return filas
        .map(Tarea.fromMap)
        .toList();
  }

  // =========================================
  // PAPELERA
  // =========================================

  Future<List<Tarea>> obtenerPapelera(
      int idUsuario,
      ) async {
    final db = await _dbHelper.database;

    final filas = await db.query(
      'tareas',
      where:
      'idUsuario = ? AND eliminada = 1',
      whereArgs: [idUsuario],
      orderBy: 'fechaLimite',
    );

    return filas
        .map(Tarea.fromMap)
        .toList();
  }

  // =========================================
  // BÚSQUEDA Y FILTROS
  // =========================================

  /// HU-06: búsqueda por texto combinada con filtros.
  /// Las tareas de la papelera NO aparecen
  /// en el listado normal.
  Future<List<Tarea>> buscarYFiltrar({
    required int idUsuario,
    String? texto,
    int? idCategoria,
    Prioridad? prioridad,
    EstadoTarea? estado,
  }) async {
    final db = await _dbHelper.database;

    final condiciones = <String>[
      'idUsuario = ?',
      'eliminada = 0',
    ];

    final argumentos = <Object?>[
      idUsuario,
    ];

    if (texto != null &&
        texto.trim().isNotEmpty) {
      condiciones.add(
        '(titulo LIKE ? OR descripcion LIKE ?)',
      );

      final patron =
          '%${texto.trim()}%';

      argumentos.addAll([
        patron,
        patron,
      ]);
    }

    if (idCategoria != null) {
      condiciones.add(
        'idCategoria = ?',
      );

      argumentos.add(
        idCategoria,
      );
    }

    if (prioridad != null) {
      condiciones.add(
        'prioridad = ?',
      );

      argumentos.add(
        prioridad.valor,
      );
    }

    if (estado != null) {
      condiciones.add(
        'estado = ?',
      );

      argumentos.add(
        estado.valor,
      );
    }

    final filas = await db.query(
      'tareas',
      where:
      condiciones.join(' AND '),
      whereArgs: argumentos,
      orderBy: 'fechaLimite',
    );

    return filas
        .map(Tarea.fromMap)
        .toList();
  }
}