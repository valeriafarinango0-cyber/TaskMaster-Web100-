import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/notificacion.dart';
import '../models/tarea.dart';
import '../repositories/notificacion_repository.dart';

class NotificacionService {
  NotificacionService._interno();

  static final NotificacionService instancia =
  NotificacionService._interno();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  final NotificacionRepository _notificacionRepository =
  NotificacionRepository();

  bool _inicializado = false;

  // =========================================================
  // CANAL
  // =========================================================

  static const String _idCanal =
      'recordatorios_tareas';

  static const String _nombreCanal =
      'Recordatorios de tareas';

  static const String _descripcionCanal =
      'Avisos de tareas próximas a vencer, '
      'tareas atrasadas y ciclos próximos a finalizar';

  // =========================================================
  // IDs DE NOTIFICACIONES
  // =========================================================
  //
  // El recordatorio previo utiliza el id de la tarea.
  //
  // La notificación de atraso utiliza otro id para evitar
  // que una notificación reemplace a la otra.
  // =========================================================

  int _idRecordatorio(
      int idTarea,
      ) {
    return idTarea;
  }

  int _idAtrasada(
      int idTarea,
      ) {
    return 1000000 + idTarea;
  }

  // =========================================================
  // INICIALIZAR
  // =========================================================

  Future<void> inicializar() async {
    // Los navegadores no permiten recordatorios locales programados
    // equivalentes a Android. La app web conserva las tareas sin fallar.
    if (kIsWeb) return;
    if (_inicializado) {
      return;
    }

    tz_data.initializeTimeZones();

    tz.setLocalLocation(
      tz.getLocation(
        'America/Guayaquil',
      ),
    );

    const configuracionAndroid =
    AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const configuracion =
    InitializationSettings(
      android: configuracionAndroid,
    );

    await _plugin.initialize(
      settings: configuracion,
    );

    _inicializado = true;
  }

  // =========================================================
  // PERMISOS
  // =========================================================

  Future<void> solicitarPermisos() async {
    // Los navegadores no permiten recordatorios locales programados
    // equivalentes a Android. La app web conserva las tareas sin fallar.
    if (kIsWeb) return;
    await inicializar();

    await _plugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // =========================================================
  // PROGRAMAR RECORDATORIO
  // =========================================================

  Future<void> programarParaTarea(
      Tarea tarea,
      ) async {
    // Los navegadores no permiten recordatorios locales programados
    // equivalentes a Android. La app web conserva las tareas sin fallar.
    if (kIsWeb) return;
    await inicializar();

    if (tarea.id == null) {
      return;
    }

    final idTarea =
    tarea.id!;

    // =======================================================
    // CANCELAR SOLO RECORDATORIO ANTERIOR
    // =======================================================
    //
    // NO eliminamos el registro "atrasada".
    // =======================================================

    await cancelarRecordatorio(
      idTarea,
    );

    // =======================================================
    // COMPLETADA
    // =======================================================

    if (tarea.estado ==
        EstadoTarea.completada) {
      return;
    }

    // =======================================================
    // FECHA OBJETIVO
    // =======================================================

    final fechaObjetivo =
    _obtenerFechaObjetivo(
      tarea,
    );

    if (fechaObjetivo == null) {
      return;
    }

    final ahora =
    DateTime.now();

    // =======================================================
    // SI YA VENCIÓ
    // =======================================================

    if (!fechaObjetivo.isAfter(
      ahora,
    )) {
      // Solo las tareas normales
      // pueden quedar atrasadas.
      if (tarea.repeticion ==
          TipoRepeticion.ninguna) {
        await verificarTareaAtrasada(
          tarea,
        );
      }

      return;
    }

    // =======================================================
    // 24 HORAS ANTES
    // =======================================================

    var fechaProgramada =
    fechaObjetivo.subtract(
      const Duration(
        hours: 24,
      ),
    );

    // =======================================================
    // MENOS DE 24 HORAS
    // =======================================================
    //
    // Para poder avisar igualmente,
    // programamos la notificación unos segundos después.
    //
    // Esto también permite probarla fácilmente.
    // =======================================================

    if (!fechaProgramada.isAfter(
      ahora,
    )) {
      fechaProgramada =
          ahora.add(
            const Duration(
              seconds: 10,
            ),
          );
    }

    // =======================================================
    // TIPO DE TAREA
    // =======================================================

    final esCiclica =
        tarea.repeticion !=
            TipoRepeticion.ninguna;

    final tituloNotificacion =
    esCiclica
        ? 'Tarea cíclica próxima a finalizar'
        : 'Tarea próxima a vencer';

    final cuerpoNotificacion =
    esCiclica
        ? '"${tarea.titulo}" está cerca de su fecha de finalización.'
        : '"${tarea.titulo}" está cerca de su fecha límite.';

    // =======================================================
    // PROGRAMAR EN ANDROID
    // =======================================================

    await _plugin.zonedSchedule(
      id:
      _idRecordatorio(
        idTarea,
      ),
      title:
      tituloNotificacion,
      body:
      cuerpoNotificacion,
      scheduledDate:
      tz.TZDateTime.from(
        fechaProgramada,
        tz.local,
      ),
      notificationDetails:
      const NotificationDetails(
        android:
        AndroidNotificationDetails(
          _idCanal,
          _nombreCanal,
          channelDescription:
          _descripcionCanal,
          importance:
          Importance.high,
          priority:
          Priority.high,
        ),
      ),
      androidScheduleMode:
      AndroidScheduleMode
          .inexactAllowWhileIdle,
    );

    // =======================================================
    // GUARDAR REGISTRO
    // =======================================================

    await _notificacionRepository.crear(
      Notificacion(
        idTarea:
        idTarea,
        fechaProgramada:
        fechaProgramada
            .toIso8601String(),
        tipo:
        'recordatorio',
      ),
    );
  }

  // =========================================================
  // VERIFICAR TAREA ATRASADA
  // =========================================================
  //
  // SOLO se aplica a tareas normales.
  //
  // Las tareas cíclicas utilizan repetirHasta y se completan
  // automáticamente cuando termina su ciclo.
  // =========================================================

  Future<void> verificarTareaAtrasada(
      Tarea tarea,
      ) async {
    // Los navegadores no permiten recordatorios locales programados
    // equivalentes a Android. La app web conserva las tareas sin fallar.
    if (kIsWeb) return;
    await inicializar();

    if (tarea.id == null) {
      return;
    }

    // =======================================================
    // NO ES NORMAL
    // =======================================================

    if (tarea.repeticion !=
        TipoRepeticion.ninguna) {
      return;
    }

    // =======================================================
    // YA COMPLETADA
    // =======================================================

    if (tarea.estado ==
        EstadoTarea.completada) {
      return;
    }

    // =======================================================
    // FECHA LÍMITE
    // =======================================================

    final fechaLimiteIso =
        tarea.fechaLimite;

    if (fechaLimiteIso == null ||
        fechaLimiteIso
            .trim()
            .isEmpty) {
      return;
    }

    final fechaLimite =
    DateTime.tryParse(
      fechaLimiteIso,
    );

    if (fechaLimite == null) {
      return;
    }

    // Todavía no está atrasada.
    if (DateTime.now().isBefore(
      fechaLimite,
    )) {
      return;
    }

    // =======================================================
    // COMPROBAR SI YA AVISAMOS
    // =======================================================

    final yaExiste =
    await _notificacionRepository
        .existePorTareaYTipo(
      idTarea:
      tarea.id!,
      tipo:
      'atrasada',
    );

    if (yaExiste) {
      return;
    }

    // =======================================================
    // MOSTRAR NOTIFICACIÓN INMEDIATA
    // =======================================================

    await _plugin.show(
      id:
      _idAtrasada(
        tarea.id!,
      ),
      title:
      'Tarea atrasada',
      body:
      '"${tarea.titulo}" ya superó su fecha límite.',
      notificationDetails:
      const NotificationDetails(
        android:
        AndroidNotificationDetails(
          _idCanal,
          _nombreCanal,
          channelDescription:
          _descripcionCanal,
          importance:
          Importance.high,
          priority:
          Priority.high,
        ),
      ),
    );

    // =======================================================
    // REGISTRAR QUE YA SE MOSTRÓ
    // =======================================================

    await _notificacionRepository.crear(
      Notificacion(
        idTarea:
        tarea.id!,
        fechaProgramada:
        DateTime.now()
            .toIso8601String(),
        tipo:
        'atrasada',
      ),
    );
  }

  // =========================================================
  // VERIFICAR VARIAS TAREAS ATRASADAS
  // =========================================================

  Future<void> verificarTareasAtrasadas(
      List<Tarea> tareas,
      ) async {
    // Los navegadores no permiten recordatorios locales programados
    // equivalentes a Android. La app web conserva las tareas sin fallar.
    if (kIsWeb) return;
    for (final tarea in tareas) {
      await verificarTareaAtrasada(
        tarea,
      );
    }
  }

  // =========================================================
  // OBTENER FECHA OBJETIVO
  // =========================================================

  DateTime? _obtenerFechaObjetivo(
      Tarea tarea,
      ) {
    // =======================================================
    // TAREA NORMAL
    // =======================================================
    //
    // fechaInicio
    // fechaLimite
    // =======================================================

    if (tarea.repeticion ==
        TipoRepeticion.ninguna) {
      final valor =
          tarea.fechaLimite;

      if (valor == null ||
          valor.trim().isEmpty) {
        return null;
      }

      return DateTime.tryParse(
        valor,
      );
    }

    // =======================================================
    // TAREA CÍCLICA
    // =======================================================
    //
    // fechaInicio
    // fechaInicioRepeticion
    // repetirHasta
    //
    // NO utiliza fechaLimite.
    // =======================================================

    final valor =
        tarea.repetirHasta;

    if (valor == null ||
        valor.trim().isEmpty) {
      return null;
    }

    return DateTime.tryParse(
      valor,
    );
  }

  // =========================================================
  // CANCELAR SOLO RECORDATORIO
  // =========================================================

  Future<void> cancelarRecordatorio(
      int idTarea,
      ) async {
    // Los navegadores no permiten recordatorios locales programados
    // equivalentes a Android. La app web conserva las tareas sin fallar.
    if (kIsWeb) return;
    await inicializar();

    await _plugin.cancel(
      id:
      _idRecordatorio(
        idTarea,
      ),
    );

    await _notificacionRepository
        .eliminarPorTareaYTipo(
      idTarea:
      idTarea,
      tipo:
      'recordatorio',
    );
  }

  // =========================================================
  // CANCELAR AVISO DE ATRASO
  // =========================================================

  Future<void> cancelarAvisoAtrasada(
      int idTarea,
      ) async {
    // Los navegadores no permiten recordatorios locales programados
    // equivalentes a Android. La app web conserva las tareas sin fallar.
    if (kIsWeb) return;
    await inicializar();

    await _plugin.cancel(
      id:
      _idAtrasada(
        idTarea,
      ),
    );

    await _notificacionRepository
        .eliminarPorTareaYTipo(
      idTarea:
      idTarea,
      tipo:
      'atrasada',
    );
  }

  // =========================================================
  // CANCELAR TODO PARA UNA TAREA
  // =========================================================
  //
  // Se usa cuando:
  //
  // - se elimina la tarea;
  // - se completa;
  // - ya no debe existir ningún aviso.
  // =========================================================

  Future<void> cancelarParaTarea(
      int idTarea,
      ) async {
    // Los navegadores no permiten recordatorios locales programados
    // equivalentes a Android. La app web conserva las tareas sin fallar.
    if (kIsWeb) return;
    await inicializar();

    await _plugin.cancel(
      id:
      _idRecordatorio(
        idTarea,
      ),
    );

    await _plugin.cancel(
      id:
      _idAtrasada(
        idTarea,
      ),
    );

    await _notificacionRepository
        .eliminarPorTarea(
      idTarea,
    );
  }
}