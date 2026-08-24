import 'package:flutter/material.dart';

import '../../models/tarea.dart';
import '../../viewmodels/tarea_viewmodel.dart';

class RetroalimentacionView extends StatefulWidget {
  const RetroalimentacionView({
    super.key,
    required this.tarea,
    required this.viewModel,
  });

  final Tarea tarea;
  final TareaViewModel viewModel;

  @override
  State<RetroalimentacionView> createState() =>
      _RetroalimentacionViewState();
}

class _RetroalimentacionViewState
    extends State<RetroalimentacionView> {
  late final TextEditingController _controller;

  bool _guardando = false;
  bool _guardado = false;
  String? _mensaje;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(
      text: widget.tarea.retroalimentacion ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final texto = _controller.text.trim();

    if (texto.isEmpty) {
      setState(() {
        _guardado = false;
        _mensaje = 'Escribe una retroalimentación.';
      });
      return;
    }

    setState(() {
      _guardando = true;
      _guardado = false;
      _mensaje = null;
    });

    final exito =
    await widget.viewModel.guardarRetroalimentacion(
      tarea: widget.tarea,
      retroalimentacion: texto,
    );

    if (!mounted) return;

    setState(() {
      _guardando = false;
      _guardado = exito;

      _mensaje = exito
          ? 'Retroalimentación guardada correctamente.'
          : widget.viewModel.mensajeError ??
          'No se pudo guardar la retroalimentación.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final tieneRetroalimentacion =
        widget.tarea.retroalimentacion != null &&
            widget.tarea.retroalimentacion!
                .trim()
                .isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tieneRetroalimentacion
              ? 'Editar retroalimentación'
              : 'Retroalimentación',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.rate_review_outlined,
                size: 64,
              ),

              const SizedBox(height: 20),

              Text(
                widget.tarea.titulo,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                tieneRetroalimentacion
                    ? 'Puedes modificar el comentario '
                    'guardado anteriormente.'
                    : 'Escribe cómo te fue realizando '
                    'esta tarea.',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 28),

              TextField(
                controller: _controller,
                enabled: !_guardando,
                minLines: 5,
                maxLines: 8,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Retroalimentación',
                  hintText:
                  'Escribe aquí tu comentario...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                  prefixIcon: Icon(
                    Icons.chat_bubble_outline,
                  ),
                ),
                onChanged: (_) {
                  if (_guardado || _mensaje != null) {
                    setState(() {
                      _guardado = false;
                      _mensaje = null;
                    });
                  }
                },
              ),

              if (_mensaje != null) ...[
                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius:
                    BorderRadius.circular(12),
                    color: _guardado
                        ? Theme.of(context)
                        .colorScheme
                        .primaryContainer
                        : Theme.of(context)
                        .colorScheme
                        .errorContainer,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _guardado
                            ? Icons.check_circle_outline
                            : Icons.error_outline,
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          _mensaje!,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed:
                _guardando ? null : _guardar,
                icon: _guardando
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child:
                  CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
                    : Icon(
                  _guardado
                      ? Icons.check_circle_outline
                      : Icons.save_outlined,
                ),
                label: Text(
                  _guardando
                      ? 'Guardando...'
                      : _guardado
                      ? 'Retroalimentación guardada'
                      : tieneRetroalimentacion
                      ? 'Actualizar'
                      : 'Guardar',
                ),
              ),

              if (_guardado) ...[
                const SizedBox(height: 12),

                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop(true);
                  },
                  icon: const Icon(
                    Icons.arrow_back,
                  ),
                  label: const Text(
                    'Volver a mis tareas',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}