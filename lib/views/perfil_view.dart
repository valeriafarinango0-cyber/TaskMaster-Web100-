import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../widgets/avatar_usuario.dart';
import 'auth/seguridad_view.dart';

class PerfilView extends StatelessWidget {
  const PerfilView({
    super.key,
    required this.usuario,
    required this.onCerrarSesion,
  });

  final Usuario usuario;
  final VoidCallback onCerrarSesion;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi perfil'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 24),

            AvatarUsuario(
              idUsuario: usuario.id!,
              radio: 60,
              editable: true,
            ),

            const SizedBox(height: 16),

            Text(
              usuario.nombre,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              usuario.email,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(
                  alpha: 0.6,
                ),
              ),
            ),

            const SizedBox(height: 32),

            const Divider(),

            // =========================
            // EDITAR NOMBRE
            // =========================
            ListTile(
              leading: const Icon(
                Icons.person_outline,
              ),
              title: const Text(
                'Editar nombre',
              ),
              trailing: const Icon(
                Icons.chevron_right,
              ),
              onTap: () {
                _editarNombre(
                  context,
                  usuario.nombre,
                );
              },
            ),

            const Divider(),

            // =========================
            // SEGURIDAD
            // =========================
            ListTile(
              leading: const Icon(
                Icons.security_outlined,
              ),
              title: const Text(
                'Seguridad',
              ),
              subtitle: const Text(
                'Configurar pregunta de seguridad',
              ),
              trailing: const Icon(
                Icons.chevron_right,
              ),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SeguridadView(
                      usuario: usuario,
                    ),
                  ),
                );
              },
            ),

            const Divider(),

            // =========================
            // CERRAR SESIÓN
            // =========================
            ListTile(
              leading: const Icon(
                Icons.logout,
                color: Colors.red,
              ),
              title: const Text(
                'Cerrar sesión',
                style: TextStyle(
                  color: Colors.red,
                ),
              ),
              onTap: () {
                _confirmarCerrarSesion(
                  context,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // EDITAR NOMBRE
  // =========================================================
  void _editarNombre(
      BuildContext context,
      String nombreActual,
      ) {
    final ctrl = TextEditingController(
      text: nombreActual,
    );

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Editar nombre',
          ),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(
              labelText: 'Nombre',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop();
              },
              child: const Text(
                'Cancelar',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop();
              },
              child: const Text(
                'Guardar',
              ),
            ),
          ],
        );
      },
    ).whenComplete(
      ctrl.dispose,
    );
  }

  // =========================================================
  // CERRAR SESIÓN
  // =========================================================
  void _confirmarCerrarSesion(
      BuildContext context,
      ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Cerrar sesión',
          ),
          content: const Text(
            '¿Deseas cerrar tu sesión actual?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop();
              },
              child: const Text(
                'Cancelar',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop();

                Navigator.of(
                  context,
                ).pop();

                onCerrarSesion();
              },
              child: const Text(
                'Cerrar sesión',
              ),
            ),
          ],
        );
      },
    );
  }
}