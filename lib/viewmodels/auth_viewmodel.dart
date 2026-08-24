import 'package:flutter/foundation.dart';

import '../models/usuario.dart';
import '../repositories/usuario_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel({UsuarioRepository? usuarioRepository})
      : _usuarioRepository = usuarioRepository ?? UsuarioRepository();

  final UsuarioRepository _usuarioRepository;

  Usuario? _usuarioActual;
  Usuario? get usuarioActual => _usuarioActual;
  bool get sesionIniciada => _usuarioActual != null;

  bool _cargando = false;
  bool get cargando => _cargando;

  String? _mensajeError;
  String? get mensajeError => _mensajeError;

  static final RegExp _patronEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// HU-01: registra un usuario nuevo y lo deja como sesión activa.
  /// Devuelve true si el registro fue exitoso.
  Future<bool> registrar({
    required String nombre,
    required String email,
    required String contrasena,
  }) async {
    _mensajeError = null;

    if (nombre.trim().isEmpty) {
      _mensajeError = 'El nombre no puede estar vacío.';
      notifyListeners();
      return false;
    }
    if (!_patronEmail.hasMatch(email.trim())) {
      _mensajeError = 'Ingresa un correo válido.';
      notifyListeners();
      return false;
    }
    if (contrasena.length < 6) {
      _mensajeError = 'La contraseña debe tener al menos 6 caracteres.';
      notifyListeners();
      return false;
    }

    _cargando = true;
    notifyListeners();

    try {
      final datos = Usuario(
        nombre: nombre.trim(),
        email: email.trim().toLowerCase(),
        contrasena: contrasena,
        fechaCreacion: DateTime.now().toIso8601String(),
      );
      final id = await _usuarioRepository.registrar(datos);
      _usuarioActual = Usuario(
        id: id,
        nombre: datos.nombre,
        email: datos.email,
        contrasena: datos.contrasena,
        fechaCreacion: datos.fechaCreacion,
      );
      return true;
    } catch (e) {
      _mensajeError = _mensajeDeError(e);
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  /// HU-01: valida credenciales contra SQLite. Muestra un único mensaje
  /// genérico si el correo no existe o la contraseña no coincide.
  Future<bool> iniciarSesion({
    required String email,
    required String contrasena,
  }) async {
    _mensajeError = null;
    _cargando = true;
    notifyListeners();

    try {
      final usuario = await _usuarioRepository.iniciarSesion(
        email.trim().toLowerCase(),
        contrasena,
      );
      if (usuario == null) {
        _mensajeError = 'Correo o contraseña incorrectos.';
        return false;
      }
      _usuarioActual = usuario;
      return true;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  void cerrarSesion() {
    _usuarioActual = null;
    notifyListeners();
  }

  String _mensajeDeError(Object error) {
    final texto = error.toString();
    return texto.startsWith('Exception: ')
        ? texto.substring('Exception: '.length)
        : 'No se pudo completar la operación. Intenta nuevamente.';
  }
}
