import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';

import '../data/database_helper.dart';
import '../models/usuario.dart';

class UsuarioRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instancia;

  String _generarSal() {
    final random = Random.secure();
    final valores = List<int>.generate(
      16,
          (_) => random.nextInt(256),
    );

    return base64UrlEncode(valores);
  }

  String _hashContrasena(
      String contrasenaPlano,
      String sal,
      ) {
    final bytes = utf8.encode(
      '$sal$contrasenaPlano',
    );

    return sha256.convert(bytes).toString();
  }

  String _normalizarRespuesta(String respuesta) {
    return respuesta.trim().toLowerCase();
  }

  /// Registra un nuevo usuario.
  Future<int> registrar(Usuario usuario) async {
    final db = await _dbHelper.database;

    final sal = _generarSal();
    final hash = _hashContrasena(
      usuario.contrasena,
      sal,
    );

    try {
      return await db.insert(
        'usuarios',
        {
          'nombre': usuario.nombre,
          'email': usuario.email,
          'contrasena': '$sal:$hash',
          'fechaCreacion': usuario.fechaCreacion,
          'notificacionesActivas':
          usuario.notificacionesActivas ? 1 : 0,
        },
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw Exception(
          'Ya existe una cuenta registrada con ese correo.',
        );
      }

      rethrow;
    }
  }

  /// Valida las credenciales del usuario.
  Future<Usuario?> iniciarSesion(
      String email,
      String contrasenaPlano,
      ) async {
    final db = await _dbHelper.database;

    final resultados = await db.query(
      'usuarios',
      where: 'email = ?',
      whereArgs: [
        email.trim().toLowerCase(),
      ],
      limit: 1,
    );

    if (resultados.isEmpty) {
      return null;
    }

    final fila = resultados.first;

    final valorGuardado =
    fila['contrasena'] as String;

    final partes = valorGuardado.split(':');

    if (partes.length != 2) {
      return null;
    }

    final sal = partes[0];
    final hashGuardado = partes[1];

    final hashIngresado = _hashContrasena(
      contrasenaPlano,
      sal,
    );

    if (hashIngresado != hashGuardado) {
      return null;
    }

    return Usuario.fromMap(fila);
  }

  Future<bool> existeEmail(String email) async {
    final db = await _dbHelper.database;

    final resultados = await db.query(
      'usuarios',
      where: 'email = ?',
      whereArgs: [
        email.trim().toLowerCase(),
      ],
      limit: 1,
    );

    return resultados.isNotEmpty;
  }

  Future<Usuario?> obtenerPorId(int id) async {
    final db = await _dbHelper.database;

    final resultados = await db.query(
      'usuarios',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (resultados.isEmpty) {
      return null;
    }

    return Usuario.fromMap(
      resultados.first,
    );
  }

  // =========================================================
  // PREGUNTA DE SEGURIDAD
  // =========================================================

  Future<void> guardarPreguntaSeguridad({
    required int idUsuario,
    required String pregunta,
    required String respuesta,
  }) async {
    final db = await _dbHelper.database;

    if (pregunta.trim().isEmpty) {
      throw Exception(
        'Selecciona una pregunta de seguridad.',
      );
    }

    if (respuesta.trim().isEmpty) {
      throw Exception(
        'La respuesta de seguridad no puede estar vacía.',
      );
    }

    await db.update(
      'usuarios',
      {
        'preguntaSeguridad':
        pregunta.trim(),
        'respuestaSeguridad':
        _normalizarRespuesta(respuesta),
      },
      where: 'id = ?',
      whereArgs: [idUsuario],
    );
  }

  /// Devuelve la pregunta de seguridad asociada al correo.
  Future<String?> obtenerPreguntaSeguridad(
      String email,
      ) async {
    final db = await _dbHelper.database;

    final resultados = await db.query(
      'usuarios',
      columns: [
        'preguntaSeguridad',
      ],
      where: 'email = ?',
      whereArgs: [
        email.trim().toLowerCase(),
      ],
      limit: 1,
    );

    if (resultados.isEmpty) {
      return null;
    }

    return resultados.first[
    'preguntaSeguridad'] as String?;
  }

  /// Comprueba si la respuesta es correcta.
  Future<bool> validarRespuestaSeguridad({
    required String email,
    required String respuesta,
  }) async {
    final db = await _dbHelper.database;

    final resultados = await db.query(
      'usuarios',
      columns: [
        'respuestaSeguridad',
      ],
      where: 'email = ?',
      whereArgs: [
        email.trim().toLowerCase(),
      ],
      limit: 1,
    );

    if (resultados.isEmpty) {
      return false;
    }

    final respuestaGuardada =
    resultados.first[
    'respuestaSeguridad'] as String?;

    if (respuestaGuardada == null ||
        respuestaGuardada.isEmpty) {
      return false;
    }

    return respuestaGuardada ==
        _normalizarRespuesta(respuesta);
  }

  // =========================================================
  // RESTABLECER CONTRASEÑA
  // =========================================================

  Future<bool> restablecerContrasena({
    required String email,
    required String respuestaSeguridad,
    required String nuevaContrasena,
  }) async {
    if (nuevaContrasena.length < 6) {
      throw Exception(
        'La nueva contraseña debe tener al menos 6 caracteres.',
      );
    }

    final respuestaValida =
    await validarRespuestaSeguridad(
      email: email,
      respuesta: respuestaSeguridad,
    );

    if (!respuestaValida) {
      return false;
    }

    final db = await _dbHelper.database;

    final salNueva = _generarSal();

    final hashNuevo = _hashContrasena(
      nuevaContrasena,
      salNueva,
    );

    final filasActualizadas =
    await db.update(
      'usuarios',
      {
        'contrasena':
        '$salNueva:$hashNuevo',
      },
      where: 'email = ?',
      whereArgs: [
        email.trim().toLowerCase(),
      ],
    );

    return filasActualizadas > 0;
  }

  /// HU-07: interruptor global de notificaciones.
  Future<void> alternarNotificaciones(
      int idUsuario,
      bool activas,
      ) async {
    final db = await _dbHelper.database;

    await db.update(
      'usuarios',
      {
        'notificacionesActivas':
        activas ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [idUsuario],
    );
  }
}
