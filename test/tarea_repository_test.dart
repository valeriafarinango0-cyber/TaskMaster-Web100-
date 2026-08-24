import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:flutter_application_1/data/database_helper.dart';
import 'package:flutter_application_1/models/categoria.dart';
import 'package:flutter_application_1/models/tarea.dart';
import 'package:flutter_application_1/models/usuario.dart';
import 'package:flutter_application_1/repositories/categoria_repository.dart';
import 'package:flutter_application_1/repositories/tarea_repository.dart';
import 'package:flutter_application_1/repositories/usuario_repository.dart';

void main() {
  late TareaRepository repository;
  late int idUsuario;
  late int idCategoriaTrabajo;
  late int idCategoriaCasa;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await DatabaseHelper.instancia.cerrar();
    final rutaBD = await getDatabasesPath();
    await databaseFactory.deleteDatabase(join(rutaBD, 'taskmaster.db'));
    repository = TareaRepository();

    idUsuario = await UsuarioRepository().registrar(Usuario(
      nombre: 'Ana Torres',
      email: 'ana@example.com',
      contrasena: 'claveSegura123',
      fechaCreacion: DateTime(2026, 1, 1).toIso8601String(),
    ));

    final categoriaRepository = CategoriaRepository();
    idCategoriaTrabajo = await categoriaRepository.crear(
      Categoria(nombre: 'Trabajo', color: '#0000FF', idUsuario: idUsuario),
    );
    idCategoriaCasa = await categoriaRepository.crear(
      Categoria(nombre: 'Casa', color: '#00FF00', idUsuario: idUsuario),
    );
  });

  tearDownAll(() async {
    await DatabaseHelper.instancia.cerrar();
  });

  test('crea una tarea y le asigna un id', () async {
    final id = await repository.crear(Tarea(
      titulo: 'Entregar informe',
      fechaLimite: DateTime(2026, 8, 1).toIso8601String(),
      prioridad: Prioridad.alta,
      idUsuario: idUsuario,
      idCategoria: idCategoriaTrabajo,
    ));

    expect(id, greaterThan(0));
  });

  test('obtenerPorUsuario devuelve las tareas de ese usuario', () async {
    await repository.crear(Tarea(
      titulo: 'Tarea 1',
      fechaLimite: DateTime(2026, 8, 1).toIso8601String(),
      prioridad: Prioridad.alta,
      idUsuario: idUsuario,
    ));
    await repository.crear(Tarea(
      titulo: 'Tarea 2',
      fechaLimite: DateTime(2026, 9, 1).toIso8601String(),
      prioridad: Prioridad.baja,
      idUsuario: idUsuario,
    ));

    final tareas = await repository.obtenerPorUsuario(idUsuario);

    expect(tareas.length, 2);
  });

  test('actualizar modifica los datos de la tarea', () async {
    final id = await repository.crear(Tarea(
      titulo: 'Tarea original',
      fechaLimite: DateTime(2026, 8, 1).toIso8601String(),
      prioridad: Prioridad.media,
      idUsuario: idUsuario,
    ));
    final original = await repository.obtenerPorId(id);

    await repository.actualizar(Tarea(
      id: id,
      titulo: 'Tarea editada',
      fechaLimite: original!.fechaLimite,
      prioridad: Prioridad.alta,
      estado: EstadoTarea.completada,
      idUsuario: idUsuario,
    ));

    final actualizada = await repository.obtenerPorId(id);
    expect(actualizada!.titulo, 'Tarea editada');
    expect(actualizada.prioridad, Prioridad.alta);
    expect(actualizada.estado, EstadoTarea.completada);
  });

  test('eliminar borra la tarea', () async {
    final id = await repository.crear(Tarea(
      titulo: 'Tarea a borrar',
      fechaLimite: DateTime(2026, 8, 1).toIso8601String(),
      prioridad: Prioridad.baja,
      idUsuario: idUsuario,
    ));

    await repository.eliminar(id);

    expect(await repository.obtenerPorId(id), isNull);
  });

  group('buscarYFiltrar', () {
    setUp(() async {
      await repository.crear(Tarea(
        titulo: 'Comprar víveres',
        descripcion: 'Ir al mercado el sábado',
        fechaLimite: DateTime(2026, 8, 1).toIso8601String(),
        prioridad: Prioridad.baja,
        idUsuario: idUsuario,
        idCategoria: idCategoriaCasa,
      ));
      await repository.crear(Tarea(
        titulo: 'Preparar presentación',
        descripcion: 'Para la reunión del cliente',
        fechaLimite: DateTime(2026, 8, 5).toIso8601String(),
        prioridad: Prioridad.alta,
        idUsuario: idUsuario,
        idCategoria: idCategoriaTrabajo,
      ));
      await repository.crear(Tarea(
        titulo: 'Enviar informe mensual',
        fechaLimite: DateTime(2026, 8, 10).toIso8601String(),
        prioridad: Prioridad.media,
        estado: EstadoTarea.completada,
        idUsuario: idUsuario,
        idCategoria: idCategoriaTrabajo,
      ));
    });

    test('filtra por texto en titulo o descripcion', () async {
      final resultados =
          await repository.buscarYFiltrar(idUsuario: idUsuario, texto: 'informe');

      expect(resultados.length, 1);
      expect(resultados.first.titulo, 'Enviar informe mensual');
    });

    test('filtra por categoria', () async {
      final resultados = await repository.buscarYFiltrar(
        idUsuario: idUsuario,
        idCategoria: idCategoriaTrabajo,
      );

      expect(resultados.length, 2);
    });

    test('filtra por prioridad', () async {
      final resultados = await repository.buscarYFiltrar(
        idUsuario: idUsuario,
        prioridad: Prioridad.alta,
      );

      expect(resultados.length, 1);
      expect(resultados.first.titulo, 'Preparar presentación');
    });

    test('filtra por estado', () async {
      final resultados = await repository.buscarYFiltrar(
        idUsuario: idUsuario,
        estado: EstadoTarea.completada,
      );

      expect(resultados.length, 1);
      expect(resultados.first.titulo, 'Enviar informe mensual');
    });

    test('combina texto y categoria', () async {
      final resultados = await repository.buscarYFiltrar(
        idUsuario: idUsuario,
        texto: 'presentación',
        idCategoria: idCategoriaTrabajo,
      );

      expect(resultados.length, 1);
      expect(resultados.first.titulo, 'Preparar presentación');
    });

    test('sin filtros devuelve todas las tareas del usuario', () async {
      final resultados = await repository.buscarYFiltrar(idUsuario: idUsuario);

      expect(resultados.length, 3);
    });
  });
}
