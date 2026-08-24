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
  late CategoriaRepository repository;
  late int idUsuario;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await DatabaseHelper.instancia.cerrar();
    final rutaBD = await getDatabasesPath();
    await databaseFactory.deleteDatabase(join(rutaBD, 'taskmaster.db'));
    repository = CategoriaRepository();

    idUsuario = await UsuarioRepository().registrar(Usuario(
      nombre: 'Ana Torres',
      email: 'ana@example.com',
      contrasena: 'claveSegura123',
      fechaCreacion: DateTime(2026, 1, 1).toIso8601String(),
    ));
  });

  tearDownAll(() async {
    await DatabaseHelper.instancia.cerrar();
  });

  test('crea una categoria y le asigna un id', () async {
    final id = await repository.crear(Categoria(
      nombre: 'Estudio',
      color: '#FF0000',
      idUsuario: idUsuario,
    ));

    expect(id, greaterThan(0));
  });

  test('obtenerPorUsuario devuelve solo las categorias de ese usuario, ordenadas por nombre', () async {
    await repository.crear(
        Categoria(nombre: 'Trabajo', color: '#0000FF', idUsuario: idUsuario));
    await repository.crear(
        Categoria(nombre: 'Casa', color: '#00FF00', idUsuario: idUsuario));

    final categorias = await repository.obtenerPorUsuario(idUsuario);

    expect(categorias.length, 2);
    expect(categorias.map((c) => c.nombre).toList(), ['Casa', 'Trabajo']);
  });

  test('actualizar modifica los datos de la categoria', () async {
    final id = await repository.crear(
        Categoria(nombre: 'Estudio', color: '#FF0000', idUsuario: idUsuario));

    await repository.actualizar(Categoria(
      id: id,
      nombre: 'Universidad',
      color: '#123456',
      idUsuario: idUsuario,
    ));

    final actualizada = await repository.obtenerPorId(id);
    expect(actualizada!.nombre, 'Universidad');
    expect(actualizada.color, '#123456');
  });

  test('eliminar borra la categoria pero no las tareas asociadas (ON DELETE SET NULL)', () async {
    final idCategoria = await repository.crear(
        Categoria(nombre: 'Estudio', color: '#FF0000', idUsuario: idUsuario));

    final tareaRepository = TareaRepository();
    final idTarea = await tareaRepository.crear(Tarea(
      titulo: 'Leer capítulo 1',
      fechaLimite: DateTime(2026, 12, 1).toIso8601String(),
      prioridad: Prioridad.media,
      idUsuario: idUsuario,
      idCategoria: idCategoria,
    ));

    await repository.eliminar(idCategoria);

    expect(await repository.obtenerPorId(idCategoria), isNull);

    final tarea = await tareaRepository.obtenerPorId(idTarea);
    expect(tarea, isNotNull);
    expect(tarea!.idCategoria, isNull);
  });

  test('contarTareasActivas cuenta solo tareas pendientes de esa categoria', () async {
    final idCategoria = await repository.crear(
        Categoria(nombre: 'Estudio', color: '#FF0000', idUsuario: idUsuario));
    final tareaRepository = TareaRepository();

    await tareaRepository.crear(Tarea(
      titulo: 'Tarea pendiente',
      fechaLimite: DateTime(2026, 12, 1).toIso8601String(),
      prioridad: Prioridad.alta,
      idUsuario: idUsuario,
      idCategoria: idCategoria,
    ));
    await tareaRepository.crear(Tarea(
      titulo: 'Tarea completada',
      fechaLimite: DateTime(2026, 12, 1).toIso8601String(),
      prioridad: Prioridad.baja,
      estado: EstadoTarea.completada,
      idUsuario: idUsuario,
      idCategoria: idCategoria,
    ));

    expect(await repository.contarTareasActivas(idCategoria), 1);
  });
}
