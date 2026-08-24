import 'package:flutter/material.dart';

import '../../repositories/usuario_repository.dart';

class RecuperarContrasenaView extends StatefulWidget {
  const RecuperarContrasenaView({super.key});

  @override
  State<RecuperarContrasenaView> createState() =>
      _RecuperarContrasenaViewState();
}

class _RecuperarContrasenaViewState
    extends State<RecuperarContrasenaView> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _respuestaController = TextEditingController();
  final _nuevaContrasenaController = TextEditingController();
  final _confirmarContrasenaController = TextEditingController();

  final UsuarioRepository _repository = UsuarioRepository();

  String? _preguntaSeguridad;

  bool _buscando = false;
  bool _restableciendo = false;

  bool _ocultarNueva = true;
  bool _ocultarConfirmacion = true;

  @override
  void dispose() {
    _emailController.dispose();
    _respuestaController.dispose();
    _nuevaContrasenaController.dispose();
    _confirmarContrasenaController.dispose();
    super.dispose();
  }

  Future<void> _buscarPregunta() async {
    final email = _emailController.text.trim().toLowerCase();

    if (email.isEmpty) {
      _mostrarMensaje(
        'Ingresa tu correo electrónico.',
      );
      return;
    }

    setState(() {
      _buscando = true;
    });

    final existe = await _repository.existeEmail(email);

    if (!mounted) return;

    if (!existe) {
      setState(() {
        _buscando = false;
        _preguntaSeguridad = null;
      });

      _mostrarMensaje(
        'No existe una cuenta registrada con ese correo.',
      );
      return;
    }

    final pregunta =
    await _repository.obtenerPreguntaSeguridad(email);

    if (!mounted) return;

    setState(() {
      _buscando = false;
      _preguntaSeguridad = pregunta;
    });

    if (pregunta == null || pregunta.trim().isEmpty) {
      _mostrarMensaje(
        'Esta cuenta todavía no tiene configurada '
            'una pregunta de seguridad.',
      );
    }
  }

  Future<void> _restablecer() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_preguntaSeguridad == null) {
      _mostrarMensaje(
        'Primero debes consultar tu pregunta de seguridad.',
      );
      return;
    }

    if (_nuevaContrasenaController.text !=
        _confirmarContrasenaController.text) {
      _mostrarMensaje(
        'Las contraseñas no coinciden.',
      );
      return;
    }

    setState(() {
      _restableciendo = true;
    });

    try {
      final resultado =
      await _repository.restablecerContrasena(
        email: _emailController.text.trim().toLowerCase(),
        respuestaSeguridad:
        _respuestaController.text,
        nuevaContrasena:
        _nuevaContrasenaController.text,
      );

      if (!mounted) return;

      setState(() {
        _restableciendo = false;
      });

      if (!resultado) {
        _mostrarMensaje(
          'La respuesta de seguridad es incorrecta.',
        );
        return;
      }

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text(
              'Contraseña actualizada',
            ),
            content: const Text(
              'Tu contraseña fue restablecida correctamente. '
                  'Ya puedes iniciar sesión.',
            ),
            actions: [
              FilledButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Aceptar'),
              ),
            ],
          );
        },
      );

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _restableciendo = false;
      });

      final mensaje = e.toString().replaceFirst(
        'Exception: ',
        '',
      );

      _mostrarMensaje(mensaje);
    }
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Recuperar contraseña',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.lock_reset,
                size: 72,
              ),

              const SizedBox(height: 24),

              Text(
                'Restablece tu contraseña',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 8),

              Text(
                'Ingresa tu correo y responde '
                    'tu pregunta de seguridad.',
                style:
                Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              TextFormField(
                controller: _emailController,
                keyboardType:
                TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  prefixIcon: Icon(
                    Icons.email_outlined,
                  ),
                ),
                validator: (valor) {
                  if (valor == null ||
                      valor.trim().isEmpty) {
                    return 'Ingresa tu correo.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              FilledButton.icon(
                onPressed:
                _buscando ? null : _buscarPregunta,
                icon: _buscando
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child:
                  CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.search),
                label: const Text(
                  'Buscar pregunta',
                ),
              ),

              if (_preguntaSeguridad != null &&
                  _preguntaSeguridad!
                      .trim()
                      .isNotEmpty) ...[
                const SizedBox(height: 24),

                Card(
                  child: Padding(
                    padding:
                    const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pregunta de seguridad',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _preguntaSeguridad!,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller:
                  _respuestaController,
                  decoration:
                  const InputDecoration(
                    labelText:
                    'Respuesta de seguridad',
                    prefixIcon: Icon(
                      Icons.question_answer_outlined,
                    ),
                  ),
                  validator: (valor) {
                    if (valor == null ||
                        valor.trim().isEmpty) {
                      return 'Ingresa tu respuesta.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller:
                  _nuevaContrasenaController,
                  obscureText: _ocultarNueva,
                  decoration: InputDecoration(
                    labelText:
                    'Nueva contraseña',
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _ocultarNueva =
                          !_ocultarNueva;
                        });
                      },
                      icon: Icon(
                        _ocultarNueva
                            ? Icons
                            .visibility_outlined
                            : Icons
                            .visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (valor) {
                    if (valor == null ||
                        valor.length < 6) {
                      return 'Mínimo 6 caracteres.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller:
                  _confirmarContrasenaController,
                  obscureText:
                  _ocultarConfirmacion,
                  decoration: InputDecoration(
                    labelText:
                    'Confirmar contraseña',
                    prefixIcon: const Icon(
                      Icons.lock_reset,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _ocultarConfirmacion =
                          !_ocultarConfirmacion;
                        });
                      },
                      icon: Icon(
                        _ocultarConfirmacion
                            ? Icons
                            .visibility_outlined
                            : Icons
                            .visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (valor) {
                    if (valor !=
                        _nuevaContrasenaController
                            .text) {
                      return 'Las contraseñas no coinciden.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                FilledButton.icon(
                  onPressed: _restableciendo
                      ? null
                      : _restablecer,
                  icon: _restableciendo
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child:
                    CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(
                    Icons.lock_reset,
                  ),
                  label: const Text(
                    'Restablecer contraseña',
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