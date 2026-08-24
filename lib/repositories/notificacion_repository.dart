import '../data/database_helper.dart';
import '../models/notificacion.dart';

class NotificacionRepository {
  final DatabaseHelper _dbHelper =
      DatabaseHelper.instancia;

  // =========================================================
  // CREAR
  // =========================================================

  Future<int> crear(
      Notificacion notificacion,
      ) async {
    final db =
    await _dbHelper.database;

    return db.insert(
      'notificaciones',
      notificacion.toMap(),
    );
  }

  // =========================================================
  // OBTENER POR TAREA
  // =========================================================

  Future<Notificacion?> obtenerPorTarea(
      int idTarea,
      ) async {
    final db =
    await _dbHelper.database;

    final filas =
    await db.query(
      'notificaciones',
      where: 'idTarea = ?',
      whereArgs: [
        idTarea,
      ],
      limit: 1,
    );

    if (filas.isEmpty) {
      return null;
    }

    return Notificacion.fromMap(
      filas.first,
    );
  }

  // =========================================================
  // OBTENER POR TAREA Y TIPO
  // =========================================================

  Future<Notificacion?>
  obtenerPorTareaYTipo({
    required int idTarea,
    required String tipo,
  }) async {
    final db =
    await _dbHelper.database;

    final filas =
    await db.query(
      'notificaciones',
      where:
      'idTarea = ? AND tipo = ?',
      whereArgs: [
        idTarea,
        tipo,
      ],
      limit: 1,
    );

    if (filas.isEmpty) {
      return null;
    }

    return Notificacion.fromMap(
      filas.first,
    );
  }

  // =========================================================
  // SABER SI YA EXISTE UNA NOTIFICACIÓN
  // =========================================================

  Future<bool> existePorTareaYTipo({
    required int idTarea,
    required String tipo,
  }) async {
    final db =
    await _dbHelper.database;

    final resultado =
    await db.rawQuery(
      '''
      SELECT COUNT(*) AS cantidad
      FROM notificaciones
      WHERE idTarea = ?
        AND tipo = ?
      ''',
      [
        idTarea,
        tipo,
      ],
    );

    final cantidad =
        resultado.first[
        'cantidad'
        ] as int? ??
            0;

    return cantidad > 0;
  }

  // =========================================================
  // ELIMINAR POR TAREA
  // =========================================================

  Future<int> eliminarPorTarea(
      int idTarea,
      ) async {
    final db =
    await _dbHelper.database;

    return db.delete(
      'notificaciones',
      where: 'idTarea = ?',
      whereArgs: [
        idTarea,
      ],
    );
  }

  // =========================================================
  // ELIMINAR SOLO UN TIPO
  // =========================================================

  Future<int> eliminarPorTareaYTipo({
    required int idTarea,
    required String tipo,
  }) async {
    final db =
    await _dbHelper.database;

    return db.delete(
      'notificaciones',
      where:
      'idTarea = ? AND tipo = ?',
      whereArgs: [
        idTarea,
        tipo,
      ],
    );
  }

  // =========================================================
  // DESACTIVAR
  // =========================================================

  Future<int> desactivar({
    required int idTarea,
    required String tipo,
  }) async {
    final db =
    await _dbHelper.database;

    return db.update(
      'notificaciones',
      {
        'activa': 0,
      },
      where:
      'idTarea = ? AND tipo = ?',
      whereArgs: [
        idTarea,
        tipo,
      ],
    );
  }
}