import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:flutter_application_1/data/database_helper.dart';
import 'package:flutter_application_1/viewmodels/auth_viewmodel.dart';

void main() {
  late AuthViewModel viewModel;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await DatabaseHelper.instancia.cerrar();
    final rutaBD = await getDatabasesPath();
    await databaseFactory.deleteDatabase(join(rutaBD, 'taskmaster.db'));
    viewModel = AuthViewModel();
  });

  tearDownAll(() async {
    await DatabaseHelper.instancia.cerrar();
  });

  group('registrar', () {
    test('con datos validos crea el usuario y abre sesion', () async {
      final exito = await viewModel.registrar(
        nombre: 'Ana Torres',
        email: 'ana@example.com',
        contrasena: 'claveSegura123',
      );

      expect(exito, isTrue);
      expect(viewModel.sesionIniciada, isTrue);
      expect(viewModel.usuarioActual!.nombre, 'Ana Torres');
      expect(viewModel.usuarioActual!.email, 'ana@example.com');
      expect(viewModel.mensajeError, isNull);
      expect(viewModel.cargando, isFalse);
    });

    test('rechaza nombre vacio sin tocar la base de datos', () async {
      final exito = await viewModel.registrar(
        nombre: '   ',
        email: 'ana@example.com',
        contrasena: 'claveSegura123',
      );

      expect(exito, isFalse);
      expect(viewModel.sesionIniciada, isFalse);
      expect(viewModel.mensajeError, 'El nombre no puede estar vacío.');
    });

    test('rechaza email con formato invalido', () async {
      final exito = await viewModel.registrar(
        nombre: 'Ana Torres',
        email: 'no-es-un-email',
        contrasena: 'claveSegura123',
      );

      expect(exito, isFalse);
      expect(viewModel.mensajeError, 'Ingresa un correo válido.');
    });

    test('rechaza contrasena menor a 6 caracteres', () async {
      final exito = await viewModel.registrar(
        nombre: 'Ana Torres',
        email: 'ana@example.com',
        contrasena: '123',
      );

      expect(exito, isFalse);
      expect(
        viewModel.mensajeError,
        'La contraseña debe tener al menos 6 caracteres.',
      );
    });

    test('rechaza email ya registrado y traduce el error del repository', () async {
      await viewModel.registrar(
        nombre: 'Ana Torres',
        email: 'ana@example.com',
        contrasena: 'claveSegura123',
      );

      final segundoViewModel = AuthViewModel();
      final exito = await segundoViewModel.registrar(
        nombre: 'Ana Duplicada',
        email: 'ana@example.com',
        contrasena: 'otraClave456',
      );

      expect(exito, isFalse);
      expect(segundoViewModel.sesionIniciada, isFalse);
      expect(
        segundoViewModel.mensajeError,
        'Ya existe una cuenta registrada con ese correo.',
      );
    });
  });

  group('iniciarSesion', () {
    setUp(() async {
      await viewModel.registrar(
        nombre: 'Ana Torres',
        email: 'ana@example.com',
        contrasena: 'claveSegura123',
      );
      viewModel.cerrarSesion();
    });

    test('con credenciales correctas abre sesion', () async {
      final exito = await viewModel.iniciarSesion(
        email: 'ana@example.com',
        contrasena: 'claveSegura123',
      );

      expect(exito, isTrue);
      expect(viewModel.sesionIniciada, isTrue);
      expect(viewModel.usuarioActual!.email, 'ana@example.com');
      expect(viewModel.mensajeError, isNull);
    });

    test('con contrasena incorrecta muestra mensaje generico', () async {
      final exito = await viewModel.iniciarSesion(
        email: 'ana@example.com',
        contrasena: 'claveIncorrecta',
      );

      expect(exito, isFalse);
      expect(viewModel.sesionIniciada, isFalse);
      expect(viewModel.mensajeError, 'Correo o contraseña incorrectos.');
    });

    test('con email inexistente muestra el mismo mensaje generico', () async {
      final exito = await viewModel.iniciarSesion(
        email: 'noexiste@example.com',
        contrasena: 'cualquiera',
      );

      expect(exito, isFalse);
      expect(viewModel.mensajeError, 'Correo o contraseña incorrectos.');
    });
  });

  test('cerrarSesion limpia el usuario actual', () async {
    await viewModel.registrar(
      nombre: 'Ana Torres',
      email: 'ana@example.com',
      contrasena: 'claveSegura123',
    );
    expect(viewModel.sesionIniciada, isTrue);

    viewModel.cerrarSesion();

    expect(viewModel.sesionIniciada, isFalse);
    expect(viewModel.usuarioActual, isNull);
  });

  test('notifica a los listeners durante el ciclo de registro', () async {
    var notificaciones = 0;
    viewModel.addListener(() => notificaciones++);

    await viewModel.registrar(
      nombre: 'Ana Torres',
      email: 'ana@example.com',
      contrasena: 'claveSegura123',
    );

    // Al menos una notificación al iniciar "cargando" y otra al finalizar.
    expect(notificaciones, greaterThanOrEqualTo(2));
  });
}
