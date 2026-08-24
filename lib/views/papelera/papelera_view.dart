import 'package:flutter/material.dart';

import '../../models/tarea.dart';
import '../../repositories/tarea_repository.dart';

class PapeleraView extends StatefulWidget {
  const PapeleraView({
    super.key,
    required this.idUsuario,
  });

  final int idUsuario;

  @override
  State<PapeleraView> createState() => _PapeleraViewState();
}

class _PapeleraViewState extends State<PapeleraView> {
  final TareaRepository _repository = TareaRepository();

  List<Tarea> _tareas = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarPapelera();
  }

  Future<void> _cargarPapelera() async {
    setState(() {
      _cargando = true;
    });

    final tareas = await _repository.obtenerPapelera(
      widget.idUsuario,
    );

    if (!mounted) return;

    setState(() {
      _tareas = tareas;
      _cargando = false;
    });
  }

  Future<void> _restaurar(Tarea tarea) async {
    await _repository.restaurar(
      tarea.id!,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.restore,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'La tarea "${tarea.titulo}" fue restaurada.',
                ),
              ),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

    await _cargarPapelera();
  }

  Future<void> _eliminarDefinitivamente(
      Tarea tarea,
      ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.warning_amber_rounded,
            size: 42,
          ),
          title: const Text(
            'Eliminar definitivamente',
          ),
          content: Text(
            '¿Deseas eliminar definitivamente '
                '"${tarea.titulo}"?\n\n'
                'Esta acción no se puede deshacer.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text(
                'Cancelar',
              ),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              icon: const Icon(
                Icons.delete_forever,
              ),
              label: const Text(
                'Eliminar',
              ),
            ),
          ],
        );
      },
    );

    if (confirmar != true) {
      return;
    }

    await _repository.eliminarDefinitivamente(
      tarea.id!,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(
                Icons.delete_forever,
                color: Colors.white,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'La tarea fue eliminada definitivamente.',
                ),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );

    await _cargarPapelera();
  }

  String _formatearFecha(
      String fechaIso,
      ) {
    final fecha = DateTime.parse(
      fechaIso,
    );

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

  Color _colorPrioridad(
      Prioridad prioridad,
      ) {
    switch (prioridad) {
      case Prioridad.alta:
        return Colors.red;

      case Prioridad.media:
        return Colors.orange;

      case Prioridad.baja:
        return Colors.green;
    }
  }

  Widget _estadoVacio() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(
          32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.delete_outline,
                size: 52,
                color: Theme.of(context)
                    .colorScheme
                    .primary,
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'La papelera está vacía',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(
              'Las tareas que elimines aparecerán aquí '
                  'y podrás restaurarlas cuando quieras.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaTarea(
      Tarea tarea,
      ) {
    final descripcion =
    tarea.descripcion?.trim();

    final tieneDescripcion =
        descripcion != null &&
            descripcion.isNotEmpty;

    final tieneRetroalimentacion =
        tarea.retroalimentacion != null &&
            tarea.retroalimentacion!
                .trim()
                .isNotEmpty;

    final esCiclica =
        tarea.repeticion !=
            TipoRepeticion.ninguna;

    final fechaInicio =
    tarea.fechaInicioRepeticion != null
        ? DateTime.tryParse(
      tarea.fechaInicioRepeticion!,
    )
        : null;

    final fechaFinal =
    tarea.repetirHasta != null
        ? DateTime.tryParse(
      tarea.repetirHasta!,
    )
        : null;

    final fechaLimite =
    tarea.fechaLimite != null
        ? DateTime.tryParse(
      tarea.fechaLimite!,
    )
        : null;

    return Card(
      margin: const EdgeInsets.only(
        bottom: 16,
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(
          18,
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            // =========================
            // ENCABEZADO
            // =========================
            Row(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .errorContainer,
                    borderRadius:
                    BorderRadius.circular(
                      12,
                    ),
                  ),
                  child: Icon(
                    Icons.delete_outline,
                    color: Theme.of(context)
                        .colorScheme
                        .error,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        tarea.titulo,
                        maxLines: 2,
                        overflow:
                        TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        esCiclica
                            ? 'Tarea cíclica eliminada'
                            : 'Tarea eliminada',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                          color:
                          Theme.of(context)
                              .colorScheme
                              .error,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (tieneDescripcion) ...[
              const SizedBox(height: 16),

              Text(
                descripcion,
                maxLines: 3,
                overflow:
                TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium,
              ),
            ],

            const SizedBox(height: 18),

            // =========================
            // INFORMACIÓN
            // =========================
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!esCiclica &&
                    fechaLimite != null)
                  Chip(
                    avatar: const Icon(
                      Icons
                          .calendar_today_outlined,
                      size: 16,
                    ),
                    label: Text(
                      'Vencía: '
                          '${_formatearFecha(fechaLimite.toIso8601String())}',
                    ),
                  ),

                if (esCiclica)
                  Chip(
                    avatar: const Icon(
                      Icons.repeat,
                      size: 16,
                    ),
                    label: Text(
                      'Repetición ${tarea.repeticion.valor}',
                    ),
                  ),

                if (esCiclica &&
                    fechaInicio != null)
                  Chip(
                    avatar: const Icon(
                      Icons
                          .play_circle_outline,
                      size: 16,
                    ),
                    label: Text(
                      'Inicio: '
                          '${_formatearFecha(fechaInicio.toIso8601String())}',
                    ),
                  ),

                if (esCiclica &&
                    fechaFinal != null)
                  Chip(
                    avatar: const Icon(
                      Icons
                          .flag_circle_outlined,
                      size: 16,
                    ),
                    label: Text(
                      'Fin: '
                          '${_formatearFecha(fechaFinal.toIso8601String())}',
                    ),
                  ),

                Chip(
                  avatar: Icon(
                    Icons.flag_outlined,
                    size: 16,
                    color: _colorPrioridad(
                      tarea.prioridad,
                    ),
                  ),
                  label: Text(
                    'Prioridad ${tarea.prioridad.valor}',
                  ),
                ),

                Chip(
                  avatar: Icon(
                    tarea.estado ==
                        EstadoTarea.completada
                        ? Icons
                        .check_circle_outline
                        : Icons
                        .pending_outlined,
                    size: 16,
                  ),
                  label: Text(
                    tarea.estado.valor,
                  ),
                ),
              ],
            ),

            if (tieneRetroalimentacion) ...[
              const SizedBox(height: 16),

              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.all(
                  12,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                  borderRadius:
                  BorderRadius.circular(
                    12,
                  ),
                ),
                child: Row(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons
                          .rate_review_outlined,
                      size: 18,
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Retroalimentación',
                            style:
                            Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                              fontWeight:
                              FontWeight
                                  .bold,
                            ),
                          ),

                          const SizedBox(
                            height: 4,
                          ),

                          Text(
                            tarea
                                .retroalimentacion!,
                            maxLines: 3,
                            overflow:
                            TextOverflow
                                .ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),

            const Divider(),

            const SizedBox(height: 12),

            // =========================
            // ACCIONES
            // =========================
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _restaurar(
                        tarea,
                      );
                    },
                    icon: const Icon(
                      Icons.restore,
                    ),
                    label: const Text(
                      'Restaurar',
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: FilledButton.icon(
                    style:
                    FilledButton.styleFrom(
                      backgroundColor:
                      Theme.of(context)
                          .colorScheme
                          .error,
                      foregroundColor:
                      Theme.of(context)
                          .colorScheme
                          .onError,
                    ),
                    onPressed: () {
                      _eliminarDefinitivamente(
                        tarea,
                      );
                    },
                    icon: const Icon(
                      Icons.delete_forever,
                    ),
                    label: const Text(
                      'Eliminar',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(
      BuildContext context,
      ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Papelera',
        ),
        centerTitle: false,
      ),

      body: _cargando
          ? const Center(
        child:
        CircularProgressIndicator(),
      )
          : _tareas.isEmpty
          ? _estadoVacio()
          : RefreshIndicator(
        onRefresh:
        _cargarPapelera,
        child: ListView(
          physics:
          const AlwaysScrollableScrollPhysics(),
          padding:
          const EdgeInsets
              .fromLTRB(
            16,
            16,
            16,
            32,
          ),
          children: [
            // =========================
            // ENCABEZADO
            // =========================
            Container(
              padding:
              const EdgeInsets
                  .all(
                16,
              ),
              decoration:
              BoxDecoration(
                color: Theme.of(
                  context,
                )
                    .colorScheme
                    .surfaceContainer,
                borderRadius:
                BorderRadius
                    .circular(
                  16,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons
                        .info_outline,
                    color:
                    Theme.of(
                      context,
                    )
                        .colorScheme
                        .primary,
                  ),

                  const SizedBox(
                    width: 12,
                  ),

                  Expanded(
                    child: Text(
                      _tareas.length ==
                          1
                          ? 'Tienes 1 tarea en la papelera.'
                          : 'Tienes ${_tareas.length} tareas en la papelera.',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 18,
            ),

            for (final tarea
            in _tareas)
              _tarjetaTarea(
                tarea,
              ),
          ],
        ),
      ),
    );
  }
}