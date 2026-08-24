import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:flutter_application_1/data/database_helper.dart';
import 'package:flutter_application_1/models/tarea.dart';
import 'package:flutter_application_1/models/usuario.dart';
import 'package:flutter_application_1/repositories/tarea_repository.dart';
import 'package:flutter_application_1/repositories/usuario_repository.dart';
import 'package:flutter_application_1/viewmodels/estadisticas_viewmodel.dart';

void main() {
  late EstadisticasViewModel viewModel;
  late int idUsuario;
  late TareaRepository tareaRepository;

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

    tareaRepository = TareaRepository();
    viewModel = EstadisticasViewModel(idUsuario: idUsuario);
  });

  tearDownAll(() async {
    await DatabaseHelper.instancia.cerrar();
  });

  test('cargar() sin tareas devuelve todo en cero', () async {
    await viewModel.cargar();

    expect(viewModel.total, 0);
    expect(viewModel.completadas, 0);
    expect(viewModel.pendientes, 0);
    expect(viewModel.porcentajeProductividad, 0);
  });

  test('cargar() cuenta total, completadas y pendientes correctamente', () async {
    await tareaRepository.crear(Tarea(
      titulo: 'Tarea 1',
      fechaLimite: DateTime(2026, 12, 1).toIso8601String(),
      prioridad: Prioridad.alta,
      estado: EstadoTarea.completada,
      idUsuario: idUsuario,
    ));
    await tareaRepository.crear(Tarea(
      titulo: 'Tarea 2',
      fechaLimite: DateTime(2026, 12, 1).toIso8601String(),
      prioridad: Prioridad.media,
      estado: EstadoTarea.completada,
      idUsuario: idUsuario,
    ));
    await tareaRepository.crear(Tarea(
      titulo: 'Tarea 3',
      fechaLimite: DateTime(2026, 12, 1).toIso8601String(),
      prioridad: Prioridad.baja,
      idUsuario: idUsuario,
    ));
    await tareaRepository.crear(Tarea(
      titulo: 'Tarea 4',
      fechaLimite: DateTime(2026, 12, 1).toIso8601String(),
      prioridad: Prioridad.baja,
      idUsuario: idUsuario,
    ));

    await viewModel.cargar();

    expect(viewModel.total, 4);
    expect(viewModel.completadas, 2);
    expect(viewModel.pendientes, 2);
    expect(viewModel.porcentajeProductividad, 0.5);
  });

  test('porPrioridad cuenta las tareas de cada prioridad', () async {
    await tareaRepository.crear(Tarea(
      titulo: 'Alta 1',
      fechaLimite: DateTime(2026, 12, 1).toIso8601String(),
      prioridad: Prioridad.alta,
      idUsuario: idUsuario,
    ));
    await tareaRepository.crear(Tarea(
      titulo: 'Alta 2',
      fechaLimite: DateTime(2026, 12, 1).toIso8601String(),
      prioridad: Prioridad.alta,
      idUsuario: idUsuario,
    ));
    await tareaRepository.crear(Tarea(
      titulo: 'Media 1',
      fechaLimite: DateTime(2026, 12, 1).toIso8601String(),
      prioridad: Prioridad.media,
      idUsuario: idUsuario,
    ));

    await viewModel.cargar();

    expect(viewModel.porPrioridad(Prioridad.alta), 2);
    expect(viewModel.porPrioridad(Prioridad.media), 1);
    expect(viewModel.porPrioridad(Prioridad.baja), 0);
  });

  test('no cuenta tareas de otro usuario', () async {
    final otroUsuario = await UsuarioRepository().registrar(Usuario(
      nombre: 'Luis Pérez',
      email: 'luis@example.com',
      contrasena: 'otraClave456',
      fechaCreacion: DateTime(2026, 1, 1).toIso8601String(),
    ));
    await tareaRepository.crear(Tarea(
      titulo: 'Tarea de Luis',
      fechaLimite: DateTime(2026, 12, 1).toIso8601String(),
      prioridad: Prioridad.alta,
      idUsuario: otroUsuario,
    ));

    await viewModel.cargar();

    expect(viewModel.total, 0);
  });
}
