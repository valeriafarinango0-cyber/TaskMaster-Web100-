import 'package:flutter/material.dart';

import '../../models/categoria.dart';
import '../../models/tarea.dart';
import '../../repositories/tarea_repository.dart';
import '../../theme/app_theme.dart';
import '../../viewmodels/categoria_viewmodel.dart';
import '../../widgets/mensajes.dart';

/// Contenido de la pestaña "Categorías".
/// Vive dentro del Scaffold principal.
class CategoriasView extends StatefulWidget {
  const CategoriasView({
    super.key,
    required this.idUsuario,
  });

  final int idUsuario;

  @override
  State<CategoriasView> createState() =>
      _CategoriasViewState();
}

class _CategoriasViewState
    extends State<CategoriasView> {
  late final CategoriaViewModel _viewModel =
  CategoriaViewModel(
    idUsuario: widget.idUsuario,
  );

  final TareaRepository _tareaRepository =
  TareaRepository();

  List<Tarea> _tareas = [];
  bool _cargandoTareas = false;

  static const List<String> _paletaColores = [
    '#EF5350',
    '#AB47BC',
    '#5C6BC0',
    '#29B6F6',
    '#26A69A',
    '#9CCC65',
    '#FFCA28',
    '#8D6E63',
  ];

  @override
  void initState() {
    super.initState();
    _cargarTodo();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  // =========================================================
  // CARGAR CATEGORÍAS + TAREAS
  // =========================================================

  Future<void> _cargarTodo() async {
    await _viewModel.cargar();
    await _cargarTareas();
  }

  Future<void> _cargarTareas() async {
    if (!mounted) return;

    setState(() {
      _cargandoTareas = true;
    });

    try {
      final tareas =
      await _tareaRepository.obtenerPorUsuario(
        widget.idUsuario,
      );

      if (!mounted) return;

      setState(() {
        _tareas = tareas;
      });
    } catch (e) {
      debugPrint(
        'ERROR CARGANDO TAREAS DE CATEGORÍAS: $e',
      );
    } finally {
      if (mounted) {
        setState(() {
          _cargandoTareas = false;
        });
      }
    }
  }

  // =========================================================
  // UTILIDADES
  // =========================================================

  Color _colorDesdeHex(String hex) {
    return Color(
      int.parse(
        hex.substring(1),
        radix: 16,
      ) +
          0xFF000000,
    );
  }

  String _formatearFecha(String? iso) {
    if (iso == null || iso.trim().isEmpty) {
      return '';
    }

    final fecha = DateTime.tryParse(iso);

    if (fecha == null) {
      return '';
    }

    return '${fecha.day.toString().padLeft(2, '0')}/'
        '${fecha.month.toString().padLeft(2, '0')}/'
        '${fecha.year}';
  }

  List<Tarea> _tareasDeCategoria(
      int idCategoria,
      ) {
    return _tareas.where(
          (tarea) =>
      tarea.idCategoria == idCategoria,
    ).toList();
  }

  // =========================================================
  // CREAR / EDITAR CATEGORÍA
  // =========================================================

  Future<void> _abrirFormulario({
    Categoria? categoria,
  }) async {
    final controladorNombre =
    TextEditingController(
      text: categoria?.nombre ?? '',
    );

    String colorSeleccionado =
        categoria?.color ??
            _paletaColores.first;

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
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 12,
                bottom:
                MediaQuery.of(
                  sheetContext,
                ).viewInsets.bottom +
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
                      Text(
                        categoria == null
                            ? 'Nueva categoría'
                            : 'Editar categoría',
                        style:
                        Theme.of(
                          sheetContext,
                        ).textTheme.titleLarge,
                      ),
                      const SizedBox(
                        height: 16,
                      ),
                      TextFormField(
                        controller:
                        controladorNombre,
                        decoration:
                        const InputDecoration(
                          labelText: 'Nombre',
                          border:
                          OutlineInputBorder(),
                        ),
                        validator: (valor) {
                          if (valor == null ||
                              valor
                                  .trim()
                                  .isEmpty) {
                            return 'Ingresa un nombre.';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(
                        height: 16,
                      ),
                      Text(
                        'Color',
                        style:
                        Theme.of(
                          sheetContext,
                        ).textTheme.labelLarge,
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                        _paletaColores.map(
                              (hex) {
                            final seleccionado =
                                hex ==
                                    colorSeleccionado;

                            return GestureDetector(
                              onTap: () {
                                setStateSheet(
                                      () {
                                    colorSeleccionado =
                                        hex;
                                  },
                                );
                              },
                              child:
                              CircleAvatar(
                                backgroundColor:
                                _colorDesdeHex(
                                  hex,
                                ),
                                radius:
                                seleccionado
                                    ? 18
                                    : 14,
                                child:
                                seleccionado
                                    ? const Icon(
                                  Icons
                                      .check,
                                  size: 16,
                                  color: Colors
                                      .white,
                                )
                                    : null,
                              ),
                            );
                          },
                        ).toList(),
                      ),
                      const SizedBox(
                        height: 24,
                      ),
                      SizedBox(
                        width:
                        double.infinity,
                        child:
                        FilledButton.icon(
                          onPressed: () {
                            if (formKey
                                .currentState!
                                .validate()) {
                              Navigator.pop(
                                sheetContext,
                                true,
                              );
                            }
                          },
                          icon: const Icon(
                            Icons
                                .save_outlined,
                          ),
                          label: const Text(
                            'Guardar',
                          ),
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
      controladorNombre.dispose();
      return;
    }

    final exito =
    categoria == null
        ? await _viewModel.crear(
      nombre:
      controladorNombre.text,
      color:
      colorSeleccionado,
    )
        : await _viewModel.actualizar(
      Categoria(
        id:
        categoria.id,
        nombre:
        controladorNombre.text
            .trim(),
        color:
        colorSeleccionado,
        idUsuario:
        widget.idUsuario,
      ),
    );

    controladorNombre.dispose();

    if (!exito &&
        mounted &&
        _viewModel.mensajeError !=
            null) {
      mostrarMensaje(
        context,
        _viewModel.mensajeError!,
      );
      return;
    }

    await _cargarTodo();
  }

  // =========================================================
  // ELIMINAR CATEGORÍA
  // =========================================================

  Future<void> _eliminar(
      Categoria categoria,
      ) async {
    final exito =
    await _viewModel.eliminar(
      categoria.id!,
    );

    if (exito) {
      await _cargarTodo();
      return;
    }

    if (!mounted) return;

    final activas =
        _viewModel.tareasActivasPendientes;

    if (activas == null) {
      return;
    }

    final confirmar =
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Categoría con tareas activas',
          ),
          content: Text(
            'Esta categoría tiene '
                '$activas tarea(s) pendiente(s). '
                'Si la eliminas, esas tareas '
                'quedarán sin categoría asignada. '
                '¿Deseas continuar?',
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
                'Eliminar de todas formas',
              ),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      final eliminado =
      await _viewModel.eliminar(
        categoria.id!,
        confirmado: true,
      );

      if (eliminado) {
        await _cargarTodo();
      }
    }
  }

  // =========================================================
  // MOSTRAR TAREAS DE UNA CATEGORÍA
  // =========================================================

  Future<void> _mostrarTareasCategoria(
      Categoria categoria,
      ) async {
    // Recargamos antes de mostrar para que
    // siempre aparezcan las tareas más recientes.
    await _cargarTareas();

    if (!mounted) return;

    final tareas =
    _tareasDeCategoria(
      categoria.id!,
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          minChildSize: 0.35,
          maxChildSize: 0.9,
          builder: (
              context,
              scrollController,
              ) {
            return Column(
              children: [
                Padding(
                  padding:
                  const EdgeInsets
                      .fromLTRB(
                    20,
                    16,
                    12,
                    8,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor:
                        _colorDesdeHex(
                          categoria.color,
                        ),
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      Expanded(
                        child: Text(
                          categoria.nombre,
                          style:
                          Theme.of(
                            context,
                          )
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                            fontWeight:
                            FontWeight
                                .bold,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip:
                        'Editar categoría',
                        onPressed: () {
                          Navigator.pop(
                            sheetContext,
                          );

                          _abrirFormulario(
                            categoria:
                            categoria,
                          );
                        },
                        icon: const Icon(
                          Icons
                              .edit_outlined,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(
                  height: 1,
                ),
                Expanded(
                  child:
                  tareas.isEmpty
                      ? const Center(
                    child:
                    Padding(
                      padding:
                      EdgeInsets
                          .all(
                        24,
                      ),
                      child: Text(
                        'Todavía no hay tareas '
                            'asignadas a esta categoría.',
                        textAlign:
                        TextAlign
                            .center,
                      ),
                    ),
                  )
                      : ListView.builder(
                    controller:
                    scrollController,
                    padding:
                    const EdgeInsets
                        .all(
                      16,
                    ),
                    itemCount:
                    tareas.length,
                    itemBuilder:
                        (
                        context,
                        indice,
                        ) {
                      final tarea =
                      tareas[
                      indice];

                      final ciclica =
                          tarea.repeticion !=
                              TipoRepeticion
                                  .ninguna;

                      final fecha =
                      ciclica
                          ? tarea
                          .repetirHasta
                          : tarea
                          .fechaLimite;

                      return Card(
                        margin:
                        const EdgeInsets
                            .only(
                          bottom: 10,
                        ),
                        child:
                        ListTile(
                          leading:
                          Icon(
                            tarea.estado ==
                                EstadoTarea
                                    .completada
                                ? Icons
                                .check_circle
                                : Icons
                                .radio_button_unchecked,
                          ),
                          title:
                          Text(
                            tarea.titulo,
                            style:
                            TextStyle(
                              decoration:
                              tarea.estado ==
                                  EstadoTarea
                                      .completada
                                  ? TextDecoration
                                  .lineThrough
                                  : null,
                            ),
                          ),
                          subtitle:
                          Column(
                            crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                            children: [
                              Text(
                                ciclica
                                    ? '${tarea.repeticion.valor} · '
                                    'Finaliza: ${_formatearFecha(fecha)}'
                                    : 'Vence: ${_formatearFecha(fecha)}',
                              ),
                              Text(
                                'Prioridad: '
                                    '${tarea.prioridad.valor}',
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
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
            Icons.category_outlined,
            size: 72,
            color:
            Theme.of(context)
                .colorScheme
                .primaryContainer,
          ),
          const SizedBox(
            height: 20,
          ),
          Text(
            'Aún no tienes categorías',
            style:
            Theme.of(context)
                .textTheme
                .titleLarge,
          ),
          const SizedBox(
            height: 8,
          ),
          Text(
            'Toca + para crear la primera '
                'y organizar tus tareas.',
            textAlign:
            TextAlign.center,
            style:
            Theme.of(context)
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
        RefreshIndicator(
          onRefresh:
          _cargarTodo,
          child:
          ListenableBuilder(
            listenable:
            _viewModel,
            builder: (
                context,
                _,
                ) {
              if ((_viewModel
                  .cargando ||
                  _cargandoTareas) &&
                  _viewModel
                      .categorias
                      .isEmpty) {
                return const Center(
                  child:
                  CircularProgressIndicator(),
                );
              }

              if (_viewModel
                  .categorias
                  .isEmpty) {
                return ListView(
                  physics:
                  const AlwaysScrollableScrollPhysics(),
                  children: [
                    _estadoVacio(),
                  ],
                );
              }

              return ListView.builder(
                physics:
                const AlwaysScrollableScrollPhysics(),
                padding:
                const EdgeInsets
                    .fromLTRB(
                  16,
                  16,
                  16,
                  96,
                ),
                itemCount:
                _viewModel
                    .categorias
                    .length,
                itemBuilder: (
                    context,
                    indice,
                    ) {
                  final categoria =
                  _viewModel
                      .categorias[
                  indice];

                  final tareas =
                  _tareasDeCategoria(
                    categoria.id!,
                  );

                  final pendientes =
                      tareas.where(
                            (tarea) =>
                        tarea.estado ==
                            EstadoTarea
                                .pendiente,
                      ).length;

                  final completadas =
                      tareas.length -
                          pendientes;

                  return Card(
                    margin:
                    const EdgeInsets
                        .only(
                      bottom: 12,
                    ),
                    child:
                    ListTile(
                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius
                            .circular(
                          AppRadius.xl,
                        ),
                      ),
                      leading:
                      CircleAvatar(
                        backgroundColor:
                        _colorDesdeHex(
                          categoria.color,
                        ),
                      ),
                      title:
                      Text(
                        categoria.nombre,
                      ),
                      subtitle:
                      Text(
                        tareas.isEmpty
                            ? 'Sin tareas asignadas'
                            : '${tareas.length} tarea(s) · '
                            '$pendientes pendiente(s) · '
                            '$completadas completada(s)',
                      ),
                      onTap: () {
                        _mostrarTareasCategoria(
                          categoria,
                        );
                      },
                      trailing:
                      Row(
                        mainAxisSize:
                        MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip:
                            'Editar categoría',
                            icon:
                            const Icon(
                              Icons
                                  .edit_outlined,
                            ),
                            onPressed:
                                () {
                              _abrirFormulario(
                                categoria:
                                categoria,
                              );
                            },
                          ),
                          IconButton(
                            tooltip:
                            'Eliminar categoría',
                            icon:
                            const Icon(
                              Icons
                                  .delete_outline,
                            ),
                            onPressed:
                                () {
                              _eliminar(
                                categoria,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child:
          FloatingActionButton
              .extended(
            onPressed: () {
              _abrirFormulario();
            },
            icon:
            const Icon(
              Icons.add,
            ),
            label:
            const Text(
              'Nueva categoría',
            ),
          ),
        ),
      ],
    );
  }
}
