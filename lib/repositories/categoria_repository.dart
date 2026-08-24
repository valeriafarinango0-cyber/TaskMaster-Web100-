import 'package:sqflite/sqflite.dart';

import '../data/database_helper.dart';
import '../models/categoria.dart';

class CategoriaRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instancia;

  Future<int> crear(Categoria categoria) async {
    final db = await _dbHelper.database;
    return db.insert('categorias', categoria.toMap());
  }

  Future<int> actualizar(Categoria categoria) async {
    final db = await _dbHelper.database;
    return db.update(
      'categorias',
      categoria.toMap(),
      where: 'id = ?',
      whereArgs: [categoria.id],
    );
  }

  /// Elimina la categoría. Las tareas asociadas no se borran: por el
  /// ON DELETE SET NULL del esquema, solo pierden la referencia (idCategoria
  /// queda null). La confirmación de HU-03 la decide el ViewModel usando
  /// [contarTareasActivas], no este repository.
  Future<int> eliminar(int id) async {
    final db = await _dbHelper.database;
    return db.delete('categorias', where: 'id = ?', whereArgs: [id]);
  }

  Future<Categoria?> obtenerPorId(int id) async {
    final db = await _dbHelper.database;
    final filas = await db.query(
      'categorias',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (filas.isEmpty) return null;
    return Categoria.fromMap(filas.first);
  }

  Future<List<Categoria>> obtenerPorUsuario(int idUsuario) async {
    final db = await _dbHelper.database;
    final filas = await db.query(
      'categorias',
      where: 'idUsuario = ?',
      whereArgs: [idUsuario],
      orderBy: 'nombre',
    );
    return filas.map(Categoria.fromMap).toList();
  }

  /// Cantidad de tareas pendientes que dependen de esta categoría (HU-03).
  Future<int> contarTareasActivas(int idCategoria) async {
    final db = await _dbHelper.database;
    final resultado = await db.rawQuery(
      "SELECT COUNT(*) AS total FROM tareas WHERE idCategoria = ? AND estado = 'Pendiente'",
      [idCategoria],
    );
    return Sqflite.firstIntValue(resultado) ?? 0;
  }
}
