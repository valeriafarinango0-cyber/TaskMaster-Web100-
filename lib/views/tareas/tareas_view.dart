import 'package:flutter/material.dart';

import '../../models/tarea.dart';
import '../../models/usuario.dart';
import '../../theme/app_theme.dart';
import '../../viewmodels/categoria_viewmodel.dart';
import '../../viewmodels/tarea_viewmodel.dart';
import '../../widgets/mensajes.dart';
import 'retroalimentacion_view.dart';

class TareasView extends StatefulWidget {
  const TareasView({
    super.key,
    required this.usuario,
    required this.viewModel,
  });

  final Usuario usuario;
  final TareaViewModel viewModel;

  @override
  State<TareasView> createState() => _TareasViewState();
}

class _TareasViewState extends State<TareasView> {
  late final TareaViewModel _tareaViewModel = widget.viewModel;

  late final CategoriaViewModel _categoriaViewModel =
  CategoriaViewModel(
    idUsuario: widget.usuario.id!,
  );

  final TextEditingController _controladorBusqueda =
  TextEditingController();

  int? _idCategoriaFiltro;
  Prioridad? _prioridadFiltro;
  EstadoTarea? _estadoFiltro;

  @override
  void initState() {
    super.initState();

    _tareaViewModel.cargar();
    _categoriaViewModel.cargar();
  }

  @override
  void dispose() {
    _controladorBusqueda.dispose();
    _categoriaViewModel.dispose();
    super.dispose();
  }

// =========================================================
// COLOR DE PRIORIDAD
// =========================================================

  Color _colorPrioridad(Prioridad prioridad) {
    switch (prioridad) {
      case Prioridad.alta:
        return AppColors.prioridadAlta;

      case Prioridad.media:
        return AppColors.prioridadMedia;

      case Prioridad.baja:
        return AppColors.prioridadBaja;
    }
  }

// =========================================================
// FORMATEAR FECHA
// =========================================================

  String _formatearFecha(String iso) {
    final fecha = DateTime.parse(iso);

    return '${fecha.day.toString().padLeft(2, '0')}/'
        '${fecha.month.toString().padLeft(2, '0')}/'
        '${fecha.year}';
  }

  bool _esMismoDia(
      DateTime a,
      DateTime b,
      ) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

// =========================================================
// AGRUPAR TAREAS
// =========================================================

  Map<String, List<Tarea>> _agruparPorFecha(
      List<Tarea> tareas,
      ) {
    final hoy = DateTime.now();
    final inicioHoy = DateTime(
      hoy.year,
      hoy.month,
      hoy.day,
    );

    final grupos = <String, List<Tarea>>{
      'Vencidas': [],
      'Hoy': [],
      'Próximas': [],
      'Cíclicas': [],
    };

    for (final tarea in tareas) {
      if (tarea.repeticion != TipoRepeticion.ninguna) {
        grupos['Cíclicas']!.add(tarea);
        continue;
      }

      final fechaIso = tarea.fechaLimite;

      if (fechaIso == null || fechaIso.trim().isEmpty) {
        grupos['Próximas']!.add(tarea);
        continue;
      }

      final fecha = DateTime.tryParse(fechaIso);

      if (fecha == null) {
        grupos['Próximas']!.add(tarea);
        continue;
      }

      if (_esMismoDia(fecha, hoy)) {
        grupos['Hoy']!.add(tarea);
      } else if (fecha.isBefore(inicioHoy)) {
        grupos['Vencidas']!.add(tarea);
      } else {
        grupos['Próximas']!.add(tarea);
      }
    }

    grupos.removeWhere(
          (_, lista) => lista.isEmpty,
    );

    return grupos;
  }

// =========================================================
// PROGRESO DEL DÍA
// =========================================================

  (int completadas, int total) _progresoHoy() {
    final hoy = DateTime.now();

    final tareasHoy = _tareaViewModel.tareas.where(
          (tarea) {
        if (tarea.repeticion != TipoRepeticion.ninguna) {
          return false;
        }

        final fechaIso = tarea.fechaLimite;

        if (fechaIso == null) {
          return false;
        }

        final fecha = DateTime.tryParse(fechaIso);

        return fecha != null &&
            _esMismoDia(
              fecha,
              hoy,
            );
      },
    ).toList();

    final completadas = tareasHoy.where(
          (tarea) =>
      tarea.estado == EstadoTarea.completada,
    ).length;

    return (
    completadas,
    tareasHoy.length,
    );
  }

// =========================================================
// CREAR / EDITAR TAREA
// =========================================================

  Future<void> _abrirFormularioTarea({
    Tarea? tarea,
  }) async {
    await _categoriaViewModel.cargar();

    if (!mounted) {
      return;
    }

    final controladorTitulo = TextEditingController(
      text: tarea?.titulo ?? '',
    );

    final controladorDescripcion = TextEditingController(
      text: tarea?.descripcion ?? '',
    );

    DateTime? fechaInicio = tarea?.fechaInicio != null
        ? DateTime.tryParse(tarea!.fechaInicio!)
        : null;

    fechaInicio ??= tarea?.fechaInicioRepeticion != null
        ? DateTime.tryParse(tarea!.fechaInicioRepeticion!)
        : null;

    fechaInicio ??= DateTime.now();

    DateTime? fechaLimite = tarea?.fechaLimite != null
        ? DateTime.tryParse(tarea!.fechaLimite!)
        : null;

    fechaLimite ??=
        DateTime.now().add(const Duration(days: 1));

    Prioridad prioridad =
        tarea?.prioridad ?? Prioridad.media;

    int? idCategoria =
        tarea?.idCategoria;

    TipoRepeticion repeticion =
        tarea?.repeticion ??
            TipoRepeticion.ninguna;

    DateTime? fechaInicioRepeticion =
    tarea?.fechaInicioRepeticion != null
        ? DateTime.tryParse(
      tarea!.fechaInicioRepeticion!,
    )
        : null;

    DateTime? repetirHasta =
    tarea?.repetirHasta != null
        ? DateTime.tryParse(
      tarea!.repetirHasta!,
    )
        : null;

    final formKey =
    GlobalKey<FormState>();

    final guardar =
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (
              sheetContext,
              setStateSheet,
              ) {
            final esRecurrente =
                repeticion !=
                    TipoRepeticion.ninguna;

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 12,
                bottom:
                MediaQuery.of(sheetContext)
                    .viewInsets
                    .bottom +
                    20,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize:
                    MainAxisSize.min,
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 4,
                          margin:
                          const EdgeInsets.only(
                            bottom: 18,
                          ),
                          decoration:
                          BoxDecoration(
                            color: Theme.of(
                              sheetContext,
                            )
                                .colorScheme
                                .outlineVariant,
                            borderRadius:
                            BorderRadius.circular(
                              999,
                            ),
                          ),
                        ),
                      ),

                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration:
                            BoxDecoration(
                              color: Theme.of(
                                sheetContext,
                              )
                                  .colorScheme
                                  .primaryContainer,
                              borderRadius:
                              BorderRadius.circular(
                                12,
                              ),
                            ),
                            child: Icon(
                              tarea == null
                                  ? Icons.add_task
                                  : Icons
                                  .edit_calendar_outlined,
                              color: Theme.of(
                                sheetContext,
                              )
                                  .colorScheme
                                  .onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(
                            width: 12,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                              children: [
                                Text(
                                  tarea == null
                                      ? 'Nueva tarea'
                                      : 'Editar tarea',
                                  style: Theme.of(
                                    sheetContext,
                                  )
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),
                                const SizedBox(
                                  height: 2,
                                ),
                                Text(
                                  tarea == null
                                      ? 'Organiza la actividad y configura su repetición.'
                                      : 'Actualiza los datos de esta tarea.',
                                  style: Theme.of(
                                    sheetContext,
                                  )
                                      .textTheme
                                      .bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 22,
                      ),

                      TextFormField(
                        controller:
                        controladorTitulo,
                        decoration:
                        const InputDecoration(
                          labelText: 'Título',
                          hintText:
                          'Ej. Estudiar matemáticas',
                          prefixIcon:
                          Icon(Icons.title),
                          border:
                          OutlineInputBorder(),
                        ),
                        validator: (valor) {
                          if (valor == null ||
                              valor
                                  .trim()
                                  .isEmpty) {
                            return 'Ingresa un título.';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(
                        height: 14,
                      ),

                      TextFormField(
                        controller:
                        controladorDescripcion,
                        decoration:
                        const InputDecoration(
                          labelText:
                          'Descripción (opcional)',
                          hintText:
                          'Añade detalles sobre la tarea',
                          prefixIcon: Icon(
                            Icons.notes_outlined,
                          ),
                          border:
                          OutlineInputBorder(),
                          alignLabelWithHint:
                          true,
                        ),
                        minLines: 2,
                        maxLines: 4,
                      ),

                      const SizedBox(
                        height: 20,
                      ),

                      Text(
                        'Prioridad',
                        style: Theme.of(
                          sheetContext,
                        )
                            .textTheme
                            .labelLarge
                            ?.copyWith(
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                        Prioridad.values.map(
                              (p) {
                            return ChoiceChip(
                              avatar: Icon(
                                Icons
                                    .flag_outlined,
                                size: 18,
                                color:
                                _colorPrioridad(
                                  p,
                                ),
                              ),
                              label:
                              Text(p.valor),
                              selected:
                              prioridad == p,
                              onSelected: (_) {
                                setStateSheet(
                                      () {
                                    prioridad = p;
                                  },
                                );
                              },
                            );
                          },
                        ).toList(),
                      ),

                      const SizedBox(
                        height: 20,
                      ),

                      Text(
                        'Categoría',
                        style: Theme.of(
                          sheetContext,
                        )
                            .textTheme
                            .labelLarge
                            ?.copyWith(
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label:
                            const Text(
                              'Sin categoría',
                            ),
                            selected:
                            idCategoria ==
                                null,
                            onSelected: (_) {
                              setStateSheet(
                                    () {
                                  idCategoria =
                                  null;
                                },
                              );
                            },
                          ),
                          ..._categoriaViewModel
                              .categorias
                              .map(
                                (categoria) {
                              return ChoiceChip(
                                label: Text(
                                  categoria
                                      .nombre,
                                ),
                                selected:
                                idCategoria ==
                                    categoria
                                        .id,
                                onSelected: (_) {
                                  setStateSheet(
                                        () {
                                      idCategoria =
                                          categoria
                                              .id;
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 22,
                      ),

                      Container(
                        width: double.infinity,
                        padding:
                        const EdgeInsets.all(
                          16,
                        ),
                        decoration:
                        BoxDecoration(
                          color: Theme.of(
                            sheetContext,
                          )
                              .colorScheme
                              .surfaceContainerLow,
                          borderRadius:
                          BorderRadius.circular(
                            16,
                          ),
                          border: Border.all(
                            color: Theme.of(
                              sheetContext,
                            )
                                .colorScheme
                                .outlineVariant,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.repeat,
                                  color: Theme.of(
                                    sheetContext,
                                  )
                                      .colorScheme
                                      .primary,
                                ),
                                const SizedBox(
                                  width: 8,
                                ),
                                Text(
                                  'Tipo de tarea',
                                  style: Theme.of(
                                    sheetContext,
                                  )
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(
                              height: 4,
                            ),

                            Text(
                              'Una tarea normal usa fecha límite. '
                                  'Una tarea cíclica usa fecha de inicio y finalización.',
                              style: Theme.of(
                                sheetContext,
                              )
                                  .textTheme
                                  .bodySmall,
                            ),

                            const SizedBox(
                              height: 14,
                            ),

                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children:
                              TipoRepeticion
                                  .values
                                  .map(
                                    (tipo) {
                                  return ChoiceChip(
                                    label: Text(
                                      tipo.valor,
                                    ),
                                    selected:
                                    repeticion ==
                                        tipo,
                                    onSelected:
                                        (_) {
                                      setStateSheet(
                                            () {
                                          repeticion =
                                              tipo;

                                          final hoy = DateTime(
                                            DateTime.now().year,
                                            DateTime.now().month,
                                            DateTime.now().day,
                                          );

                                          if (tipo ==
                                              TipoRepeticion
                                                  .ninguna) {
                                            fechaInicioRepeticion =
                                            null;
                                            repetirHasta = null;

                                            fechaInicio ??= hoy;
                                            if (fechaInicio!
                                                .isBefore(hoy)) {
                                              fechaInicio = hoy;
                                            }

                                            fechaLimite ??=
                                                fechaInicio!.add(
                                                  const Duration(days: 1),
                                                );

                                            if (fechaLimite!
                                                .isBefore(fechaInicio!)) {
                                              fechaLimite =
                                                  fechaInicio;
                                            }
                                          } else {
                                            fechaLimite = null;

                                            fechaInicioRepeticion ??=
                                                fechaInicio ?? hoy;

                                            if (fechaInicioRepeticion!
                                                .isBefore(hoy)) {
                                              fechaInicioRepeticion =
                                                  hoy;
                                            }

                                            fechaInicio =
                                                fechaInicioRepeticion;

                                            if (repetirHasta != null &&
                                                repetirHasta!
                                                    .isBefore(
                                                  fechaInicioRepeticion!,
                                                )) {
                                              repetirHasta = null;
                                            }
                                          }
                                        },
                                      );
                                    },
                                  );
                                },
                              ).toList(),
                            ),

// =================================
// TAREA NORMAL
// FECHA DE INICIO + FECHA LÍMITE
// =================================
                            if (!esRecurrente) ...[
                              const SizedBox(
                                height: 16,
                              ),

                              Card(
                                margin: EdgeInsets.zero,
                                child: ListTile(
                                  leading: const Icon(
                                    Icons.play_circle_outline,
                                  ),
                                  title: const Text(
                                    'Fecha de inicio',
                                  ),
                                  subtitle: Text(
                                    fechaInicio == null
                                        ? 'Selecciona cuándo inicia'
                                        : _formatearFecha(
                                      fechaInicio!
                                          .toIso8601String(),
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right,
                                  ),
                                  onTap: () async {
                                    final ahora = DateTime.now();
                                    final hoy = DateTime(
                                      ahora.year,
                                      ahora.month,
                                      ahora.day,
                                    );

                                    final inicial =
                                    fechaInicio != null &&
                                        !fechaInicio!
                                            .isBefore(hoy)
                                        ? fechaInicio!
                                        : hoy;

                                    final seleccionada =
                                    await showDatePicker(
                                      context: sheetContext,
                                      initialDate: inicial,
                                      firstDate: hoy,
                                      lastDate: hoy.add(
                                        const Duration(
                                          days: 3650,
                                        ),
                                      ),
                                    );

                                    if (seleccionada != null) {
                                      setStateSheet(
                                            () {
                                          fechaInicio = seleccionada;

                                          if (fechaLimite != null &&
                                              fechaLimite!
                                                  .isBefore(
                                                seleccionada,
                                              )) {
                                            fechaLimite =
                                                seleccionada;
                                          }
                                        },
                                      );
                                    }
                                  },
                                ),
                              ),

                              const SizedBox(
                                height: 10,
                              ),

                              Card(
                                margin: EdgeInsets.zero,
                                child: ListTile(
                                  leading: const Icon(
                                    Icons.calendar_month,
                                  ),
                                  title: const Text(
                                    'Fecha límite',
                                  ),
                                  subtitle: Text(
                                    fechaLimite == null
                                        ? 'Selecciona una fecha límite'
                                        : _formatearFecha(
                                      fechaLimite!
                                          .toIso8601String(),
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right,
                                  ),
                                  onTap: fechaInicio == null
                                      ? null
                                      : () async {
                                    final seleccionada =
                                    await showDatePicker(
                                      context: sheetContext,
                                      initialDate:
                                      fechaLimite != null &&
                                          !fechaLimite!
                                              .isBefore(
                                            fechaInicio!,
                                          )
                                          ? fechaLimite!
                                          : fechaInicio!,
                                      firstDate: fechaInicio!,
                                      lastDate:
                                      fechaInicio!.add(
                                        const Duration(
                                          days: 3650,
                                        ),
                                      ),
                                    );

                                    if (seleccionada != null) {
                                      setStateSheet(
                                            () {
                                          fechaLimite =
                                              seleccionada;
                                        },
                                      );
                                    }
                                  },
                                ),
                              ),

                              if (fechaInicio != null &&
                                  fechaLimite != null) ...[
                                const SizedBox(
                                  height: 12,
                                ),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Theme.of(sheetContext)
                                        .colorScheme
                                        .primaryContainer
                                        .withValues(alpha: 0.45),
                                    borderRadius:
                                    BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'La tarea inicia el '
                                        '${_formatearFecha(fechaInicio!.toIso8601String())} '
                                        'y vence el '
                                        '${_formatearFecha(fechaLimite!.toIso8601String())}.',
                                    style: Theme.of(sheetContext)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ),
                              ],
                            ],

// =================================
// TAREA CÍCLICA
// =================================
                            if (esRecurrente) ...[
                              const SizedBox(
                                height: 16,
                              ),

                              Card(
                                margin:
                                EdgeInsets.zero,
                                child: ListTile(
                                  leading:
                                  const Icon(
                                    Icons
                                        .play_circle_outline,
                                  ),
                                  title:
                                  const Text(
                                    'Fecha de inicio',
                                  ),
                                  subtitle: Text(
                                    fechaInicioRepeticion ==
                                        null
                                        ? 'Selecciona cuándo inicia'
                                        : _formatearFecha(
                                      fechaInicioRepeticion!
                                          .toIso8601String(),
                                    ),
                                  ),
                                  trailing:
                                  const Icon(
                                    Icons
                                        .chevron_right,
                                  ),
                                  onTap:
                                      () async {
                                    final ahora =
                                    DateTime.now();

                                    final inicial =
                                        fechaInicioRepeticion ??
                                            ahora;

                                    final seleccionada =
                                    await showDatePicker(
                                      context:
                                      sheetContext,
                                      initialDate:
                                      inicial.isBefore(
                                        DateTime(
                                          ahora.year,
                                          ahora.month,
                                          ahora.day,
                                        ),
                                      )
                                          ? ahora
                                          : inicial,
                                      firstDate:
                                      DateTime(
                                        ahora.year,
                                        ahora.month,
                                        ahora.day,
                                      ),
                                      lastDate:
                                      ahora.add(
                                        const Duration(
                                          days: 3650,
                                        ),
                                      ),
                                    );

                                    if (seleccionada !=
                                        null) {
                                      setStateSheet(
                                            () {
                                          fechaInicioRepeticion =
                                              seleccionada;
                                          fechaInicio =
                                              seleccionada;

                                          if (repetirHasta !=
                                              null &&
                                              repetirHasta!
                                                  .isBefore(
                                                seleccionada,
                                              )) {
                                            repetirHasta =
                                            null;
                                          }
                                        },
                                      );
                                    }
                                  },
                                ),
                              ),

                              const SizedBox(
                                height: 10,
                              ),

                              Card(
                                margin:
                                EdgeInsets.zero,
                                child: ListTile(
                                  leading:
                                  const Icon(
                                    Icons
                                        .flag_circle_outlined,
                                  ),
                                  title:
                                  const Text(
                                    'Fecha de finalización',
                                  ),
                                  subtitle: Text(
                                    repetirHasta ==
                                        null
                                        ? 'Selecciona cuándo termina'
                                        : _formatearFecha(
                                      repetirHasta!
                                          .toIso8601String(),
                                    ),
                                  ),
                                  trailing:
                                  const Icon(
                                    Icons
                                        .chevron_right,
                                  ),
                                  onTap:
                                  fechaInicioRepeticion ==
                                      null
                                      ? null
                                      : () async {
                                    final seleccionada =
                                    await showDatePicker(
                                      context:
                                      sheetContext,
                                      initialDate:
                                      repetirHasta ??
                                          fechaInicioRepeticion!,
                                      firstDate:
                                      fechaInicioRepeticion!,
                                      lastDate:
                                      fechaInicioRepeticion!
                                          .add(
                                        const Duration(
                                          days:
                                          3650,
                                        ),
                                      ),
                                    );

                                    if (seleccionada !=
                                        null) {
                                      setStateSheet(
                                            () {
                                          repetirHasta =
                                              seleccionada;
                                        },
                                      );
                                    }
                                  },
                                ),
                              ),

                              if (fechaInicioRepeticion !=
                                  null &&
                                  repetirHasta !=
                                      null) ...[
                                const SizedBox(
                                  height: 12,
                                ),
                                Container(
                                  width:
                                  double.infinity,
                                  padding:
                                  const EdgeInsets
                                      .all(
                                    12,
                                  ),
                                  decoration:
                                  BoxDecoration(
                                    color: Theme.of(
                                      sheetContext,
                                    )
                                        .colorScheme
                                        .primaryContainer
                                        .withValues(
                                      alpha:
                                      0.55,
                                    ),
                                    borderRadius:
                                    BorderRadius
                                        .circular(
                                      12,
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,
                                    children: [
                                      Icon(
                                        Icons
                                            .info_outline,
                                        size: 20,
                                        color: Theme.of(
                                          sheetContext,
                                        )
                                            .colorScheme
                                            .onPrimaryContainer,
                                      ),
                                      const SizedBox(
                                        width: 8,
                                      ),
                                      Expanded(
                                        child: Text(
                                          'Se repetirá ${repeticion.valor.toLowerCase()} '
                                              'desde el '
                                              '${_formatearFecha(fechaInicioRepeticion!.toIso8601String())} '
                                              'hasta el '
                                              '${_formatearFecha(repetirHasta!.toIso8601String())}.',
                                          style:
                                          Theme.of(
                                            sheetContext,
                                          )
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 24,
                      ),

                      SizedBox(
                        width:
                        double.infinity,
                        child:
                        FilledButton.icon(
                          icon: const Icon(
                            Icons
                                .save_outlined,
                          ),
                          label: Text(
                            tarea == null
                                ? 'Crear tarea'
                                : 'Guardar cambios',
                          ),
                          onPressed: () {
                            if (!formKey
                                .currentState!
                                .validate()) {
                              return;
                            }

                            if (repeticion ==
                                TipoRepeticion
                                    .ninguna) {
                              if (fechaInicio == null) {
                                ScaffoldMessenger.of(
                                  sheetContext,
                                ).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Selecciona una fecha de inicio.',
                                    ),
                                  ),
                                );

                                return;
                              }

                              if (fechaLimite == null) {
                                ScaffoldMessenger.of(
                                  sheetContext,
                                ).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Selecciona una fecha límite.',
                                    ),
                                  ),
                                );

                                return;
                              }

                              if (fechaLimite!
                                  .isBefore(fechaInicio!)) {
                                ScaffoldMessenger.of(
                                  sheetContext,
                                ).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'La fecha límite no puede ser anterior a la fecha de inicio.',
                                    ),
                                  ),
                                );

                                return;
                              }
                            } else {
                              if (fechaInicioRepeticion ==
                                  null) {
                                ScaffoldMessenger
                                    .of(
                                  sheetContext,
                                ).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Selecciona la fecha de inicio de la repetición.',
                                    ),
                                  ),
                                );

                                return;
                              }

                              if (repetirHasta ==
                                  null) {
                                ScaffoldMessenger
                                    .of(
                                  sheetContext,
                                ).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Selecciona la fecha final de la repetición.',
                                    ),
                                  ),
                                );

                                return;
                              }

                              if (repetirHasta!
                                  .isBefore(
                                fechaInicioRepeticion!,
                              )) {
                                ScaffoldMessenger
                                    .of(
                                  sheetContext,
                                ).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'La fecha final no puede ser anterior a la fecha de inicio.',
                                    ),
                                  ),
                                );

                                return;
                              }
                            }

                            Navigator.pop(
                              sheetContext,
                              true,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (guardar != true) {
      controladorTitulo.dispose();
      controladorDescripcion.dispose();
      return;
    }

    final exito = tarea == null
        ? await _tareaViewModel.crear(
      titulo:
      controladorTitulo.text,
      descripcion:
      controladorDescripcion.text,
      fechaInicio:
      repeticion == TipoRepeticion.ninguna
          ? fechaInicio!
          : fechaInicioRepeticion!,
      fechaLimite:
      repeticion ==
          TipoRepeticion.ninguna
          ? fechaLimite
          : null,
      prioridad: prioridad,
      idCategoria: idCategoria,
      repeticion: repeticion,
      fechaInicioRepeticion:
      repeticion ==
          TipoRepeticion.ninguna
          ? null
          : fechaInicioRepeticion,
      repetirHasta:
      repeticion ==
          TipoRepeticion.ninguna
          ? null
          : repetirHasta,
    )
        : await _tareaViewModel.actualizar(
      Tarea(
        id: tarea.id,
        titulo:
        controladorTitulo.text
            .trim(),
        descripcion:
        controladorDescripcion
            .text
            .trim(),

        fechaInicio:
        repeticion == TipoRepeticion.ninguna
            ? fechaInicio?.toIso8601String()
            : fechaInicioRepeticion?.toIso8601String(),

// Tarea normal: fecha límite.
// Tarea cíclica: NULL.
        fechaLimite:
        repeticion ==
            TipoRepeticion
                .ninguna
            ? fechaLimite
            ?.toIso8601String()
            : null,

        prioridad: prioridad,
        estado: tarea.estado,
        idUsuario:
        widget.usuario.id!,
        idCategoria:
        idCategoria,
        repeticion:
        repeticion,

        fechaInicioRepeticion:
        repeticion ==
            TipoRepeticion
                .ninguna
            ? null
            : fechaInicioRepeticion
            ?.toIso8601String(),

        repetirHasta:
        repeticion ==
            TipoRepeticion
                .ninguna
            ? null
            : repetirHasta
            ?.toIso8601String(),

        retroalimentacion:
        tarea
            .retroalimentacion,
      ),
    );

    controladorTitulo.dispose();
    controladorDescripcion.dispose();

    if (!exito &&
        mounted &&
        _tareaViewModel.mensajeError !=
            null) {
      mostrarMensaje(
        context,
        _tareaViewModel.mensajeError!,
      );
    }
  }

// =========================================================
// ELIMINAR TAREA
// =========================================================

  Future<void> _confirmarEliminar(
      Tarea tarea,
      ) async {
    final confirmar =
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Eliminar tarea',
          ),
          content: Text(
            '¿Seguro que deseas eliminar "${tarea.titulo}"?',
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
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child: const Text(
                'Eliminar',
              ),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      await _tareaViewModel.eliminar(
        tarea.id!,
      );
    }
  }

// =========================================================
// RETROALIMENTACIÓN
// =========================================================

  Future<void> _abrirRetroalimentacion(
      Tarea tarea,
      ) async {
    final actualizado =
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => RetroalimentacionView(
          tarea: tarea,
          viewModel: _tareaViewModel,
        ),
      ),
    );

    if (!mounted) return;

    if (actualizado == true) {
      await _tareaViewModel.cargar();
    }
  }
// =========================================================
// TARJETA DE TAREA
// =========================================================

  Widget _tarjetaTarea(
      Tarea tarea,
      ) {
    final completada =
        tarea.estado ==
            EstadoTarea.completada;

    final tieneRetroalimentacion =
        tarea.retroalimentacion != null &&
            tarea.retroalimentacion!
                .trim()
                .isNotEmpty;

    final esCiclica =
        tarea.repeticion !=
            TipoRepeticion.ninguna;

    String? nombreCategoria;

    if (tarea.idCategoria != null) {
      for (final categoria in _categoriaViewModel.categorias) {
        if (categoria.id == tarea.idCategoria) {
          nombreCategoria = categoria.nombre;
          break;
        }
      }
    }

    final fechaInicioGeneral =
    tarea.fechaInicio != null
        ? DateTime.tryParse(
      tarea.fechaInicio!,
    )
        : null;

    final fechaInicioCiclo =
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

    final ahora = DateTime.now();

    final cicloFinalizado =
        esCiclica &&
            fechaFinal != null &&
            ahora.isAfter(fechaFinal);

    return Card(
      margin: const EdgeInsets.only(
        bottom: 12,
      ),
      child: InkWell(
        borderRadius:
        BorderRadius.circular(
          AppRadius.xl,
        ),
        onTap: () {
          _abrirFormularioTarea(
            tarea: tarea,
          );
        },
        child: Padding(
          padding:
          const EdgeInsets.all(
            16,
          ),
          child: Stack(
            children: [
              Row(
                crossAxisAlignment:
                CrossAxisAlignment
                    .start,
                children: [
                  Checkbox(
                    value: completada,
                    onChanged: (_) {
                      _tareaViewModel
                          .alternarCompletada(
                        tarea,
                      );
                    },
                  ),

                  Expanded(
                    child: Padding(
                      padding:
                      const EdgeInsets
                          .only(
                        top: 12,
                        right: 8,
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                        children: [
                          Text(
                            tarea.titulo,
                            style: Theme.of(
                              context,
                            )
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                              decoration:
                              completada
                                  ? TextDecoration
                                  .lineThrough
                                  : null,
                            ),
                          ),

                          const SizedBox(
                            height: 8,
                          ),

                          if (nombreCategoria != null) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .secondaryContainer,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.folder_outlined,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      nombreCategoria,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],

// =========================
// TAREA NORMAL
// =========================
                          if (!esCiclica)
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (tarea.fechaInicio != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .surfaceContainerHigh,
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.pill,
                                      ),
                                    ),
                                    child: Text(
                                      'Inicia: '
                                          '${_formatearFecha(tarea.fechaInicio!)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
                                    ),
                                  ),
                                if (tarea.fechaLimite != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .surfaceContainerHigh,
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.pill,
                                      ),
                                    ),
                                    child: Text(
                                      'Vence: '
                                          '${_formatearFecha(tarea.fechaLimite!)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
                                    ),
                                  ),
                              ],
                            ),

// =========================
// TAREA CÍCLICA
// =========================
                          if (esCiclica)
                            Container(
                              width:
                              double.infinity,
                              padding:
                              const EdgeInsets
                                  .all(
                                10,
                              ),
                              decoration:
                              BoxDecoration(
                                color:
                                cicloFinalizado
                                    ? Theme.of(
                                  context,
                                )
                                    .colorScheme
                                    .surfaceContainerHighest
                                    : Theme.of(
                                  context,
                                )
                                    .colorScheme
                                    .primaryContainer
                                    .withValues(
                                  alpha:
                                  0.45,
                                ),
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  12,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                                children: [
                                  Icon(
                                    cicloFinalizado
                                        ? Icons
                                        .event_available_outlined
                                        : Icons
                                        .repeat,
                                    size: 18,
                                  ),
                                  const SizedBox(
                                    width: 8,
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,
                                      children: [
                                        Text(
                                          cicloFinalizado
                                              ? '${tarea.repeticion.valor} · Ciclo finalizado'
                                              : tarea
                                              .repeticion
                                              .valor,
                                          style:
                                          Theme.of(
                                            context,
                                          )
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                            fontWeight:
                                            FontWeight.w600,
                                          ),
                                        ),
                                        if (fechaInicioCiclo !=
                                            null &&
                                            fechaFinal !=
                                                null) ...[
                                          const SizedBox(
                                            height: 4,
                                          ),
                                          Text(
                                            '${_formatearFecha(fechaInicioCiclo.toIso8601String())} '
                                                '→ '
                                                '${_formatearFecha(fechaFinal.toIso8601String())}',
                                            style:
                                            Theme.of(
                                              context,
                                            )
                                                .textTheme
                                                .labelSmall,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          const SizedBox(
                            height: 8,
                          ),

                          TextButton.icon(
                            onPressed: () {
                              _abrirRetroalimentacion(
                                tarea,
                              );
                            },
                            icon: Icon(
                              tieneRetroalimentacion
                                  ? Icons.edit_note
                                  : Icons
                                  .rate_review_outlined,
                              size: 20,
                            ),
                            label: Text(
                              tieneRetroalimentacion
                                  ? 'Editar retroalimentación'
                                  : 'Agregar retroalimentación',
                            ),
                          ),

                          if (tieneRetroalimentacion) ...[
                            const SizedBox(
                              height: 6,
                            ),
                            Container(
                              width:
                              double.infinity,
                              padding:
                              const EdgeInsets
                                  .all(
                                10,
                              ),
                              decoration:
                              BoxDecoration(
                                color: Theme.of(
                                  context,
                                )
                                    .colorScheme
                                    .surfaceContainerHighest,
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  10,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                                children: [
                                  const Icon(
                                    Icons
                                        .chat_bubble_outline,
                                    size: 18,
                                  ),
                                  const SizedBox(
                                    width: 8,
                                  ),
                                  Expanded(
                                    child: Text(
                                      tarea
                                          .retroalimentacion!,
                                      style:
                                      Theme.of(
                                        context,
                                      )
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  IconButton(
                    icon: const Icon(
                      Icons
                          .delete_outline,
                    ),
                    tooltip:
                    'Eliminar tarea',
                    onPressed: () {
                      _confirmarEliminar(
                        tarea,
                      );
                    },
                  ),
                ],
              ),

              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration:
                  BoxDecoration(
                    color:
                    _colorPrioridad(
                      tarea.prioridad,
                    ),
                    shape:
                    BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

// =========================================================
// ESTADO VACÍO
// =========================================================

  Widget _estadoVacio() {
    return Padding(
      padding:
      const EdgeInsets.symmetric(
        vertical: 48,
        horizontal: 24,
      ),
      child: Column(
        children: [
          Icon(
            Icons.task_alt,
            size: 72,
            color: Theme.of(context)
                .colorScheme
                .primaryContainer,
          ),
          const SizedBox(
            height: 20,
          ),
          Text(
            'Todo listo',
            style: Theme.of(context)
                .textTheme
                .titleLarge,
          ),
          const SizedBox(
            height: 8,
          ),
          Text(
            'No hay tareas que coincidan.\n'
                '¡Toca + para agregar una!',
            textAlign:
            TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyMedium,
          ),
        ],
      ),
    );
  }

// =========================================================
// BUILD
// =========================================================

  @override
  Widget build(
      BuildContext context,
      ) {
    return Stack(
      children: [
        Column(
          crossAxisAlignment:
          CrossAxisAlignment.stretch,
          children: [
// =========================
// BÚSQUEDA
// =========================

            Padding(
              padding:
              const EdgeInsets
                  .fromLTRB(
                16,
                12,
                16,
                0,
              ),
              child: TextField(
                controller:
                _controladorBusqueda,
                decoration:
                const InputDecoration(
                  prefixIcon:
                  Icon(Icons.search),
                  hintText:
                  'Buscar por título o descripción',
                ),
                onChanged:
                _tareaViewModel
                    .buscar,
              ),
            ),

// =========================
// FILTRO CATEGORÍAS
// =========================

            ListenableBuilder(
              listenable:
              _categoriaViewModel,
              builder: (
                  context,
                  _,
                  ) {
                return Padding(
                  padding:
                  const EdgeInsets
                      .fromLTRB(
                    16,
                    12,
                    16,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                    children: [
                      SingleChildScrollView(
                        scrollDirection:
                        Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label:
                              const Text(
                                'Todas las categorías',
                              ),
                              selected:
                              _idCategoriaFiltro ==
                                  null,
                              onSelected:
                                  (_) {
                                setState(
                                      () {
                                    _idCategoriaFiltro =
                                    null;
                                  },
                                );

                                _tareaViewModel
                                    .filtrar(
                                  limpiarCategoria:
                                  true,
                                );
                              },
                            ),

                            const SizedBox(
                              width: 8,
                            ),

                            ..._categoriaViewModel
                                .categorias
                                .map(
                                  (categoria) {
                                final seleccionado =
                                    _idCategoriaFiltro ==
                                        categoria
                                            .id;

                                return Padding(
                                  padding:
                                  const EdgeInsets
                                      .only(
                                    right:
                                    8,
                                  ),
                                  child:
                                  ChoiceChip(
                                    label:
                                    Text(
                                      categoria
                                          .nombre,
                                    ),
                                    selected:
                                    seleccionado,
                                    onSelected:
                                        (_) {
                                      final nuevoValor =
                                      seleccionado
                                          ? null
                                          : categoria
                                          .id;

                                      setState(
                                            () {
                                          _idCategoriaFiltro =
                                              nuevoValor;
                                        },
                                      );

                                      _tareaViewModel
                                          .filtrar(
                                        idCategoria:
                                        nuevoValor,
                                        limpiarCategoria:
                                        nuevoValor ==
                                            null,
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 8,
                      ),

// =========================
// PRIORIDAD Y ESTADO
// =========================

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ...Prioridad.values
                              .map(
                                (p) {
                              final seleccionado =
                                  _prioridadFiltro ==
                                      p;

                              return FilterChip(
                                label:
                                Text(
                                  p.valor,
                                ),
                                selected:
                                seleccionado,
                                onSelected:
                                    (_) {
                                  final nuevoValor =
                                  seleccionado
                                      ? null
                                      : p;

                                  setState(
                                        () {
                                      _prioridadFiltro =
                                          nuevoValor;
                                    },
                                  );

                                  _tareaViewModel
                                      .filtrar(
                                    prioridad:
                                    nuevoValor,
                                    limpiarPrioridad:
                                    nuevoValor ==
                                        null,
                                  );
                                },
                              );
                            },
                          ),

                          ...EstadoTarea
                              .values
                              .map(
                                (estado) {
                              final seleccionado =
                                  _estadoFiltro ==
                                      estado;

                              return FilterChip(
                                label:
                                Text(
                                  estado
                                      .valor,
                                ),
                                selected:
                                seleccionado,
                                onSelected:
                                    (_) {
                                  final nuevoValor =
                                  seleccionado
                                      ? null
                                      : estado;

                                  setState(
                                        () {
                                      _estadoFiltro =
                                          nuevoValor;
                                    },
                                  );

                                  _tareaViewModel
                                      .filtrar(
                                    estado:
                                    nuevoValor,
                                    limpiarEstado:
                                    nuevoValor ==
                                        null,
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),

// =========================
// LISTA DE TAREAS
// =========================

            Expanded(
              child:
              ListenableBuilder(
                listenable:
                _tareaViewModel,
                builder: (
                    context,
                    _,
                    ) {
                  if (_tareaViewModel
                      .cargando &&
                      _tareaViewModel
                          .tareas
                          .isEmpty) {
                    return const Center(
                      child:
                      CircularProgressIndicator(),
                    );
                  }

                  if (_tareaViewModel
                      .tareas
                      .isEmpty) {
                    return _estadoVacio();
                  }

                  final (
                  completadasHoy,
                  totalHoy,
                  ) = _progresoHoy();

                  final grupos =
                  _agruparPorFecha(
                    _tareaViewModel
                        .tareas,
                  );

                  return ListView(
                    padding:
                    const EdgeInsets
                        .fromLTRB(
                      16,
                      16,
                      16,
                      96,
                    ),
                    children: [
// =========================
// PROGRESO
// =========================

                      Card(
                        child: Padding(
                          padding:
                          const EdgeInsets
                              .symmetric(
                            horizontal:
                            16,
                            vertical: 14,
                          ),
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment
                                    .spaceBetween,
                                children: [
                                  Expanded(
                                    child:
                                    Text(
                                      totalHoy >
                                          0
                                          ? '$completadasHoy de $totalHoy tareas de hoy completadas'
                                          : 'Sin tareas para hoy',
                                      style: Theme.of(
                                        context,
                                      )
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ),
                                  Text(
                                    totalHoy >
                                        0
                                        ? '${((completadasHoy / totalHoy) * 100).round()}%'
                                        : '0%',
                                    style:
                                    Theme.of(
                                      context,
                                    )
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                      fontWeight:
                                      FontWeight.bold,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(
                                height: 8,
                              ),

                              ClipRRect(
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  AppRadius
                                      .pill,
                                ),
                                child:
                                LinearProgressIndicator(
                                  value: totalHoy >
                                      0
                                      ? completadasHoy /
                                      totalHoy
                                      : 0,
                                  minHeight:
                                  6,
                                  backgroundColor:
                                  Theme.of(
                                    context,
                                  )
                                      .colorScheme
                                      .outlineVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 16,
                      ),

// =========================
// GRUPOS
// =========================

                      for (final entrada
                      in grupos
                          .entries) ...[
                        Padding(
                          padding:
                          const EdgeInsets
                              .only(
                            bottom: 8,
                            top: 4,
                          ),
                          child: Row(
                            children: [
                              Text(
                                entrada.key
                                    .toUpperCase(),
                                style:
                                Theme.of(
                                  context,
                                )
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                  color: entrada.key ==
                                      'Vencidas'
                                      ? Theme.of(
                                    context,
                                  ).colorScheme.error
                                      : Theme.of(
                                    context,
                                  ).colorScheme.secondary,
                                  fontWeight:
                                  FontWeight.bold,
                                  letterSpacing:
                                  1,
                                ),
                              ),
                              const SizedBox(
                                width: 8,
                              ),
                              Expanded(
                                child:
                                Divider(
                                  color: Theme.of(
                                    context,
                                  )
                                      .colorScheme
                                      .outlineVariant,
                                ),
                              ),
                            ],
                          ),
                        ),

                        for (final tarea
                        in entrada
                            .value)
                          _tarjetaTarea(
                            tarea,
                          ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),

// =========================
// NUEVA TAREA
// =========================

        Positioned(
          right: 16,
          bottom: 16,
          child:
          FloatingActionButton
              .extended(
            onPressed: () {
              _abrirFormularioTarea();
            },
            icon: const Icon(
              Icons.add,
            ),
            label: const Text(
              'Nueva tarea',
            ),
          ),
        ),
      ],
    );
  }
}
