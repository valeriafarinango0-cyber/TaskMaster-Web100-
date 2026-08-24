import 'package:flutter/material.dart';

import '../../models/usuario.dart';
import '../../repositories/usuario_repository.dart';

class SeguridadView extends StatefulWidget {
  const SeguridadView({
    super.key,
    required this.usuario,
  });

  final Usuario usuario;

  @override
  State<SeguridadView> createState() => _SeguridadViewState();
}

class _SeguridadViewState extends State<SeguridadView> {
  final TextEditingController _respuestaController =
  TextEditingController();

  final UsuarioRepository _repository = UsuarioRepository();

  final List<String> _preguntas = const [
    '¿Cuál es el nombre de tu primera mascota?',
    '¿Cuál es el nombre de tu escuela primaria?',
    '¿En qué ciudad naciste?',
    '¿Cuál es tu comida favorita?',
    '¿Cuál es el nombre de tu mejor amigo de infancia?',
  ];

  late String _preguntaSeleccionada;

  bool _guardando = false;
  bool _guardado = false;
  String? _mensaje;

  @override
  void initState() {
    super.initState();
    _preguntaSeleccionada = _preguntas.first;
  }

  @override
  void dispose() {
    _respuestaController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final respuesta = _respuestaController.text.trim();

    if (respuesta.isEmpty) {
      setState(() {
        _guardado = false;
        _mensaje = 'Debes escribir una respuesta.';
      });
      return;
    }

    if (respuesta.length < 2) {
      setState(() {
        _guardado = false;
        _mensaje = 'La respuesta es demasiado corta.';
      });
      return;
    }

    setState(() {
      _guardando = true;
      _guardado = false;
      _mensaje = null;
    });

    try {
      await _repository.guardarPreguntaSeguridad(
        idUsuario: widget.usuario.id!,
        pregunta: _preguntaSeleccionada,
        respuesta: respuesta,
      );

      if (!mounted) return;

      setState(() {
        _guardando = false;
        _guardado = true;
        _mensaje =
        'Pregunta de seguridad guardada correctamente.';
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: Colors.white,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Pregunta de seguridad guardada correctamente.',
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 3),
          ),
        );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _guardando = false;
        _guardado = false;
        _mensaje = 'No se pudo guardar la configuración.';
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Error al guardar: ${e.toString()}',
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seguridad'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.security,
                size: 72,
              ),

              const SizedBox(height: 24),

              Text(
                'Pregunta de seguridad',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 8),

              Text(
                'Configura una pregunta que te permitirá '
                    'recuperar tu contraseña.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              const Text(
                'Pregunta',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .outline,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButton<String>(
                  value: _preguntaSeleccionada,
                  isExpanded: true,
                  underline: const SizedBox.shrink(),
                  items: _preguntas.map(
                        (pregunta) {
                      return DropdownMenuItem<String>(
                        value: pregunta,
                        child: Text(
                          pregunta,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    },
                  ).toList(),
                  onChanged: _guardando
                      ? null
                      : (valor) {
                    if (valor == null) return;

                    setState(() {
                      _preguntaSeleccionada = valor;
                      _guardado = false;
                      _mensaje = null;
                    });
                  },
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: _respuestaController,
                enabled: !_guardando,
                decoration: const InputDecoration(
                  labelText: 'Respuesta',
                  hintText: 'Escribe tu respuesta',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(
                    Icons.question_answer_outlined,
                  ),
                ),
                onChanged: (_) {
                  if (_mensaje != null || _guardado) {
                    setState(() {
                      _guardado = false;
                      _mensaje = null;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Recuerda esta respuesta. La necesitarás '
                    'si olvidas tu contraseña.',
                textAlign: TextAlign.center,
              ),

              if (_mensaje != null) ...[
                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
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

              const SizedBox(height: 32),

              FilledButton.icon(
                onPressed: _guardando
                    ? null
                    : _guardar,
                icon: _guardando
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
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
                      ? 'Configuración guardada'
                      : 'Guardar configuración',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}




