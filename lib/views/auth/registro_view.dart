import 'package:flutter/material.dart';

import '../../models/usuario.dart';
import '../../viewmodels/auth_viewmodel.dart';

class RegistroView extends StatefulWidget {
  const RegistroView({
    super.key,
    required this.onRegistroExitoso,
    required this.onIrALogin,
  });

  final void Function(Usuario usuario) onRegistroExitoso;
  final VoidCallback onIrALogin;

  @override
  State<RegistroView> createState() => _RegistroViewState();
}

class _RegistroViewState extends State<RegistroView> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _contrasenaController = TextEditingController();
  final _confirmarContrasenaController = TextEditingController();
  final _authViewModel = AuthViewModel();
  bool _ocultarContrasena = true;
  bool _ocultarConfirmarContrasena = true;

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _contrasenaController.dispose();
    _confirmarContrasenaController.dispose();
    _authViewModel.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;

    final exito = await _authViewModel.registrar(
      nombre: _nombreController.text,
      email: _emailController.text,
      contrasena: _contrasenaController.text,
    );

    if (exito && mounted) {
      widget.onRegistroExitoso(_authViewModel.usuarioActual!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: ListenableBuilder(
        listenable: _authViewModel,
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/taskmaster_logo.png',
                        width: 72,
                        height: 72,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _nombreController,
                    decoration: const InputDecoration(labelText: 'Nombre'),
                    validator: (valor) => (valor == null || valor.trim().isEmpty)
                        ? 'Ingresa tu nombre.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                    ),
                    validator: (valor) => (valor == null || valor.trim().isEmpty)
                        ? 'Ingresa tu correo.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _contrasenaController,
                    obscureText: _ocultarContrasena,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _ocultarContrasena
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        tooltip: _ocultarContrasena
                            ? 'Mostrar contraseña'
                            : 'Ocultar contraseña',
                        onPressed: () => setState(
                          () => _ocultarContrasena = !_ocultarContrasena,
                        ),
                      ),
                    ),
                    validator: (valor) => (valor == null || valor.length < 6)
                        ? 'Mínimo 6 caracteres.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirmarContrasenaController,
                    obscureText: _ocultarConfirmarContrasena,
                    decoration: InputDecoration(
                      labelText: 'Confirmar contraseña',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _ocultarConfirmarContrasena
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        tooltip: _ocultarConfirmarContrasena
                            ? 'Mostrar contraseña'
                            : 'Ocultar contraseña',
                        onPressed: () => setState(
                          () => _ocultarConfirmarContrasena =
                              !_ocultarConfirmarContrasena,
                        ),
                      ),
                    ),
                    validator: (valor) => (valor != _contrasenaController.text)
                        ? 'Las contraseñas no coinciden.'
                        : null,
                  ),
                  if (_authViewModel.mensajeError != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _authViewModel.mensajeError!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _authViewModel.cargando ? null : _enviar,
                    child: _authViewModel.cargando
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Registrarme'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _authViewModel.cargando ? null : widget.onIrALogin,
                    child: const Text('¿Ya tienes cuenta? Inicia sesión'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
