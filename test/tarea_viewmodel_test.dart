import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:flutter_application_1/data/database_helper.dart';
import 'package:flutter_application_1/models/categoria.dart';
import 'package:flutter_application_1/models/tarea.dart';
import 'package:flutter_application_1/models/usuario.dart';
import 'package:flutter_application_1/repositories/categoria_repository.dart';
import 'package:flutter_application_1/repositories/usuario_repository.dart';
import 'package:flutter_application_1/services/notificacion_service.dart';
import 'package:flutter_application_1/viewmodels/tarea_viewmodel.dart';

/// Evita que los tests utilicen el canal de plataforma real de
/// flutter_local_notifications.
class _NotificacionServiceFalso implements NotificacionService {
  @override
  Future<void> inicializar() async {}

  @override
  Future<void> solicitarPermisos() async {}

  @override
  Future<void> programarParaTarea(
      Tarea tarea,
      ) async {}

  @override
  Future<void> cancelarParaTarea(
      int idTarea,
      ) async {}

  @override
  Future<void> cancelarRecordatorio(
      int idTarea,
      ) async {}

  @override
  Future<void> cancelarAvisoAtrasada(
      int idTarea,
      ) async {}

  @override
  Future<void> verificarTareaAtrasada(
      Tarea tarea,
      ) async {}

  @override
  Future<void> verificarTareasAtrasadas(
      List<Tarea> tareas,
      ) async {}
}

// ===========================================================
// FECHAS PARA TESTS
// ===========================================================

DateTime _hoy() {
  final ahora = DateTime.now();

  return DateTime(
    ahora.year,
    ahora.month,
    ahora.day,
  );
}

DateTime _diasDespues(
    int dias,
    ) {
  return _hoy().add(
    Duration(days: dias),
  );
}

void main() {
  late TareaViewModel viewModel;

  late int idUsuario;

  setUpAll(() {
    sqfliteFfiInit();

    databaseFactory =
        databaseFactoryFfi;
  });

  setUp(() async {
    await DatabaseHelper
        .instancia
        .cerrar();

    final rutaBD =
    await getDatabasesPath();

    await databaseFactory
        .deleteDatabase(
      join(
        rutaBD,
        'taskmaster.db',
      ),
    );

    idUsuario =
    await UsuarioRepository()
        .registrar(
      Usuario(
        nombre: 'Ana Torres',
        email: 'ana@example.com',
        contrasena:
        'claveSegura123',
        fechaCreacion:
        DateTime(
          2026,
          1,
          1,
        ).toIso8601String(),
      ),
    );

    viewModel =
        TareaViewModel(
          idUsuario: idUsuario,
          notificacionesActivas: true,
          notificacionService:
          _NotificacionServiceFalso(),
        );
  });

  tearDownAll(() async {
    await DatabaseHelper
        .instancia
        .cerrar();
  });

  // =========================================================
  // CREAR
  // =========================================================

  test(
    'crear() con datos validos agrega la tarea y refresca la lista',
        () async {
      final exito =
      await viewModel.crear(
        titulo:
        'Entregar informe',

        fechaInicio:
        _hoy(),

        fechaLimite:
        _diasDespues(3),

        prioridad:
        Prioridad.alta,
      );

      expect(
        exito,
        isTrue,
      );

      expect(
        viewModel.tareas.length,
        1,
      );

      expect(
        viewModel
            .tareas
            .first
            .titulo,
        'Entregar informe',
      );

      expect(
        viewModel
            .tareas
            .first
            .fechaInicio,
        isNotNull,
      );

      expect(
        viewModel.mensajeError,
        isNull,
      );
    },
  );

  // =========================================================
  // TÍTULO VACÍO
  // =========================================================

  test(
    'crear() rechaza titulo vacio sin tocar la base de datos',
        () async {
      final exito =
      await viewModel.crear(
        titulo: '   ',

        fechaInicio:
        _hoy(),

        fechaLimite:
        _diasDespues(3),

        prioridad:
        Prioridad.alta,
      );

      expect(
        exito,
        isFalse,
      );

      expect(
        viewModel.mensajeError,
        'El título no puede estar vacío.',
      );

      await viewModel.cargar();

      expect(
        viewModel.tareas,
        isEmpty,
      );
    },
  );

  // =========================================================
  // FECHA INICIO ANTERIOR A HOY
  // =========================================================

  test(
    'crear() rechaza fecha de inicio anterior a hoy',
        () async {
      final exito =
      await viewModel.crear(
        titulo:
        'Tarea con inicio inválido',

        fechaInicio:
        _hoy().subtract(
          const Duration(
            days: 1,
          ),
        ),

        fechaLimite:
        _diasDespues(3),

        prioridad:
        Prioridad.baja,
      );

      expect(
        exito,
        isFalse,
      );

      expect(
        viewModel.mensajeError,
        'La fecha de inicio no puede ser anterior a hoy.',
      );
    },
  );

  // =========================================================
  // FECHA LÍMITE ANTERIOR AL INICIO
  // =========================================================

  test(
    'crear() rechaza fecha limite anterior a fecha de inicio',
        () async {
      final inicio =
      _diasDespues(2);

      final limite =
      _diasDespues(1);

      final exito =
      await viewModel.crear(
        titulo:
        'Tarea con fechas inválidas',

        fechaInicio:
        inicio,

        fechaLimite:
        limite,

        prioridad:
        Prioridad.baja,
      );

      expect(
        exito,
        isFalse,
      );

      expect(
        viewModel.mensajeError,
        'La fecha límite no puede ser anterior a la fecha de inicio.',
      );
    },
  );

  // =========================================================
  // PERMITIR INICIO HOY
  // =========================================================

  test(
    'crear() permite usar hoy como fecha de inicio',
        () async {
      final exito =
      await viewModel.crear(
        titulo:
        'Tarea que inicia hoy',

        fechaInicio:
        _hoy(),

        fechaLimite:
        _diasDespues(2),

        prioridad:
        Prioridad.media,
      );

      expect(
        exito,
        isTrue,
      );

      expect(
        viewModel.tareas.length,
        1,
      );
    },
  );

  // =========================================================
  // ACTUALIZAR
  // =========================================================

  test(
    'actualizar() modifica el titulo de la tarea',
        () async {
      await viewModel.crear(
        titulo:
        'Titulo original',

        fechaInicio:
        _hoy(),

        fechaLimite:
        _diasDespues(3),

        prioridad:
        Prioridad.media,
      );

      final tarea =
          viewModel.tareas.first;

      final exito =
      await viewModel.actualizar(
        Tarea(
          id:
          tarea.id,

          titulo:
          'Titulo editado',

          descripcion:
          tarea.descripcion,

          fechaInicio:
          tarea.fechaInicio,

          fechaLimite:
          tarea.fechaLimite,

          prioridad:
          tarea.prioridad,

          estado:
          tarea.estado,

          idUsuario:
          idUsuario,

          idCategoria:
          tarea.idCategoria,

          repeticion:
          tarea.repeticion,

          fechaInicioRepeticion:
          tarea
              .fechaInicioRepeticion,

          repetirHasta:
          tarea.repetirHasta,

          retroalimentacion:
          tarea.retroalimentacion,
        ),
      );

      expect(
        exito,
        isTrue,
      );

      expect(
        viewModel
            .tareas
            .first
            .titulo,
        'Titulo editado',
      );
    },
  );

  // =========================================================
  // ELIMINAR
  // =========================================================

  test(
    'eliminar() borra la tarea',
        () async {
      await viewModel.crear(
        titulo:
        'Tarea a borrar',

        fechaInicio:
        _hoy(),

        fechaLimite:
        _diasDespues(3),

        prioridad:
        Prioridad.baja,
      );

      final idTarea =
      viewModel
          .tareas
          .first
          .id!;

      final exito =
      await viewModel.eliminar(
        idTarea,
      );

      expect(
        exito,
        isTrue,
      );

      expect(
        viewModel.tareas,
        isEmpty,
      );
    },
  );

  // =========================================================
  // COMPLETAR / DESCOMPLETAR
  // =========================================================

  test(
    'alternarCompletada() marca una tarea pendiente como completada y viceversa',
        () async {
      await viewModel.crear(
        titulo:
        'Tarea a completar',

        fechaInicio:
        _hoy(),

        fechaLimite:
        _diasDespues(3),

        prioridad:
        Prioridad.media,
      );

      final tarea =
          viewModel.tareas.first;

      expect(
        tarea.estado,
        EstadoTarea.pendiente,
      );

      await viewModel
          .alternarCompletada(
        tarea,
      );

      expect(
        viewModel
            .tareas
            .first
            .estado,
        EstadoTarea.completada,
      );

      await viewModel
          .alternarCompletada(
        viewModel.tareas.first,
      );

      expect(
        viewModel
            .tareas
            .first
            .estado,
        EstadoTarea.pendiente,
      );
    },
  );

  // =========================================================
  // BÚSQUEDA
  // =========================================================

  test(
    'buscar() filtra por texto en tiempo real',
        () async {
      await viewModel.crear(
        titulo:
        'Comprar víveres',

        fechaInicio:
        _hoy(),

        fechaLimite:
        _diasDespues(3),

        prioridad:
        Prioridad.baja,
      );

      await viewModel.crear(
        titulo:
        'Enviar informe mensual',

        fechaInicio:
        _hoy(),

        fechaLimite:
        _diasDespues(3),

        prioridad:
        Prioridad.alta,
      );

      await viewModel.buscar(
        'informe',
      );

      expect(
        viewModel.tareas.length,
        1,
      );

      expect(
        viewModel
            .tareas
            .first
            .titulo,
        'Enviar informe mensual',
      );
    },
  );

  // =========================================================
  // FILTROS
  // =========================================================

  test(
    'filtrar() combina categoria y prioridad, y limpiarX desactiva el filtro',
        () async {
      final idCategoria =
      await CategoriaRepository()
          .crear(
        Categoria(
          nombre:
          'Trabajo',
          color:
          '#0000FF',
          idUsuario:
          idUsuario,
        ),
      );

      await viewModel.crear(
        titulo:
        'Tarea de trabajo alta',

        fechaInicio:
        _hoy(),

        fechaLimite:
        _diasDespues(3),

        prioridad:
        Prioridad.alta,

        idCategoria:
        idCategoria,
      );

      await viewModel.crear(
        titulo:
        'Tarea de trabajo baja',

        fechaInicio:
        _hoy(),

        fechaLimite:
        _diasDespues(3),

        prioridad:
        Prioridad.baja,

        idCategoria:
        idCategoria,
      );

      await viewModel.crear(
        titulo:
        'Tarea personal alta',

        fechaInicio:
        _hoy(),

        fechaLimite:
        _diasDespues(3),

        prioridad:
        Prioridad.alta,
      );

      await viewModel.filtrar(
        idCategoria:
        idCategoria,
        prioridad:
        Prioridad.alta,
      );

      expect(
        viewModel.tareas.length,
        1,
      );

      expect(
        viewModel
            .tareas
            .first
            .titulo,
        'Tarea de trabajo alta',
      );

      await viewModel.filtrar(
        limpiarCategoria: true,
      );

      expect(
        viewModel.tareas.length,
        2,
      );

      expect(
        viewModel.tareas.every(
              (tarea) =>
          tarea.prioridad ==
              Prioridad.alta,
        ),
        isTrue,
      );
    },
  );

  // =========================================================
  // TAREA CÍCLICA: INICIO HOY
  // =========================================================

  test(
    'crear() permite una tarea ciclica que comienza hoy',
        () async {
      final hoy =
      _hoy();

      final exito =
      await viewModel.crear(
        titulo:
        'Ejercicio diario',

        // Fecha general de inicio.
        fechaInicio:
        hoy,

        // Las cíclicas no usan
        // fecha límite normal.
        fechaLimite:
        null,

        prioridad:
        Prioridad.media,

        repeticion:
        TipoRepeticion.diaria,

        fechaInicioRepeticion:
        hoy,

        repetirHasta:
        hoy.add(
          const Duration(
            days: 7,
          ),
        ),
      );

      expect(
        exito,
        isTrue,
      );

      expect(
        viewModel.tareas.length,
        1,
      );

      final tarea =
          viewModel.tareas.first;

      expect(
        tarea.repeticion,
        TipoRepeticion.diaria,
      );

      expect(
        tarea.fechaLimite,
        isNull,
      );

      expect(
        tarea.fechaInicioRepeticion,
        isNotNull,
      );

      expect(
        tarea.repetirHasta,
        isNotNull,
      );
    },
  );
}
