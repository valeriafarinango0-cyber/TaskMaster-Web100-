import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._interno();

  static final DatabaseHelper instancia =
  DatabaseHelper._interno();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) {
      return _db!;
    }

    _db = await _initDB();

    return _db!;
  }

  // =========================================================
  // INICIALIZAR BASE DE DATOS
  // =========================================================

  Future<Database> _initDB() async {
    // En web la base queda persistida en IndexedDB.
    // En móvil se conserva la ruta nativa de Sqflite.
    final String ruta;
    if (kIsWeb) {
      ruta = 'taskmaster_web.db';
    } else {
      final rutaBD = await getDatabasesPath();
      ruta = join(rutaBD, 'taskmaster.db');
    }

    return openDatabase(
      ruta,

      // =========================================
      // VERSIÓN ACTUAL
      // =========================================
      version: 11,

      onConfigure:
      _onConfigure,

      onCreate:
      _onCreate,

      onUpgrade:
      _onUpgrade,
    );
  }

  // =========================================================
  // CONFIGURACIÓN
  // =========================================================

  Future<void> _onConfigure(
      Database db,
      ) async {
    await db.execute(
      'PRAGMA foreign_keys = ON',
    );
  }

  // =========================================================
  // CREAR BASE DE DATOS DESDE CERO
  // =========================================================

  Future<void> _onCreate(
      Database db,
      int version,
      ) async {
    // =======================================================
    // USUARIOS
    // =======================================================

    await db.execute('''
      CREATE TABLE usuarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,

        nombre TEXT NOT NULL,

        email TEXT NOT NULL UNIQUE,

        contrasena TEXT NOT NULL,

        fechaCreacion TEXT NOT NULL,

        notificacionesActivas
          INTEGER NOT NULL DEFAULT 1,

        preguntaSeguridad TEXT,

        respuestaSeguridad TEXT
      )
    ''');

    // =======================================================
    // CATEGORÍAS
    // =======================================================

    await db.execute('''
      CREATE TABLE categorias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,

        nombre TEXT NOT NULL,

        color TEXT NOT NULL,

        idUsuario INTEGER NOT NULL,

        FOREIGN KEY (idUsuario)
          REFERENCES usuarios (id)
          ON DELETE CASCADE
      )
    ''');

    // =======================================================
    // TAREAS
    // =======================================================

    await db.execute('''
      CREATE TABLE tareas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,

        titulo TEXT NOT NULL,

        descripcion TEXT,

        -- ==================================================
        -- FECHA DE INICIO GENERAL
        -- ==================================================

        fechaInicio TEXT,

        -- ==================================================
        -- TAREA NORMAL
        -- ==================================================
        --
        -- Las tareas normales usan fechaLimite.
        -- Las tareas cíclicas guardan NULL.
        -- ==================================================

        fechaLimite TEXT,

        -- ==================================================
        -- PRIORIDAD
        -- ==================================================

        prioridad TEXT NOT NULL
          CHECK (
            prioridad IN (
              'Alta',
              'Media',
              'Baja'
            )
          ),

        -- ==================================================
        -- ESTADO
        -- ==================================================

        estado TEXT NOT NULL
          DEFAULT 'Pendiente'
          CHECK (
            estado IN (
              'Pendiente',
              'Completada'
            )
          ),

        eliminada INTEGER
          NOT NULL DEFAULT 0,

        -- ==================================================
        -- REPETICIÓN
        -- ==================================================

        repeticion TEXT NOT NULL
          DEFAULT 'Ninguna'
          CHECK (
            repeticion IN (
              'Ninguna',
              'Diaria',
              'Semanal',
              'Mensual'
            )
          ),

        -- ==================================================
        -- TAREA CÍCLICA
        -- ==================================================

        fechaInicioRepeticion TEXT,

        repetirHasta TEXT,

        -- ==================================================
        -- RETROALIMENTACIÓN
        -- ==================================================

        retroalimentacion TEXT,

        -- ==================================================
        -- RELACIONES
        -- ==================================================

        idUsuario INTEGER NOT NULL,

        idCategoria INTEGER,

        FOREIGN KEY (idUsuario)
          REFERENCES usuarios (id)
          ON DELETE CASCADE,

        FOREIGN KEY (idCategoria)
          REFERENCES categorias (id)
          ON DELETE SET NULL
      )
    ''');

    // =======================================================
    // NOTIFICACIONES
    // =======================================================

    await db.execute('''
      CREATE TABLE notificaciones (
        id INTEGER PRIMARY KEY AUTOINCREMENT,

        idTarea INTEGER NOT NULL,

        fechaProgramada TEXT NOT NULL,

        activa INTEGER NOT NULL DEFAULT 1,

        tipo TEXT NOT NULL
          DEFAULT 'recordatorio'
          CHECK (
            tipo IN (
              'recordatorio',
              'atrasada'
            )
          ),

        FOREIGN KEY (idTarea)
          REFERENCES tareas (id)
          ON DELETE CASCADE
      )
    ''');
  }

  // =========================================================
  // ACTUALIZACIONES
  // =========================================================

  Future<void> _onUpgrade(
      Database db,
      int versionAnterior,
      int versionNueva,
      ) async {
    // =======================================================
    // VERSIÓN 1 -> 2
    // =======================================================

    if (versionAnterior < 2) {
      await db.execute(
        "ALTER TABLE usuarios "
            "ADD COLUMN notificacionesActivas "
            "INTEGER NOT NULL DEFAULT 1",
      );
    }

    // =======================================================
    // VERSIÓN 2 -> 3
    // =======================================================

    if (versionAnterior < 3) {
      await db.execute(
        "ALTER TABLE tareas "
            "ADD COLUMN eliminada "
            "INTEGER NOT NULL DEFAULT 0",
      );
    }

    // =======================================================
    // VERSIÓN 3 -> 4
    // =======================================================

    if (versionAnterior < 4) {
      await db.execute(
        "ALTER TABLE tareas "
            "ADD COLUMN repeticion "
            "TEXT NOT NULL DEFAULT 'Ninguna'",
      );

      await db.execute(
        "ALTER TABLE tareas "
            "ADD COLUMN repetirHasta TEXT",
      );
    }

    // =======================================================
    // VERSIÓN 4 -> 5
    // =======================================================

    if (versionAnterior < 5) {
      await db.execute(
        "ALTER TABLE usuarios "
            "ADD COLUMN preguntaSeguridad TEXT",
      );

      await db.execute(
        "ALTER TABLE usuarios "
            "ADD COLUMN respuestaSeguridad TEXT",
      );
    }

    // =======================================================
    // VERSIÓN 5 -> 6
    // =======================================================

    if (versionAnterior < 6) {
      final columnas =
      await db.rawQuery(
        'PRAGMA table_info(tareas)',
      );

      final existeRetroalimentacion =
      columnas.any(
            (columna) =>
        columna['name'] ==
            'retroalimentacion',
      );

      if (!existeRetroalimentacion) {
        await db.execute(
          "ALTER TABLE tareas "
              "ADD COLUMN retroalimentacion TEXT",
        );
      }
    }

    // =======================================================
    // VERSIÓN 6 -> 7
    // =======================================================

    if (versionAnterior < 7) {
      final columnas =
      await db.rawQuery(
        'PRAGMA table_info(tareas)',
      );

      final existeRetroalimentacion =
      columnas.any(
            (columna) =>
        columna['name'] ==
            'retroalimentacion',
      );

      if (!existeRetroalimentacion) {
        await db.execute(
          "ALTER TABLE tareas "
              "ADD COLUMN retroalimentacion TEXT",
        );
      }
    }

    // =======================================================
    // VERSIÓN 7 -> 8
    // =======================================================

    if (versionAnterior < 8) {
      final columnas =
      await db.rawQuery(
        'PRAGMA table_info(tareas)',
      );

      final existeFechaInicioRepeticion =
      columnas.any(
            (columna) =>
        columna['name'] ==
            'fechaInicioRepeticion',
      );

      if (!existeFechaInicioRepeticion) {
        await db.execute(
          "ALTER TABLE tareas "
              "ADD COLUMN fechaInicioRepeticion TEXT",
        );
      }
    }

    // =======================================================
    // VERSIÓN 8 -> 9
    // =======================================================
    //
    // Permitimos NULL en fechaLimite.
    //
    // Esto es necesario porque:
    //
    // TAREA NORMAL
    // -> fechaLimite
    //
    // TAREA CÍCLICA
    // -> fechaLimite = NULL
    // =======================================================

    if (versionAnterior < 9) {
      await _migrarTareasVersion9(
        db,
      );
    }

    // =======================================================
    // VERSIÓN 9 -> 10
    // =======================================================
    //
    // Agregamos fechaInicio.
    // =======================================================

    if (versionAnterior < 10) {
      await _agregarFechaInicio(
        db,
      );
    }

    // =======================================================
    // VERSIÓN 10 -> 11
    // =======================================================
    //
    // Agregamos el tipo de notificación:
    //
    // recordatorio
    // atrasada
    // =======================================================

    if (versionAnterior < 11) {
      await _agregarTipoNotificacion(
        db,
      );
    }
  }

  // =========================================================
  // MIGRACIÓN VERSIÓN 9
  // =========================================================

  Future<void> _migrarTareasVersion9(
      Database db,
      ) async {
    await db.transaction(
          (txn) async {
        // ===================================================
        // NUEVA TABLA
        // ===================================================

        await txn.execute('''
          CREATE TABLE tareas_nueva (
            id INTEGER PRIMARY KEY AUTOINCREMENT,

            titulo TEXT NOT NULL,

            descripcion TEXT,

            fechaLimite TEXT,

            prioridad TEXT NOT NULL
              CHECK (
                prioridad IN (
                  'Alta',
                  'Media',
                  'Baja'
                )
              ),

            estado TEXT NOT NULL
              DEFAULT 'Pendiente'
              CHECK (
                estado IN (
                  'Pendiente',
                  'Completada'
                )
              ),

            eliminada INTEGER
              NOT NULL DEFAULT 0,

            repeticion TEXT NOT NULL
              DEFAULT 'Ninguna'
              CHECK (
                repeticion IN (
                  'Ninguna',
                  'Diaria',
                  'Semanal',
                  'Mensual'
                )
              ),

            fechaInicioRepeticion TEXT,

            repetirHasta TEXT,

            retroalimentacion TEXT,

            idUsuario INTEGER NOT NULL,

            idCategoria INTEGER,

            FOREIGN KEY (idUsuario)
              REFERENCES usuarios (id)
              ON DELETE CASCADE,

            FOREIGN KEY (idCategoria)
              REFERENCES categorias (id)
              ON DELETE SET NULL
          )
        ''');

        // ===================================================
        // COPIAR DATOS
        // ===================================================

        await txn.execute('''
          INSERT INTO tareas_nueva (
            id,
            titulo,
            descripcion,
            fechaLimite,
            prioridad,
            estado,
            eliminada,
            repeticion,
            fechaInicioRepeticion,
            repetirHasta,
            retroalimentacion,
            idUsuario,
            idCategoria
          )

          SELECT
            id,
            titulo,
            descripcion,
            fechaLimite,
            prioridad,
            estado,
            eliminada,
            repeticion,
            fechaInicioRepeticion,
            repetirHasta,
            retroalimentacion,
            idUsuario,
            idCategoria

          FROM tareas
        ''');

        // ===================================================
        // ELIMINAR TABLA ANTERIOR
        // ===================================================

        await txn.execute(
          'DROP TABLE tareas',
        );

        // ===================================================
        // RENOMBRAR
        // ===================================================

        await txn.execute(
          'ALTER TABLE tareas_nueva '
              'RENAME TO tareas',
        );
      },
    );
  }

  // =========================================================
  // MIGRACIÓN VERSIÓN 10
  // =========================================================

  Future<void> _agregarFechaInicio(
      Database db,
      ) async {
    final columnas =
    await db.rawQuery(
      'PRAGMA table_info(tareas)',
    );

    final existeFechaInicio =
    columnas.any(
          (columna) =>
      columna['name'] ==
          'fechaInicio',
    );

    if (!existeFechaInicio) {
      await db.execute(
        "ALTER TABLE tareas "
            "ADD COLUMN fechaInicio TEXT",
      );
    }

    // =======================================================
    // TAREAS NORMALES ANTIGUAS
    // =======================================================
    //
    // Las tareas antiguas no tenían fechaInicio.
    //
    // Para mantenerlas válidas usamos temporalmente
    // su fecha límite como fecha inicial.
    // =======================================================

    await db.execute('''
      UPDATE tareas
      SET fechaInicio = fechaLimite
      WHERE repeticion = 'Ninguna'
        AND fechaInicio IS NULL
        AND fechaLimite IS NOT NULL
    ''');

    // =======================================================
    // TAREAS CÍCLICAS ANTIGUAS
    // =======================================================
    //
    // Si tienen fechaInicioRepeticion utilizamos esa misma
    // fecha como fechaInicio general.
    // =======================================================

    await db.execute('''
      UPDATE tareas
      SET fechaInicio = fechaInicioRepeticion
      WHERE repeticion != 'Ninguna'
        AND fechaInicio IS NULL
        AND fechaInicioRepeticion IS NOT NULL
    ''');
  }

  // =========================================================
  // MIGRACIÓN VERSIÓN 11
  // =========================================================

  Future<void> _agregarTipoNotificacion(
      Database db,
      ) async {
    final columnas =
    await db.rawQuery(
      'PRAGMA table_info(notificaciones)',
    );

    final existeTipo =
    columnas.any(
          (columna) =>
      columna['name'] ==
          'tipo',
    );

    if (!existeTipo) {
      await db.execute(
        "ALTER TABLE notificaciones "
            "ADD COLUMN tipo TEXT "
            "NOT NULL DEFAULT 'recordatorio'",
      );
    }

    // Los registros anteriores quedan identificados
    // automáticamente como recordatorios.
    await db.execute('''
      UPDATE notificaciones
      SET tipo = 'recordatorio'
      WHERE tipo IS NULL
         OR TRIM(tipo) = ''
    ''');
  }

  // =========================================================
  // CERRAR
  // =========================================================

  Future<void> cerrar() async {
    final db =
        _db;

    if (db != null) {
      await db.close();

      _db = null;
    }
  }
}