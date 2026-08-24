import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../models/tarea.dart';
import '../../theme/app_theme.dart';
import '../../viewmodels/estadisticas_viewmodel.dart';

class EstadisticasView extends StatefulWidget {
  const EstadisticasView({
    super.key,
    required this.idUsuario,
  });

  final int idUsuario;

  @override
  State<EstadisticasView> createState() =>
      _EstadisticasViewState();
}

class _EstadisticasViewState
    extends State<EstadisticasView> {
  late final EstadisticasViewModel _viewModel =
  EstadisticasViewModel(
    idUsuario: widget.idUsuario,
  );

  @override
  void initState() {
    super.initState();

    _viewModel.cargar();
  }

  @override
  void dispose() {
    _viewModel.dispose();

    super.dispose();
  }

  // =========================================================
  // COLOR DE PRIORIDAD
  // =========================================================

  Color _colorPrioridad(
      Prioridad prioridad,
      ) {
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
  // ESTADO VACÍO
  // =========================================================

  Widget _estadoVacio() {
    return RefreshIndicator(
      onRefresh: _viewModel.cargar,
      child: ListView(
        physics:
        const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          vertical: 48,
          horizontal: 24,
        ),
        children: [
          Icon(
            Icons.bar_chart,
            size: 72,
            color: Theme.of(context)
                .colorScheme
                .primaryContainer,
          ),
          const SizedBox(
            height: 20,
          ),
          Text(
            'Aún no hay estadísticas',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .titleLarge,
          ),
          const SizedBox(
            height: 8,
          ),
          Text(
            'Crea tu primera tarea para ver '
                'tu productividad aquí.',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyMedium,
          ),
        ],
      ),
    );
  }

  // =========================================================
  // SECCIONES DEL GRÁFICO CIRCULAR
  // =========================================================

  List<PieChartSectionData>
  _crearSeccionesProductividad() {
    final secciones =
    <PieChartSectionData>[];

    // Solo agregamos completadas
    // si realmente existe alguna.
    if (_viewModel.completadas > 0) {
      secciones.add(
        PieChartSectionData(
          value:
          _viewModel.completadas.toDouble(),
          color: Theme.of(context)
              .colorScheme
              .primary,
          showTitle: false,
          radius: 30,
        ),
      );
    }

    // Solo agregamos pendientes
    // si realmente existe alguna.
    if (_viewModel.pendientes > 0) {
      secciones.add(
        PieChartSectionData(
          value:
          _viewModel.pendientes.toDouble(),
          color: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest,
          showTitle: false,
          radius: 30,
        ),
      );
    }

    return secciones;
  }

  // =========================================================
  // MÁXIMO DEL GRÁFICO DE PRIORIDADES
  // =========================================================

  double _maximoPrioridades() {
    final alta =
    _viewModel.porPrioridad(
      Prioridad.alta,
    );

    final media =
    _viewModel.porPrioridad(
      Prioridad.media,
    );

    final baja =
    _viewModel.porPrioridad(
      Prioridad.baja,
    );

    var maximo = alta;

    if (media > maximo) {
      maximo = media;
    }

    if (baja > maximo) {
      maximo = baja;
    }

    // Muy importante:
    // con una sola tarea necesitamos
    // un eje que permita mostrar 1.
    if (maximo <= 1) {
      return 1.5;
    }

    return maximo.toDouble() + 1;
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(
      BuildContext context,
      ) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (
          context,
          _,
          ) {
        // ===================================================
        // CARGANDO
        // ===================================================

        if (_viewModel.cargando &&
            _viewModel.total == 0) {
          return const Center(
            child:
            CircularProgressIndicator(),
          );
        }

        // ===================================================
        // ERROR
        // ===================================================

        if (_viewModel.mensajeError != null &&
            _viewModel.total == 0) {
          return Center(
            child: Padding(
              padding:
              const EdgeInsets.all(
                24,
              ),
              child: Column(
                mainAxisSize:
                MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 52,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  Text(
                    _viewModel.mensajeError!,
                    textAlign:
                    TextAlign.center,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  FilledButton.icon(
                    onPressed: () {
                      _viewModel.cargar();
                    },
                    icon: const Icon(
                      Icons.refresh,
                    ),
                    label: const Text(
                      'Reintentar',
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // ===================================================
        // SIN TAREAS
        // ===================================================

        if (_viewModel.total == 0) {
          return _estadoVacio();
        }

        final porcentaje =
        (_viewModel
            .porcentajeProductividad *
            100)
            .round();

        return RefreshIndicator(
          onRefresh: _viewModel.cargar,
          child: ListView(
            physics:
            const AlwaysScrollableScrollPhysics(),
            padding:
            const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              96,
            ),
            children: [
              // =============================================
              // RESUMEN
              // =============================================

              Row(
                children: [
                  Expanded(
                    child:
                    _TarjetaEstadistica(
                      titulo:
                      'Total',
                      valor:
                      '${_viewModel.total}',
                      icono:
                      Icons.task_alt,
                    ),
                  ),

                  const SizedBox(
                    width: 10,
                  ),

                  Expanded(
                    child:
                    _TarjetaEstadistica(
                      titulo:
                      'Completadas',
                      valor:
                      '${_viewModel.completadas}',
                      icono:
                      Icons.check_circle_outline,
                    ),
                  ),

                  const SizedBox(
                    width: 10,
                  ),

                  Expanded(
                    child:
                    _TarjetaEstadistica(
                      titulo:
                      'Pendientes',
                      valor:
                      '${_viewModel.pendientes}',
                      icono:
                      Icons.pending_actions,
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 24,
              ),

              // =============================================
              // PRODUCTIVIDAD
              // =============================================

              Card(
                child: Padding(
                  padding:
                  const EdgeInsets.all(
                    18,
                  ),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons
                                .donut_large_outlined,
                            color: Theme.of(
                              context,
                            )
                                .colorScheme
                                .primary,
                          ),
                          const SizedBox(
                            width: 8,
                          ),
                          Text(
                            'Productividad',
                            style:
                            Theme.of(
                              context,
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
                        height: 20,
                      ),

                      SizedBox(
                        height: 180,
                        child: Stack(
                          alignment:
                          Alignment.center,
                          children: [
                            PieChart(
                              PieChartData(
                                sectionsSpace:
                                2,
                                centerSpaceRadius:
                                45,

                                // Aquí está una
                                // de las correcciones.
                                sections:
                                _crearSeccionesProductividad(),
                              ),
                            ),

                            Column(
                              mainAxisSize:
                              MainAxisSize
                                  .min,
                              children: [
                                Text(
                                  '$porcentaje%',
                                  style:
                                  Theme.of(
                                    context,
                                  )
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),
                                Text(
                                  'completado',
                                  style:
                                  Theme.of(
                                    context,
                                  )
                                      .textTheme
                                      .bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      // =====================================
                      // LEYENDA
                      // =====================================

                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment
                            .center,
                        children: [
                          _Leyenda(
                            color:
                            Theme.of(
                              context,
                            )
                                .colorScheme
                                .primary,
                            texto:
                            'Completadas: '
                                '${_viewModel.completadas}',
                          ),

                          const SizedBox(
                            width: 20,
                          ),

                          _Leyenda(
                            color:
                            Theme.of(
                              context,
                            )
                                .colorScheme
                                .surfaceContainerHighest,
                            texto:
                            'Pendientes: '
                                '${_viewModel.pendientes}',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(
                height: 24,
              ),

              // =============================================
              // PRIORIDADES
              // =============================================

              Card(
                child: Padding(
                  padding:
                  const EdgeInsets.all(
                    18,
                  ),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons
                                .bar_chart_outlined,
                            color: Theme.of(
                              context,
                            )
                                .colorScheme
                                .primary,
                          ),
                          const SizedBox(
                            width: 8,
                          ),
                          Text(
                            'Tareas por prioridad',
                            style:
                            Theme.of(
                              context,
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
                        height: 24,
                      ),

                      SizedBox(
                        height: 220,
                        child: BarChart(
                          BarChartData(
                            // IMPORTANTE:
                            // permite que una sola
                            // tarea se vea correctamente.
                            maxY:
                            _maximoPrioridades(),

                            minY: 0,

                            alignment:
                            BarChartAlignment
                                .spaceAround,

                            gridData:
                            const FlGridData(
                              show: false,
                            ),

                            borderData:
                            FlBorderData(
                              show: false,
                            ),

                            titlesData:
                            FlTitlesData(
                              leftTitles:
                              const AxisTitles(
                                sideTitles:
                                SideTitles(
                                  showTitles:
                                  false,
                                ),
                              ),
                              rightTitles:
                              const AxisTitles(
                                sideTitles:
                                SideTitles(
                                  showTitles:
                                  false,
                                ),
                              ),
                              topTitles:
                              const AxisTitles(
                                sideTitles:
                                SideTitles(
                                  showTitles:
                                  false,
                                ),
                              ),
                              bottomTitles:
                              AxisTitles(
                                sideTitles:
                                SideTitles(
                                  showTitles:
                                  true,
                                  getTitlesWidget:
                                      (
                                      valor,
                                      meta,
                                      ) {
                                    const etiquetas =
                                    [
                                      'Alta',
                                      'Media',
                                      'Baja',
                                    ];

                                    final indice =
                                    valor
                                        .toInt();

                                    if (indice <
                                        0 ||
                                        indice >=
                                            etiquetas
                                                .length) {
                                      return const SizedBox
                                          .shrink();
                                    }

                                    return Padding(
                                      padding:
                                      const EdgeInsets
                                          .only(
                                        top: 8,
                                      ),
                                      child: Text(
                                        etiquetas[
                                        indice],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),

                            barGroups: [
                              // =================================
                              // ALTA
                              // =================================

                              BarChartGroupData(
                                x: 0,
                                barRods: [
                                  BarChartRodData(
                                    toY: _viewModel
                                        .porPrioridad(
                                      Prioridad
                                          .alta,
                                    )
                                        .toDouble(),
                                    color:
                                    _colorPrioridad(
                                      Prioridad
                                          .alta,
                                    ),
                                    width:
                                    32,
                                    borderRadius:
                                    BorderRadius
                                        .circular(
                                      8,
                                    ),
                                  ),
                                ],
                              ),

                              // =================================
                              // MEDIA
                              // =================================

                              BarChartGroupData(
                                x: 1,
                                barRods: [
                                  BarChartRodData(
                                    toY: _viewModel
                                        .porPrioridad(
                                      Prioridad
                                          .media,
                                    )
                                        .toDouble(),
                                    color:
                                    _colorPrioridad(
                                      Prioridad
                                          .media,
                                    ),
                                    width:
                                    32,
                                    borderRadius:
                                    BorderRadius
                                        .circular(
                                      8,
                                    ),
                                  ),
                                ],
                              ),

                              // =================================
                              // BAJA
                              // =================================

                              BarChartGroupData(
                                x: 2,
                                barRods: [
                                  BarChartRodData(
                                    toY: _viewModel
                                        .porPrioridad(
                                      Prioridad
                                          .baja,
                                    )
                                        .toDouble(),
                                    color:
                                    _colorPrioridad(
                                      Prioridad
                                          .baja,
                                    ),
                                    width:
                                    32,
                                    borderRadius:
                                    BorderRadius
                                        .circular(
                                      8,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment
                            .spaceAround,
                        children: [
                          _ContadorPrioridad(
                            titulo: 'Alta',
                            valor: _viewModel
                                .porPrioridad(
                              Prioridad.alta,
                            ),
                            color:
                            _colorPrioridad(
                              Prioridad.alta,
                            ),
                          ),
                          _ContadorPrioridad(
                            titulo:
                            'Media',
                            valor: _viewModel
                                .porPrioridad(
                              Prioridad.media,
                            ),
                            color:
                            _colorPrioridad(
                              Prioridad.media,
                            ),
                          ),
                          _ContadorPrioridad(
                            titulo: 'Baja',
                            valor: _viewModel
                                .porPrioridad(
                              Prioridad.baja,
                            ),
                            color:
                            _colorPrioridad(
                              Prioridad.baja,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ===========================================================
// TARJETA ESTADÍSTICA
// ===========================================================

class _TarjetaEstadistica
    extends StatelessWidget {
  const _TarjetaEstadistica({
    required this.titulo,
    required this.valor,
    required this.icono,
  });

  final String titulo;
  final String valor;
  final IconData icono;

  @override
  Widget build(
      BuildContext context,
      ) {
    return Card(
      child: Padding(
        padding:
        const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 8,
        ),
        child: Column(
          children: [
            Icon(
              icono,
              color: Theme.of(context)
                  .colorScheme
                  .primary,
            ),
            const SizedBox(
              height: 8,
            ),
            Text(
              valor,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(
                fontWeight:
                FontWeight.bold,
              ),
            ),
            const SizedBox(
              height: 4,
            ),
            FittedBox(
              child: Text(
                titulo,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================================================
// LEYENDA
// ===========================================================

class _Leyenda
    extends StatelessWidget {
  const _Leyenda({
    required this.color,
    required this.texto,
  });

  final Color color;
  final String texto;

  @override
  Widget build(
      BuildContext context,
      ) {
    return Row(
      mainAxisSize:
      MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration:
          BoxDecoration(
            color: color,
            shape:
            BoxShape.circle,
          ),
        ),
        const SizedBox(
          width: 6,
        ),
        Text(
          texto,
          style: Theme.of(context)
              .textTheme
              .bodySmall,
        ),
      ],
    );
  }
}

// ===========================================================
// CONTADOR DE PRIORIDAD
// ===========================================================

class _ContadorPrioridad
    extends StatelessWidget {
  const _ContadorPrioridad({
    required this.titulo,
    required this.valor,
    required this.color,
  });

  final String titulo;
  final int valor;
  final Color color;

  @override
  Widget build(
      BuildContext context,
      ) {
    return Column(
      children: [
        Text(
          '$valor',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(
            color: color,
            fontWeight:
            FontWeight.bold,
          ),
        ),
        Text(
          titulo,
          style: Theme.of(context)
              .textTheme
              .bodySmall,
        ),
      ],
    );
  }
}