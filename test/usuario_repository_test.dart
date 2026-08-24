import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:flutter_application_1/data/database_helper.dart';
import 'package:flutter_application_1/models/usuario.dart';
import 'package:flutter_application_1/repositories/usuario_repository.dart';

void main() {
  late UsuarioRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await DatabaseHelper.instancia.cerrar();
    final rutaBD = await getDatabasesPath();
    await databaseFactory.deleteDatabase(join(rutaBD, 'taskmaster.db'));
    repository = UsuarioRepository();
  });

  tearDownAll(() async {
    await DatabaseHelper.instancia.cerrar();
  });

  test('registra un usuario nuevo y le asigna un id', () async {
    final usuario = Usuario(
      nombre: 'Ana Torres',
      email: 'ana@example.com',
      contrasena: 'claveSegura123',
      fechaCreacion: DateTime(2026, 1, 1).toIso8601String(),
    );

    final id = await repository.registrar(usuario);

    expect(id, greaterThan(0));
  });

  test('inicia sesion con credenciales correctas', () async {
    await repository.registrar(Usuario(
      nombre: 'Ana Torres',
      email: 'ana@example.com',
      contrasena: 'claveSegura123',
      fechaCreacion: DateTime(2026, 1, 1).toIso8601String(),
    ));

    final usuario = await repository.iniciarSesion('ana@example.com', 'claveSegura123');

    expect(usuario, isNotNull);
    expect(usuario!.nombre, 'Ana Torres');
  });

  test('rechaza inicio de sesion con contrasena incorrecta', () async {
    await repository.registrar(Usuario(
      nombre: 'Ana Torres',
      email: 'ana@example.com',
      contrasena: 'claveSegura123',
      fechaCreacion: DateTime(2026, 1, 1).toIso8601String(),
    ));

    final usuario = await repository.iniciarSesion('ana@example.com', 'claveIncorrecta');

    expect(usuario, isNull);
  });

  test('rechaza inicio de sesion con email inexistente', () async {
    final usuario = await repository.iniciarSesion('noexiste@example.com', 'cualquiera');

    expect(usuario, isNull);
  });

  test('no permite registrar dos usuarios con el mismo email', () async {
    await repository.registrar(Usuario(
      nombre: 'Ana Torres',
      email: 'ana@example.com',
      contrasena: 'claveSegura123',
      fechaCreacion: DateTime(2026, 1, 1).toIso8601String(),
    ));

    expect(
      () => repository.registrar(Usuario(
        nombre: 'Ana Duplicada',
        email: 'ana@example.com',
        contrasena: 'otraClave456',
        fechaCreacion: DateTime(2026, 1, 2).toIso8601String(),
      )),
      throwsException,
    );
  });

  test('existeEmail detecta correos ya registrados', () async {
    expect(await repository.existeEmail('ana@example.com'), isFalse);

    await repository.registrar(Usuario(
      nombre: 'Ana Torres',
      email: 'ana@example.com',
      contrasena: 'claveSegura123',
      fechaCreacion: DateTime(2026, 1, 1).toIso8601String(),
    ));

    expect(await repository.existeEmail('ana@example.com'), isTrue);
  });
}
