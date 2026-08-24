import 'package:flutter/foundation.dart';

import '../models/tarea.dart';
import '../repositories/tarea_repository.dart';
import '../repositories/usuario_repository.dart';
import '../services/notificacion_service.dart';

class TareaViewModel extends ChangeNotifier {
  TareaViewModel({
    required this.idUsuario,
    required bool notificacionesActivas,
    TareaRepository? tareaRepository,
    UsuarioRepository? usuarioRepository,
    NotificacionService? notificacionService,
  })  : _tareaRepository =
      tareaRepository ?? TareaRepository(),
        _usuarioRepository =
            usuarioRepository ?? UsuarioRepository(),
        _notificacionService =
            notificacionService ??
                NotificacionService.instancia,
        _notificacionesActivas =
            notificacionesActivas;

  final int idUsuario;

  final TareaRepository _tareaRepository;
  final UsuarioRepository _usuarioRepository;
  final NotificacionService _notificacionService;

  List<Tarea> _tareas = [];

  List<Tarea> get tareas =>
      List.unmodifiable(_tareas);

  bool _cargando = false;

  bool get cargando => _cargando;

  String? _mensajeError;

  String? get mensajeError =>
      _mensajeError;

  bool _notificacionesActivas;

  bool get notificacionesActivas =>
      _notificacionesActivas;

  String _textoBusqueda = '';
  int? _idCategoriaFiltro;
  Prioridad? _prioridadFiltro;
  EstadoTarea? _estadoFiltro;

  // =========================================================
  // UTILIDADES DE FECHA
  // =========================================================

  /// Devuelve la fecha sin hora.
  ///
  /// Esto permite que "hoy" sea válido aunque DateTime.now()
  /// tenga una hora posterior a 00:00.
  DateTime _soloFecha(
      DateTime fecha,
      ) {
    return DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
    );
  }

  /// Devuelve el último instante del día.
  DateTime _finDelDia(
      DateTime fecha,
      ) {
    return DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
      23,
      59,
      59,
      999,
    );
  }

  // =========================================================
  // FINALIZACIÓN AUTOMÁTICA DE TAREAS CÍCLICAS
  // =========================================================
  //
  // ESTRUCTURA:
  //
  // TAREA NORMAL
  // -> fechaInicio
  // -> fechaLimite
  //
  // TAREA CÍCLICA
  // -> fechaInicio
  // -> fechaInicioRepeticion
  // -> repetirHasta (fecha de finalización)
  // -> fechaLimite = null
  // =========================================================

  bool _ciclicaFinalizada(
      Tarea tarea,
      ) {
    if (tarea.repeticion ==
        TipoRepeticion.ninguna) {
      return false;
    }

    if (tarea.estado ==
        EstadoTarea.completada) {
      return false;
    }

    final finIso =
        tarea.repetirHasta;

    if (finIso == null ||
        finIso.trim().isEmpty) {
      return false;
    }

    final fin =
    DateTime.tryParse(finIso);

    if (fin == null) {
      return false;
    }

    final finDelDia =
    _finDelDia(fin);

    return DateTime.now().isAfter(
      finDelDia,
    );
  }

  Future<bool>
  _completarCiclicasFinalizadas(
      List<Tarea> tareas,
      ) async {
    var huboCambios = false;

    for (final tarea in tareas) {
      if (!_ciclicaFinalizada(
        tarea,
      )) {
        continue;
      }

      final actualizada =
      tarea.copyWith(
        estado:
        EstadoTarea.completada,
        limpiarFechaLimite:
        true,
      );

      try {
        await _tareaRepository
            .actualizar(
          actualizada,
        );

        if (tarea.id != null) {
          await _notificacionService
              .cancelarParaTarea(
            tarea.id!,
          );
        }

        huboCambios = true;

        debugPrint(
          'TAREA CÍCLICA COMPLETADA '
              'AUTOMÁTICAMENTE: '
              '${tarea.titulo}',
        );
      } catch (e) {
        debugPrint(
          'ERROR COMPLETANDO '
              'TAREA CÍCLICA '
              '${tarea.id}: $e',
        );
      }
    }

    return huboCambios;
  }

  // =========================================================
  // RETROALIMENTACIÓN
  // =========================================================

  Future<bool> guardarRetroalimentacion({
    required Tarea tarea,
    required String retroalimentacion,
  }) async {
    _mensajeError = null;

    if (tarea.id == null) {
      _mensajeError =
      'La tarea no es válida.';

      notifyListeners();
      return false;
    }

    final texto =
    retroalimentacion.trim();

    if (texto.isEmpty) {
      _mensajeError =
      'Escribe una retroalimentación.';

      notifyListeners();
      return false;
    }

    try {
      final filas =
      await _tareaRepository
          .guardarRetroalimentacion(
        idTarea: tarea.id!,
        retroalimentacion: texto,
      );

      if (filas == 0) {
        _mensajeError =
        'No se encontró la tarea '
            'que intentas actualizar.';

        notifyListeners();
        return false;
      }

      await cargar();

      return true;
    } catch (e) {
      debugPrint(
        'ERROR GUARDANDO '
            'RETROALIMENTACION: $e',
      );

      _mensajeError =
      'No se pudo guardar '
          'la retroalimentación.';

      notifyListeners();
      return false;
    }
  }

  // =========================================================
  // CARGAR TAREAS
  // =========================================================

  Future<void> cargar() async {
    _cargando = true;
    _mensajeError = null;

    notifyListeners();

    try {
      // Primero revisamos TODAS las tareas activas del usuario,
      // para que una tarea cíclica finalizada se complete aunque
      // haya filtros aplicados en pantalla.
      final todas =
      await _tareaRepository
          .obtenerPorUsuario(
        idUsuario,
      );

      await _completarCiclicasFinalizadas(
        todas,
      );

      // Luego aplicamos los filtros actuales de la vista.
      _tareas =
      await _tareaRepository
          .buscarYFiltrar(
        idUsuario: idUsuario,
        texto: _textoBusqueda,
        idCategoria:
        _idCategoriaFiltro,
        prioridad:
        _prioridadFiltro,
        estado:
        _estadoFiltro,
      );
    } catch (e) {
      debugPrint(
        'ERROR CARGANDO TAREAS: $e',
      );

      _mensajeError =
      'No se pudieron cargar '
          'las tareas.';
    } finally {
      _cargando = false;

      notifyListeners();
    }
  }

  // =========================================================
  // BÚSQUEDA
  // =========================================================

  Future<void> buscar(
      String texto,
      ) async {
    _textoBusqueda =
        texto.trim();

    await cargar();
  }

  // =========================================================
  // FILTROS
  // =========================================================

  Future<void> filtrar({
    int? idCategoria,
    Prioridad? prioridad,
    EstadoTarea? estado,
    bool limpiarCategoria = false,
    bool limpiarPrioridad = false,
    bool limpiarEstado = false,
  }) async {
    if (idCategoria != null) {
      _idCategoriaFiltro =
          idCategoria;
    }

    if (limpiarCategoria) {
      _idCategoriaFiltro = null;
    }

    if (prioridad != null) {
      _prioridadFiltro =
          prioridad;
    }

    if (limpiarPrioridad) {
      _prioridadFiltro = null;
    }

    if (estado != null) {
      _estadoFiltro =
          estado;
    }

    if (limpiarEstado) {
      _estadoFiltro = null;
    }

    await cargar();
  }

  // =========================================================
  // NOTIFICACIONES
  // =========================================================

  Future<void> _sincronizarNotificacion(
      Tarea tarea,
      ) async {
    if (tarea.id == null) {
      return;
    }

    if (_notificacionesActivas &&
        tarea.estado ==
            EstadoTarea.pendiente) {
      // El servicio debe decidir:
      //
      // Tarea normal -> fechaLimite
      // Tarea cíclica -> repetirHasta
      await _notificacionService
          .programarParaTarea(
        tarea,
      );
    } else {
      await _notificacionService
          .cancelarParaTarea(
        tarea.id!,
      );
    }
  }

  Future<void>
  alternarNotificacionesGlobales(
      bool activas,
      ) async {
    _notificacionesActivas =
        activas;

    await _usuarioRepository
        .alternarNotificaciones(
      idUsuario,
      activas,
    );

    for (final tarea in _tareas) {
      await _sincronizarNotificacion(
        tarea,
      );
    }

    notifyListeners();
  }

  // =========================================================
  // CREAR TAREA
  // =========================================================

  Future<bool> crear({
    required String titulo,
    String? descripcion,

    // Fecha de inicio general.
    required DateTime fechaInicio,

    // SOLO para tarea normal.
    DateTime? fechaLimite,

    required Prioridad prioridad,

    int? idCategoria,

    TipoRepeticion repeticion =
        TipoRepeticion.ninguna,

    // SOLO para tarea cíclica.
    DateTime? fechaInicioRepeticion,

    // Fecha de finalización del ciclo.
    DateTime? repetirHasta,
  }) async {
    _mensajeError = null;

    final tituloLimpio =
    titulo.trim();

    final descripcionLimpia =
    descripcion?.trim();

    // =======================================================
    // TÍTULO
    // =======================================================

    if (tituloLimpio.isEmpty) {
      _mensajeError =
      'El título no puede estar vacío.';

      notifyListeners();
      return false;
    }

    // =======================================================
    // FECHA DE INICIO GENERAL
    // =======================================================

    final hoy =
    _soloFecha(
      DateTime.now(),
    );

    final inicioGeneral =
    _soloFecha(
      fechaInicio,
    );

    // HOY ES VÁLIDO.
    // Solo se rechazan fechas ANTERIORES a hoy.
    if (inicioGeneral.isBefore(
      hoy,
    )) {
      _mensajeError =
      'La fecha de inicio no puede '
          'ser anterior a hoy.';

      notifyListeners();
      return false;
    }

    // =======================================================
    // TAREA NORMAL
    // =======================================================

    if (repeticion ==
        TipoRepeticion.ninguna) {
      if (fechaLimite == null) {
        _mensajeError =
        'Selecciona una fecha límite.';

        notifyListeners();
        return false;
      }

      final limite =
      _soloFecha(
        fechaLimite,
      );

      // Se permite:
      // inicio = hoy
      // límite = hoy
      if (limite.isBefore(
        inicioGeneral,
      )) {
        _mensajeError =
        'La fecha límite no puede '
            'ser anterior a la fecha '
            'de inicio.';

        notifyListeners();
        return false;
      }
    }

    // =======================================================
    // TAREA CÍCLICA
    // =======================================================

    else {
      if (fechaInicioRepeticion ==
          null) {
        _mensajeError =
        'Selecciona la fecha de '
            'inicio de la repetición.';

        notifyListeners();
        return false;
      }

      if (repetirHasta == null) {
        _mensajeError =
        'Selecciona la fecha de '
            'finalización.';

        notifyListeners();
        return false;
      }

      final inicioCiclo =
      _soloFecha(
        fechaInicioRepeticion,
      );

      final finCiclo =
      _soloFecha(
        repetirHasta,
      );

      // HOY ES VÁLIDO TAMBIÉN PARA LA REPETICIÓN.
      if (inicioCiclo.isBefore(
        hoy,
      )) {
        _mensajeError =
        'La fecha de inicio de la '
            'repetición no puede ser '
            'anterior a hoy.';

        notifyListeners();
        return false;
      }

      // La fecha final puede ser el mismo día.
      if (finCiclo.isBefore(
        inicioCiclo,
      )) {
        _mensajeError =
        'La fecha de finalización '
            'no puede ser anterior a '
            'la fecha de inicio.';

        notifyListeners();
        return false;
      }
    }

    // =======================================================
    // GUARDAR
    // =======================================================

    try {
      late final Tarea tarea;

      // =====================================================
      // NORMAL
      // =====================================================

      if (repeticion ==
          TipoRepeticion.ninguna) {
        tarea = Tarea(
          titulo:
          tituloLimpio,

          descripcion:
          descripcionLimpia,

          fechaInicio:
          inicioGeneral
              .toIso8601String(),

          fechaLimite:
          _finDelDia(
            fechaLimite!,
          ).toIso8601String(),

          prioridad:
          prioridad,

          idUsuario:
          idUsuario,

          idCategoria:
          idCategoria,

          repeticion:
          TipoRepeticion
              .ninguna,

          fechaInicioRepeticion:
          null,

          repetirHasta:
          null,

          retroalimentacion:
          null,
        );
      }

      // =====================================================
      // CÍCLICA
      // =====================================================

      else {
        final inicioCiclo =
        _soloFecha(
          fechaInicioRepeticion!,
        );

        final finCiclo =
        _finDelDia(
          repetirHasta!,
        );

        tarea = Tarea(
          titulo:
          tituloLimpio,

          descripcion:
          descripcionLimpia,

          // Fecha general de inicio.
          fechaInicio:
          inicioGeneral
              .toIso8601String(),

          // IMPORTANTE:
          // Las tareas cíclicas NO tienen fecha límite.
          fechaLimite:
          null,

          prioridad:
          prioridad,

          idUsuario:
          idUsuario,

          idCategoria:
          idCategoria,

          repeticion:
          repeticion,

          fechaInicioRepeticion:
          inicioCiclo
              .toIso8601String(),

          // Fecha de finalización del ciclo.
          repetirHasta:
          finCiclo
              .toIso8601String(),

          retroalimentacion:
          null,
        );
      }

      final id =
      await _tareaRepository
          .crear(
        tarea,
      );

      final tareaGuardada =
      tarea.copyWith(
        id: id,
      );

      await _sincronizarNotificacion(
        tareaGuardada,
      );

      await cargar();

      return true;
    } catch (e, stackTrace) {
      debugPrint(
        'ERROR CREANDO TAREA: $e',
      );

      debugPrint(
        'STACKTRACE CREANDO TAREA: '
            '$stackTrace',
      );

      _mensajeError =
      'No se pudo crear la tarea. '
          'Intenta nuevamente.';

      notifyListeners();

      return false;
    }
  }

  // =========================================================
  // ACTUALIZAR TAREA
  // =========================================================

  Future<bool> actualizar(
      Tarea tarea,
      ) async {
    _mensajeError = null;

    if (tarea.titulo
        .trim()
        .isEmpty) {
      _mensajeError =
      'El título no puede estar vacío.';

      notifyListeners();
      return false;
    }

    // =======================================================
    // FECHA DE INICIO GENERAL
    // =======================================================

    if (tarea.fechaInicio == null ||
        tarea.fechaInicio!
            .trim()
            .isEmpty) {
      _mensajeError =
      'La tarea necesita una '
          'fecha de inicio.';

      notifyListeners();
      return false;
    }

    final inicioGeneral =
    DateTime.tryParse(
      tarea.fechaInicio!,
    );

    if (inicioGeneral == null) {
      _mensajeError =
      'La fecha de inicio '
          'no es válida.';

      notifyListeners();
      return false;
    }

    // =======================================================
    // TAREA NORMAL
    // =======================================================

    if (tarea.repeticion ==
        TipoRepeticion.ninguna) {
      if (tarea.fechaLimite == null ||
          tarea.fechaLimite!
              .trim()
              .isEmpty) {
        _mensajeError =
        'La tarea normal necesita '
            'una fecha límite.';

        notifyListeners();
        return false;
      }

      final limite =
      DateTime.tryParse(
        tarea.fechaLimite!,
      );

      if (limite == null) {
        _mensajeError =
        'La fecha límite '
            'no es válida.';

        notifyListeners();
        return false;
      }

      if (_soloFecha(limite)
          .isBefore(
        _soloFecha(
          inicioGeneral,
        ),
      )) {
        _mensajeError =
        'La fecha límite no puede '
            'ser anterior a la fecha '
            'de inicio.';

        notifyListeners();
        return false;
      }

      // Una tarea normal no conserva información
      // de repetición.
      tarea = tarea.copyWith(
        limpiarFechaInicioRepeticion:
        true,
        limpiarRepetirHasta:
        true,
      );
    }

    // =======================================================
    // TAREA CÍCLICA
    // =======================================================

    else {
      if (tarea.fechaInicioRepeticion ==
          null ||
          tarea.fechaInicioRepeticion!
              .trim()
              .isEmpty) {
        _mensajeError =
        'La tarea cíclica necesita '
            'una fecha de inicio de '
            'repetición.';

        notifyListeners();
        return false;
      }

      if (tarea.repetirHasta == null ||
          tarea.repetirHasta!
              .trim()
              .isEmpty) {
        _mensajeError =
        'La tarea cíclica necesita '
            'una fecha de finalización.';

        notifyListeners();
        return false;
      }

      final inicioCiclo =
      DateTime.tryParse(
        tarea.fechaInicioRepeticion!,
      );

      final finCiclo =
      DateTime.tryParse(
        tarea.repetirHasta!,
      );

      if (inicioCiclo == null ||
          finCiclo == null) {
        _mensajeError =
        'Las fechas de la tarea '
            'cíclica no son válidas.';

        notifyListeners();
        return false;
      }

      if (_soloFecha(finCiclo)
          .isBefore(
        _soloFecha(
          inicioCiclo,
        ),
      )) {
        _mensajeError =
        'La fecha de finalización '
            'no puede ser anterior a '
            'la fecha de inicio.';

        notifyListeners();
        return false;
      }

      // Una tarea cíclica nunca debe tener fechaLimite.
      tarea = tarea.copyWith(
        limpiarFechaLimite:
        true,
      );
    }

    // =======================================================
    // GUARDAR ACTUALIZACIÓN
    // =======================================================

    try {
      await _tareaRepository
          .actualizar(
        tarea,
      );

      await _sincronizarNotificacion(
        tarea,
      );

      await cargar();

      return true;
    } catch (e, stackTrace) {
      debugPrint(
        'ERROR ACTUALIZANDO TAREA: $e',
      );

      debugPrint(
        'STACKTRACE ACTUALIZANDO: '
            '$stackTrace',
      );

      _mensajeError =
      'No se pudo actualizar '
          'la tarea. '
          'Intenta nuevamente.';

      notifyListeners();

      return false;
    }
  }

  // =========================================================
  // ELIMINAR / PAPELERA
  // =========================================================

  Future<bool> eliminar(
      int id,
      ) async {
    _mensajeError = null;

    try {
      await _tareaRepository
          .eliminar(
        id,
      );

      await _notificacionService
          .cancelarParaTarea(
        id,
      );

      await cargar();

      return true;
    } catch (e) {
      debugPrint(
        'ERROR ELIMINANDO TAREA: $e',
      );

      _mensajeError =
      'No se pudo eliminar '
          'la tarea. '
          'Intenta nuevamente.';

      notifyListeners();

      return false;
    }
  }

  // =========================================================
  // COMPLETAR / DESCOMPLETAR
  // =========================================================

  Future<bool> alternarCompletada(
      Tarea tarea,
      ) async {
    final nuevoEstado =
    tarea.estado ==
        EstadoTarea.completada
        ? EstadoTarea.pendiente
        : EstadoTarea.completada;

    final tareaActualizada =
    tarea.copyWith(
      estado:
      nuevoEstado,
    );

    return actualizar(
      tareaActualizada,
    );
  }
}
