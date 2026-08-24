import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'models/usuario.dart';
import 'services/notificacion_service.dart';
import 'theme/app_theme.dart';
import 'views/auth/login_view.dart';
import 'views/auth/registro_view.dart';
import 'views/pantalla_principal.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // En navegador, Sqflite usa SQLite WASM y persiste la base
  // en IndexedDB. En Android/iOS se mantiene Sqflite nativo.
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(const TaskMasterApp());
}

class TaskMasterApp extends StatelessWidget {
  const TaskMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskMaster',
      debugShowCheckedModeBanner: false,
      theme: construirTemaOscuro(),
      home: const AuthGate(),
    );
  }
}

/// Alterna entre login y registro; una vez autenticado, muestra
/// PantallaPrincipal (hub de Tareas/Categorías).
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  Usuario? _usuarioAutenticado;
  bool _mostrarRegistro = false;

  void _autenticar(Usuario usuario) {
    setState(() => _usuarioAutenticado = usuario);
    // HU-07: se pide el permiso de notificaciones recién al autenticarse,
    // no al abrir la app por primera vez, para no interrumpir el login.
    NotificacionService.instancia.solicitarPermisos();
  }

  void _cerrarSesion() {
    setState(() {
      _usuarioAutenticado = null;
      _mostrarRegistro = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_usuarioAutenticado != null) {
      return PantallaPrincipal(
        usuario: _usuarioAutenticado!,
        onCerrarSesion: _cerrarSesion,
      );
    }

    if (_mostrarRegistro) {
      return RegistroView(
        onRegistroExitoso: _autenticar,
        onIrALogin: () => setState(() => _mostrarRegistro = false),
      );
    }

    return LoginView(
      onIniciarSesionExitoso: _autenticar,
      onIrARegistro: () => setState(() => _mostrarRegistro = true),
    );
  }
}
