import 'package:flutter/foundation.dart';

import '../models/tarea.dart';
import '../repositories/tarea_repository.dart';

class EstadisticasViewModel extends ChangeNotifier {
  EstadisticasViewModel({
    required this.idUsuario,
    TareaRepository? tareaRepository,
  }) : _tareaRepository =
      tareaRepository ?? TareaRepository();

  final int idUsuario;

  final TareaRepository _tareaRepository;

  // =========================
  // ESTADO
  // =========================

  bool _cargando = false;

  bool get cargando => _cargando;

  String? _mensajeError;

  String? get mensajeError =>
      _mensajeError;

  // =========================
  // TOTALES
  // =========================

  int _total = 0;

  int _completadas = 0;

  int get total => _total;

  int get completadas =>
      _completadas;

  int get pendientes {
    final resultado =
        _total - _completadas;

    return resultado < 0
        ? 0
        : resultado;
  }

  // =========================
  // PRODUCTIVIDAD
  // =========================

  double get porcentajeProductividad {
    if (_total <= 0) {
      return 0.0;
    }

    final porcentaje =
        _completadas / _total;

    return porcentaje.clamp(
      0.0,
      1.0,
    );
  }

  int get porcentajeEntero {
    return (
        porcentajeProductividad *
            100
    ).round();
  }

  // =========================
  // PRIORIDAD
  // =========================

  final Map<Prioridad, int>
  _porPrioridad = {
    Prioridad.alta: 0,
    Prioridad.media: 0,
    Prioridad.baja: 0,
  };

  int porPrioridad(
      Prioridad prioridad,
      ) {
    return _porPrioridad[
    prioridad
    ] ??
        0;
  }

  int get totalAlta =>
      porPrioridad(
        Prioridad.alta,
      );

  int get totalMedia =>
      porPrioridad(
        Prioridad.media,
      );

  int get totalBaja =>
      porPrioridad(
        Prioridad.baja,
      );

  // =========================
  // CARGAR ESTADÍSTICAS
  // =========================

  Future<void> cargar() async {
    _cargando = true;
    _mensajeError = null;

    notifyListeners();

    try {
      final tareas =
      await _tareaRepository
          .obtenerPorUsuario(
        idUsuario,
      );

      // =====================
      // TOTALES
      // =====================

      _total =
          tareas.length;

      _completadas =
          tareas.where(
                (tarea) {
              return tarea.estado ==
                  EstadoTarea.completada;
            },
          ).length;

      // =====================
      // REINICIAR PRIORIDADES
      // =====================

      _porPrioridad[
      Prioridad.alta
      ] = 0;

      _porPrioridad[
      Prioridad.media
      ] = 0;

      _porPrioridad[
      Prioridad.baja
      ] = 0;

      // =====================
      // CONTAR PRIORIDADES
      // =====================

      for (final tarea
      in tareas) {
        final actual =
            _porPrioridad[
            tarea.prioridad
            ] ??
                0;

        _porPrioridad[
        tarea.prioridad
        ] = actual + 1;
      }

      debugPrint(
        'ESTADISTICAS -> '
            'total=$_total, '
            'completadas=$_completadas, '
            'pendientes=$pendientes, '
            'porcentaje=$porcentajeEntero%',
      );
    } catch (e) {
      debugPrint(
        'ERROR CARGANDO '
            'ESTADISTICAS: $e',
      );

      _mensajeError =
      'No se pudieron cargar '
          'las estadísticas.';

      // Dejamos valores seguros
      // si algo falla.
      _total = 0;
      _completadas = 0;

      _porPrioridad[
      Prioridad.alta
      ] = 0;

      _porPrioridad[
      Prioridad.media
      ] = 0;

      _porPrioridad[
      Prioridad.baja
      ] = 0;
    } finally {
      _cargando = false;

      notifyListeners();
    }
  }
}