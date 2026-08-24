import '../models/tarea.dart';

class ChatbotService {
  String responder(
      String mensaje,
      List<Tarea> tareas, [
        List<Tarea> papelera = const [],
      ]) {
    final texto = _normalizar(mensaje);
    final ahora = DateTime.now();

    // =========================================================
    // SALUDOS
    // =========================================================
    if (_contieneAlguno(texto, [
      'hola',
      'buenas',
      'buenos dias',
      'buenas tardes',
      'buenas noches',
    ])) {
      return '¡Hola! Soy el asistente de TaskMaster. '
          'Puedo ayudarte a revisar y organizar tus tareas.';
    }

    // =========================================================
    // AYUDA
    // =========================================================
    if (_contieneAlguno(texto, [
      'ayuda',
      'que puedes hacer',
      'que preguntas',
      'que puedo preguntar',
      'como puedes ayudarme',
    ])) {
      return '''
Puedes preguntarme, por ejemplo:

• ¿Cuántas tareas tengo?
• ¿Qué tareas tengo hoy?
• ¿Qué tareas tengo mañana?
• ¿Qué tareas tengo esta semana?
• ¿Qué tareas están pendientes?
• ¿Qué tareas he completado?
• ¿Tengo tareas vencidas?
• ¿Qué tareas vencen primero?
• ¿Cuál es mi próxima tarea?
• ¿Cuáles son de prioridad alta?
• ¿Cuáles son de prioridad media?
• ¿Cuáles son de prioridad baja?
• ¿Cuál es la fecha límite de mis tareas?
• ¿Qué tareas cíclicas tengo?
• ¿Qué porcentaje he completado?
• ¿Qué debería hacer primero?
• Busca la tarea Matemáticas
• ¿Cuántas tareas tengo en la papelera?
• ¿Qué tareas eliminé?
• ¿Cuáles están en la papelera?
''';
    }

    // =========================================================
    // PAPELERA
    // =========================================================
    if (_esPreguntaPapelera(texto)) {
      return _responderPapelera(
        texto,
        papelera,
      );
    }

    // =========================================================
    // SIN TAREAS ACTIVAS
    // =========================================================
    if (tareas.isEmpty) {
      return 'Todavía no tienes tareas activas registradas.';
    }

    // =========================================================
    // MAÑANA
    // =========================================================
    if (texto.contains('manana')) {
      final manana = DateTime(
        ahora.year,
        ahora.month,
        ahora.day + 1,
      );

      final lista = tareas.where((t) {
        return t.estado == EstadoTarea.pendiente &&
            _tareaOcurreEnFecha(
              t,
              manana,
            );
      }).toList();

      return _respuestaLista(
        lista,
        vacio: 'No tienes tareas pendientes para mañana.',
        encabezado: 'Tareas para mañana',
        mostrarFecha: true,
      );
    }

    // =========================================================
    // HOY
    // =========================================================
    if (texto.contains('hoy')) {
      final lista = tareas.where((t) {
        return t.estado == EstadoTarea.pendiente &&
            _tareaOcurreEnFecha(
              t,
              ahora,
            );
      }).toList();

      return _respuestaLista(
        lista,
        vacio: 'No tienes tareas pendientes para hoy.',
        encabezado: 'Tareas para hoy',
        mostrarFecha: false,
      );
    }

    // =========================================================
    // ESTA SEMANA
    // =========================================================
    if (_contieneAlguno(texto, [
      'esta semana',
      'semana',
      'proximos 7 dias',
    ])) {
      final inicio = DateTime(
        ahora.year,
        ahora.month,
        ahora.day,
      );

      final fin = inicio.add(
        const Duration(days: 7),
      );

      final lista = tareas.where((t) {
        if (t.estado != EstadoTarea.pendiente) {
          return false;
        }

        if (t.repeticion != TipoRepeticion.ninguna) {
          return _tareaOcurreEntre(
            t,
            inicio,
            fin,
          );
        }

        final fecha = _fechaLimite(t);

        if (fecha == null) {
          return false;
        }

        return !fecha.isBefore(inicio) &&
            fecha.isBefore(fin);
      }).toList();

      lista.sort(_compararPorFechaRelevante);

      return _respuestaLista(
        lista,
        vacio:
        'No tienes tareas pendientes para los próximos 7 días.',
        encabezado: 'Tareas de esta semana',
        mostrarFecha: true,
      );
    }

    // =========================================================
    // VENCIDAS / ATRASADAS
    // Solo aplica a tareas normales con fecha límite.
    // Las cíclicas se controlan por fecha de finalización.
    // =========================================================
    if (_contieneAlguno(texto, [
      'vencida',
      'vencidas',
      'atrasada',
      'atrasadas',
      'retrasada',
      'retrasadas',
    ])) {
      final inicioHoy = DateTime(
        ahora.year,
        ahora.month,
        ahora.day,
      );

      final lista = tareas.where((t) {
        if (t.estado != EstadoTarea.pendiente) {
          return false;
        }

        if (t.repeticion != TipoRepeticion.ninguna) {
          return false;
        }

        final fecha = _fechaLimite(t);

        return fecha != null &&
            fecha.isBefore(inicioHoy);
      }).toList();

      lista.sort(_compararPorFechaRelevante);

      return _respuestaLista(
        lista,
        vacio: 'No tienes tareas vencidas.',
        encabezado: 'Tareas vencidas',
        mostrarFecha: true,
      );
    }

    // =========================================================
    // QUÉ HACER PRIMERO / MÁS URGENTE
    // =========================================================
    if (_contieneAlguno(texto, [
      'que hago primero',
      'que hacer primero',
      'que deberia hacer primero',
      'mas urgente',
      'mas importante',
      'priorizar',
      'priorizo',
    ])) {
      final pendientes = tareas
          .where(
            (t) => t.estado == EstadoTarea.pendiente,
      )
          .toList();

      if (pendientes.isEmpty) {
        return 'No tienes tareas pendientes. ¡Buen trabajo!';
      }

      pendientes.sort((a, b) {
        final prioridadA =
        _pesoPrioridad(a.prioridad);

        final prioridadB =
        _pesoPrioridad(b.prioridad);

        if (prioridadA != prioridadB) {
          return prioridadB.compareTo(
            prioridadA,
          );
        }

        return _compararPorFechaRelevante(a, b);
      });

      final tarea = pendientes.first;

      return 'Te recomiendo empezar por "${tarea.titulo}".\n\n'
          'Prioridad: ${tarea.prioridad.valor}\n'
          '${_descripcionFecha(tarea)}';
    }

    // =========================================================
    // PRÓXIMA TAREA
    // =========================================================
    if (_contieneAlguno(texto, [
      'proxima tarea',
      'siguiente tarea',
      'vence primero',
      'vence antes',
      'mas cercana',
    ])) {
      final pendientes = tareas
          .where(
            (t) => t.estado == EstadoTarea.pendiente,
      )
          .toList();

      pendientes.sort(_compararPorFechaRelevante);

      if (pendientes.isEmpty) {
        return 'No tienes tareas pendientes.';
      }

      final tarea = pendientes.first;

      return 'Tu tarea más próxima es:\n\n'
          '• ${tarea.titulo}\n'
          '• Prioridad: ${tarea.prioridad.valor}\n'
          '• ${_descripcionFecha(tarea)}';
    }

    // =========================================================
    // PROGRESO
    // =========================================================
    if (_contieneAlguno(texto, [
      'progreso',
      'porcentaje',
      'avance',
      'cuanto he completado',
      'cuanto llevo',
    ])) {
      final completadas = tareas
          .where(
            (t) => t.estado == EstadoTarea.completada,
      )
          .length;

      final porcentaje =
      tareas.isEmpty
          ? 0
          : ((completadas / tareas.length) * 100)
          .round();

      return 'Has completado $completadas de '
          '${tareas.length} tareas.\n'
          'Tu progreso actual es del $porcentaje%.';
    }

    // =========================================================
    // PENDIENTES
    // =========================================================
    if (_contieneAlguno(texto, [
      'pendiente',
      'pendientes',
      'por hacer',
      'me falta',
      'me faltan',
    ])) {
      final lista = tareas
          .where(
            (t) => t.estado == EstadoTarea.pendiente,
      )
          .toList();

      return _respuestaLista(
        lista,
        vacio: 'No tienes tareas pendientes.',
        encabezado: 'Tareas pendientes',
        mostrarFecha: true,
      );
    }

    // =========================================================
    // COMPLETADAS
    // =========================================================
    if (_contieneAlguno(texto, [
      'completada',
      'completadas',
      'terminada',
      'terminadas',
      'finalizada',
      'finalizadas',
    ])) {
      final lista = tareas
          .where(
            (t) => t.estado == EstadoTarea.completada,
      )
          .toList();

      return _respuestaLista(
        lista,
        vacio:
        'Todavía no tienes tareas completadas.',
        encabezado: 'Tareas completadas',
        mostrarFecha: false,
      );
    }

    // =========================================================
    // PRIORIDAD ALTA
    // =========================================================
    if (_contieneAlguno(texto, [
      'prioridad alta',
      'alta prioridad',
      'urgentes',
      'urgente',
    ])) {
      final lista = tareas
          .where(
            (t) =>
        t.prioridad == Prioridad.alta &&
            t.estado == EstadoTarea.pendiente,
      )
          .toList();

      return _respuestaLista(
        lista,
        vacio:
        'No tienes tareas pendientes de prioridad alta.',
        encabezado: 'Prioridad alta',
        mostrarFecha: true,
      );
    }

    // =========================================================
    // PRIORIDAD MEDIA
    // =========================================================
    if (_contieneAlguno(texto, [
      'prioridad media',
      'media prioridad',
    ])) {
      final lista = tareas
          .where(
            (t) =>
        t.prioridad == Prioridad.media &&
            t.estado == EstadoTarea.pendiente,
      )
          .toList();

      return _respuestaLista(
        lista,
        vacio:
        'No tienes tareas pendientes de prioridad media.',
        encabezado: 'Prioridad media',
        mostrarFecha: true,
      );
    }

    // =========================================================
    // PRIORIDAD BAJA
    // =========================================================
    if (_contieneAlguno(texto, [
      'prioridad baja',
      'baja prioridad',
    ])) {
      final lista = tareas
          .where(
            (t) =>
        t.prioridad == Prioridad.baja &&
            t.estado == EstadoTarea.pendiente,
      )
          .toList();

      return _respuestaLista(
        lista,
        vacio:
        'No tienes tareas pendientes de prioridad baja.',
        encabezado: 'Prioridad baja',
        mostrarFecha: true,
      );
    }

    // =========================================================
    // TAREAS CÍCLICAS / RECURRENTES
    // =========================================================
    if (_contieneAlguno(texto, [
      'ciclica',
      'ciclicas',
      'recurrente',
      'recurrentes',
      'se repite',
      'se repiten',
      'repeticion',
    ])) {
      final lista = tareas
          .where(
            (t) =>
        t.repeticion != TipoRepeticion.ninguna,
      )
          .toList();

      if (lista.isEmpty) {
        return 'No tienes tareas cíclicas registradas.';
      }

      final contenido = lista.map((t) {
        var respuesta =
            '• ${t.titulo}\n'
            '  Repetición: ${t.repeticion.valor}';

        final inicio =
        _fechaInicioRepeticion(t);

        final fin =
        _fechaFinRepeticion(t);

        if (inicio != null) {
          respuesta +=
          '\n  Inicio: ${_formatearFecha(inicio)}';
        }

        if (fin != null) {
          respuesta +=
          '\n  Fin: ${_formatearFecha(fin)}';

          if (DateTime.now().isAfter(fin)) {
            respuesta +=
            '\n  Estado del ciclo: Finalizado';
          }
        }

        return respuesta;
      }).join('\n\n');

      return 'Tareas cíclicas (${lista.length}):\n\n'
          '$contenido';
    }

    // =========================================================
    // RETROALIMENTACIÓN
    // =========================================================
    if (_contieneAlguno(texto, [
      'retroalimentacion',
      'comentario',
      'comentarios',
      'feedback',
    ])) {
      final conRetroalimentacion = tareas
          .where(
            (t) =>
        t.retroalimentacion != null &&
            t.retroalimentacion!
                .trim()
                .isNotEmpty,
      )
          .toList();

      if (conRetroalimentacion.isEmpty) {
        return 'No tienes tareas con retroalimentación.';
      }

      final contenido =
      conRetroalimentacion.map((t) {
        return '• ${t.titulo}\n'
            '  ${t.retroalimentacion}';
      }).join('\n\n');

      return 'Retroalimentación de tus tareas '
          '(${conRetroalimentacion.length}):\n\n'
          '$contenido';
    }

    // =========================================================
    // FECHAS LÍMITE
    // Solo tareas normales.
    // =========================================================
    if (_contieneAlguno(texto, [
      'fecha limite',
      'fechas limite',
      'fecha de entrega',
      'cuando vence',
      'cuando vencen',
    ])) {
      final normales = tareas
          .where(
            (t) =>
        t.repeticion ==
            TipoRepeticion.ninguna &&
            _fechaLimite(t) != null,
      )
          .toList();

      if (normales.isEmpty) {
        return 'No tienes tareas normales con fecha límite.';
      }

      normales.sort(_compararPorFechaRelevante);

      final lista = normales.map((t) {
        final fecha = _fechaLimite(t);

        return '• ${t.titulo}: '
            '${fecha == null ? 'Sin fecha' : _formatearFecha(fecha)}';
      }).join('\n');

      return 'Fechas límite:\n\n$lista';
    }

    // =========================================================
    // TOTAL DE TAREAS
    // =========================================================
    if (_contieneAlguno(texto, [
      'cuantas tareas',
      'cantidad de tareas',
      'tareas tengo',
      'tareas registradas',
      'total de tareas',
    ])) {
      final pendientes = tareas
          .where(
            (t) => t.estado == EstadoTarea.pendiente,
      )
          .length;

      final completadas = tareas
          .where(
            (t) => t.estado == EstadoTarea.completada,
      )
          .length;

      final ciclicas = tareas
          .where(
            (t) =>
        t.repeticion != TipoRepeticion.ninguna,
      )
          .length;

      return 'Tienes ${tareas.length} tareas activas registradas:\n\n'
          '• $pendientes pendientes\n'
          '• $completadas completadas\n'
          '• $ciclicas cíclicas';
    }

    // =========================================================
    // BÚSQUEDA POR TÍTULO
    // =========================================================
    if (_contieneAlguno(texto, [
      'busca ',
      'buscar ',
      'encuentra ',
      'tarea ',
    ])) {
      final coincidencias = tareas.where((t) {
        final titulo = _normalizar(
          t.titulo,
        );

        return titulo
            .split(' ')
            .where(
              (palabra) => palabra.length > 2,
        )
            .any(
              (palabra) => texto.contains(
            palabra,
          ),
        );
      }).toList();

      if (coincidencias.isNotEmpty) {
        return _respuestaLista(
          coincidencias,
          vacio: '',
          encabezado:
          'Encontré estas tareas',
          mostrarFecha: true,
        );
      }
    }

    return 'No entendí completamente la pregunta. '
        'Escribe "ayuda" para ver ejemplos de lo que puedo responder.';
  }

  // =========================================================
  // PAPELERA
  // =========================================================

  bool _esPreguntaPapelera(
      String texto,
      ) {
    return _contieneAlguno(texto, [
      'papelera',
      'eliminada',
      'eliminadas',
      'eliminado',
      'eliminados',
      'borrada',
      'borradas',
      'borrado',
      'borrados',
    ]);
  }

  String _responderPapelera(
      String texto,
      List<Tarea> papelera,
      ) {
    final total = papelera.length;

    if (total == 0) {
      return 'No tienes tareas en la papelera.';
    }

    final preguntaCantidad =
    _contieneAlguno(texto, [
      'cuantas',
      'cuantos',
      'cantidad',
      'numero',
      'total',
    ]);

    final preguntaListado =
    _contieneAlguno(texto, [
      'cuales',
      'que tareas',
      'muestra',
      'muestrame',
      'lista',
      'dime',
      'nombres',
    ]);

    if (preguntaCantidad &&
        !preguntaListado) {
      return total == 1
          ? 'Tienes 1 tarea en la papelera.'
          : 'Tienes $total tareas en la papelera.';
    }

    final contenido = papelera.map((t) {
      var resultado =
          '• ${t.titulo}';

      if (t.repeticion ==
          TipoRepeticion.ninguna) {
        final fecha =
        _fechaLimite(t);

        if (fecha != null) {
          resultado +=
          '\n  Fecha límite: ${_formatearFecha(fecha)}';
        }
      } else {
        final inicio =
        _fechaInicioRepeticion(t);

        final fin =
        _fechaFinRepeticion(t);

        resultado +=
        '\n  Repetición: ${t.repeticion.valor}';

        if (inicio != null) {
          resultado +=
          '\n  Inicio: ${_formatearFecha(inicio)}';
        }

        if (fin != null) {
          resultado +=
          '\n  Fin: ${_formatearFecha(fin)}';
        }
      }

      resultado +=
      '\n  Prioridad: ${t.prioridad.valor}';

      return resultado;
    }).join('\n\n');

    if (preguntaCantidad) {
      return 'Tienes $total '
          '${total == 1 ? 'tarea' : 'tareas'} '
          'en la papelera:\n\n'
          '$contenido';
    }

    return 'Tareas en la papelera ($total):\n\n'
        '$contenido';
  }

  // =========================================================
  // FECHAS SEGURAS
  // =========================================================

  DateTime? _fechaLimite(
      Tarea tarea,
      ) {
    final valor =
        tarea.fechaLimite;

    if (valor == null ||
        valor.trim().isEmpty) {
      return null;
    }

    return DateTime.tryParse(valor);
  }

  DateTime? _fechaInicioRepeticion(
      Tarea tarea,
      ) {
    final valor =
        tarea.fechaInicioRepeticion;

    if (valor == null ||
        valor.trim().isEmpty) {
      return null;
    }

    return DateTime.tryParse(valor);
  }

  DateTime? _fechaFinRepeticion(
      Tarea tarea,
      ) {
    final valor =
        tarea.repetirHasta;

    if (valor == null ||
        valor.trim().isEmpty) {
      return null;
    }

    return DateTime.tryParse(valor);
  }

  DateTime? _fechaRelevante(
      Tarea tarea,
      ) {
    if (tarea.repeticion ==
        TipoRepeticion.ninguna) {
      return _fechaLimite(tarea);
    }

    final ahora = DateTime.now();

    final siguiente =
    _siguienteOcurrenciaCiclica(
      tarea,
      ahora,
    );

    return siguiente ??
        _fechaFinRepeticion(tarea) ??
        _fechaInicioRepeticion(tarea);
  }

  int _compararPorFechaRelevante(
      Tarea a,
      Tarea b,
      ) {
    final fechaA =
    _fechaRelevante(a);

    final fechaB =
    _fechaRelevante(b);

    if (fechaA == null &&
        fechaB == null) {
      return 0;
    }

    if (fechaA == null) {
      return 1;
    }

    if (fechaB == null) {
      return -1;
    }

    return fechaA.compareTo(fechaB);
  }

  String _descripcionFecha(
      Tarea tarea,
      ) {
    if (tarea.repeticion ==
        TipoRepeticion.ninguna) {
      final fecha =
      _fechaLimite(tarea);

      return fecha == null
          ? 'Fecha límite: Sin fecha'
          : 'Fecha límite: ${_formatearFecha(fecha)}';
    }

    final inicio =
    _fechaInicioRepeticion(tarea);

    final fin =
    _fechaFinRepeticion(tarea);

    if (inicio == null ||
        fin == null) {
      return 'Tarea cíclica: período incompleto';
    }

    return 'Ciclo: ${_formatearFecha(inicio)} '
        '→ ${_formatearFecha(fin)}';
  }

  // =========================================================
  // RECURRENCIA
  // =========================================================

  bool _tareaOcurreEnFecha(
      Tarea tarea,
      DateTime fecha,
      ) {
    if (tarea.repeticion ==
        TipoRepeticion.ninguna) {
      final limite =
      _fechaLimite(tarea);

      return limite != null &&
          _mismoDia(
            limite,
            fecha,
          );
    }

    final inicio =
    _fechaInicioRepeticion(tarea);

    final fin =
    _fechaFinRepeticion(tarea);

    if (inicio == null ||
        fin == null) {
      return false;
    }

    final dia = DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
    );

    final inicioDia = DateTime(
      inicio.year,
      inicio.month,
      inicio.day,
    );

    final finDia = DateTime(
      fin.year,
      fin.month,
      fin.day,
    );

    if (dia.isBefore(inicioDia) ||
        dia.isAfter(finDia)) {
      return false;
    }

    switch (tarea.repeticion) {
      case TipoRepeticion.diaria:
        return true;

      case TipoRepeticion.semanal:
        final diferencia =
            dia.difference(inicioDia).inDays;

        return diferencia % 7 == 0;

      case TipoRepeticion.mensual:
        return dia.day == inicioDia.day ||
            _esUltimoDiaCompatible(
              inicioDia,
              dia,
            );

      case TipoRepeticion.ninguna:
        return false;
    }
  }

  bool _tareaOcurreEntre(
      Tarea tarea,
      DateTime inicio,
      DateTime fin,
      ) {
    var cursor = DateTime(
      inicio.year,
      inicio.month,
      inicio.day,
    );

    final limite = DateTime(
      fin.year,
      fin.month,
      fin.day,
    );

    while (cursor.isBefore(limite)) {
      if (_tareaOcurreEnFecha(
        tarea,
        cursor,
      )) {
        return true;
      }

      cursor = cursor.add(
        const Duration(days: 1),
      );
    }

    return false;
  }

  DateTime? _siguienteOcurrenciaCiclica(
      Tarea tarea,
      DateTime desde,
      ) {
    final fin =
    _fechaFinRepeticion(tarea);

    if (fin == null) {
      return null;
    }

    var cursor = DateTime(
      desde.year,
      desde.month,
      desde.day,
    );

    final finDia = DateTime(
      fin.year,
      fin.month,
      fin.day,
    );

    while (!cursor.isAfter(finDia)) {
      if (_tareaOcurreEnFecha(
        tarea,
        cursor,
      )) {
        return cursor;
      }

      cursor = cursor.add(
        const Duration(days: 1),
      );
    }

    return null;
  }

  bool _esUltimoDiaCompatible(
      DateTime inicio,
      DateTime fecha,
      ) {
    final ultimoDiaMes = DateTime(
      fecha.year,
      fecha.month + 1,
      0,
    ).day;

    if (inicio.day <= ultimoDiaMes) {
      return false;
    }

    return fecha.day == ultimoDiaMes;
  }

  // =========================================================
  // UTILIDADES
  // =========================================================

  bool _contieneAlguno(
      String texto,
      List<String> opciones,
      ) {
    return opciones.any(
      texto.contains,
    );
  }

  bool _mismoDia(
      DateTime a,
      DateTime b,
      ) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  int _pesoPrioridad(
      Prioridad prioridad,
      ) {
    switch (prioridad) {
      case Prioridad.alta:
        return 3;

      case Prioridad.media:
        return 2;

      case Prioridad.baja:
        return 1;
    }
  }

  String _respuestaLista(
      List<Tarea> lista, {
        required String vacio,
        required String encabezado,
        required bool mostrarFecha,
      }) {
    if (lista.isEmpty) {
      return vacio;
    }

    final contenido = lista.map((t) {
      var resultado =
          '• ${t.titulo}';

      if (mostrarFecha) {
        if (t.repeticion ==
            TipoRepeticion.ninguna) {
          final fecha =
          _fechaLimite(t);

          if (fecha != null) {
            resultado +=
            '\n  Fecha: ${_formatearFecha(fecha)}';
          }
        } else {
          final inicio =
          _fechaInicioRepeticion(t);

          final fin =
          _fechaFinRepeticion(t);

          resultado +=
          '\n  Repetición: ${t.repeticion.valor}';

          if (inicio != null &&
              fin != null) {
            resultado +=
            '\n  Período: ${_formatearFecha(inicio)} '
                '→ ${_formatearFecha(fin)}';
          }
        }

        resultado +=
        '\n  Prioridad: ${t.prioridad.valor}';
      }

      return resultado;
    }).join('\n\n');

    return '$encabezado (${lista.length}):\n\n'
        '$contenido';
  }

  String _normalizar(
      String texto,
      ) {
    return texto
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n')
        .replaceAll('¿', '')
        .replaceAll('?', '')
        .replaceAll('¡', '')
        .replaceAll('!', '')
        .trim();
  }

  String _formatearFecha(
      DateTime fecha,
      ) {
    final dia =
    fecha.day.toString().padLeft(
      2,
      '0',
    );

    final mes =
    fecha.month.toString().padLeft(
      2,
      '0',
    );

    return '$dia/$mes/${fecha.year}';
  }
}

