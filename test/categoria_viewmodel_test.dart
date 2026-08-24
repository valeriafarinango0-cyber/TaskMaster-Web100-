import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:flutter_application_1/data/database_helper.dart';
import 'package:flutter_application_1/models/categoria.dart';
import 'package:flutter_application_1/models/tarea.dart';
import 'package:flutter_application_1/models/usuario.dart';
import 'package:flutter_application_1/repositories/tarea_repository.dart';
import 'package:flutter_application_1/repositories/usuario_repository.dart';
import 'package:flutter_application_1/viewmodels/categoria_viewmodel.dart';

void main() {
  late CategoriaViewModel viewModel;
  late int idUsuario;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await DatabaseHelper.instancia.cerrar();
    final rutaBD = await getDatabasesPath();
    await databaseFactory.deleteDatabase(join(rutaBD, 'taskmaster.db'));

    idUsuario = await UsuarioRepository().registrar(Usuario(
      nombre: 'Ana Torres',
      email: 'ana@example.com',
      contrasena: 'claveSegura123',
      fechaCreacion: DateTime(2026, 1, 1).toIso8601String(),
    ));

    viewModel = CategoriaViewModel(idUsuario: idUsuario);
  });

  tearDownAll(() async {
    await DatabaseHelper.instancia.cerrar();
  });

  test('cargar() con ninguna categoria devuelve lista vacia', () async {
    await viewModel.cargar();

    expect(viewModel.categorias, isEmpty);
    expect(viewModel.cargando, isFalse);
  });

  test('crear() con datos validos agrega la categoria y refresca la lista', () async {
    final exito = await viewModel.crear(nombre: 'Estudio', color: '#FF0000');

    expect(exito, isTrue);
    expect(viewModel.categorias.length, 1);
    expect(viewModel.categorias.first.nombre, 'Estudio');
    expect(viewModel.mensajeError, isNull);
  });

  test('crear() rechaza nombre vacio sin tocar la base de datos', () async {
    final exito = await viewModel.crear(nombre: '   ', color: '#FF0000');

    expect(exito, isFalse);
    expect(viewModel.mensajeError, 'El nombre no puede estar vacío.');
    await viewModel.cargar();
    expect(viewModel.categorias, isEmpty);
  });

  test('actualizar() modifica el nombre de la categoria', () async {
    await viewModel.crear(nombre: 'Estudio', color: '#FF0000');
    final categoria = viewModel.categorias.first;

    final exito = await viewModel.actualizar(
      Categoria(
        id: categoria.id,
        nombre: 'Universidad',
        color: categoria.color,
        idUsuario: idUsuario,
      ),
    );

    expect(exito, isTrue);
    expect(viewModel.categorias.first.nombre, 'Universidad');
  });

  test('actualizar() rechaza nombre vacio', () async {
    await viewModel.crear(nombre: 'Estudio', color: '#FF0000');
    final categoria = viewModel.categorias.first;

    final exito = await viewModel.actualizar(
      Categoria(id: categoria.id, nombre: '', color: categoria.color, idUsuario: idUsuario),
    );

    expect(exito, isFalse);
    expect(viewModel.mensajeError, 'El nombre no puede estar vacío.');
  });

  test('eliminar() sin tareas activas borra directamente', () async {
    await viewModel.crear(nombre: 'Estudio', color: '#FF0000');
    final idCategoria = viewModel.categorias.first.id!;

    final exito = await viewModel.eliminar(idCategoria);

    expect(exito, isTrue);
    expect(viewModel.categorias, isEmpty);
    expect(viewModel.tareasActivasPendientes, isNull);
  });

  test('eliminar() con tareas activas y sin confirmar no borra y expone el conteo', () async {
    await viewModel.crear(nombre: 'Estudio', color: '#FF0000');
    final idCategoria = viewModel.categorias.first.id!;

    await TareaRepository().crear(Tarea(
      titulo: 'Leer capítulo 1',
      fechaLimite: DateTime(2026, 12, 1).toIso8601String(),
      prioridad: Prioridad.media,
      idUsuario: idUsuario,
      idCategoria: idCategoria,
    ));

    final exito = await viewModel.eliminar(idCategoria);

    expect(exito, isFalse);
    expect(viewModel.tareasActivasPendientes, 1);
    expect(viewModel.categorias, isNotEmpty);
  });

  test('eliminar() con confirmado:true borra aunque haya tareas activas', () async {
    await viewModel.crear(nombre: 'Estudio', color: '#FF0000');
    final idCategoria = viewModel.categorias.first.id!;

    await TareaRepository().crear(Tarea(
      titulo: 'Leer capítulo 1',
      fechaLimite: DateTime(2026, 12, 1).toIso8601String(),
      prioridad: Prioridad.media,
      idUsuario: idUsuario,
      idCategoria: idCategoria,
    ));

    final exito = await viewModel.eliminar(idCategoria, confirmado: true);

    expect(exito, isTrue);
    expect(viewModel.categorias, isEmpty);
  });
}
