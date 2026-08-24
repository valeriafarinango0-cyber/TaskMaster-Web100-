import 'package:flutter/material.dart';

import 'recuperar_contrasena_view.dart';
import '../../models/usuario.dart';
import '../../viewmodels/auth_viewmodel.dart';class LoginView extends StatefulWidget {
  const LoginView({
    super.key,
    required this.onIniciarSesionExitoso,
    required this.onIrARegistro,
  });

  final void Function(Usuario usuario) onIniciarSesionExitoso;
  final VoidCallback onIrARegistro;

  @override
  State<LoginView> createState() => _LoginViewState();
}



class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _contrasenaController = TextEditingController();
  final _authViewModel = AuthViewModel();
  bool _ocultarContrasena = true;

  @override
  void dispose() {
    _emailController.dispose();
    _contrasenaController.dispose();
    _authViewModel.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;

    final exito = await _authViewModel.iniciarSesion(
      email: _emailController.text,
      contrasena: _contrasenaController.text,
    );

    if (exito && mounted) {
      widget.onIniciarSesionExitoso(_authViewModel.usuarioActual!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Iniciar sesión')),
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
                    validator: (valor) => (valor == null || valor.isEmpty)
                        ? 'Ingresa tu contraseña.'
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
                        : const Text('Ingresar'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _authViewModel.cargando
                        ? null
                        : () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                          const RecuperarContrasenaView(),
                        ),
                      );
                    },
                    child: const Text(
                      '¿Olvidaste tu contraseña?',
                    ),
                  ),
                  TextButton(
                    onPressed: _authViewModel.cargando ? null : widget.onIrARegistro,
                    child: const Text('¿No tienes cuenta? Regístrate'),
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
