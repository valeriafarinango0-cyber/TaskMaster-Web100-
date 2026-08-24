import 'package:flutter/material.dart';

/// Tipo de mensaje para el Snackbar Material 3 (CAMBIO 12 del rediseño).
enum TipoMensaje { exito, error, info, advertencia }

/// Muestra un Snackbar con un ícono de color según [tipo], en vez de un
/// simple texto plano. El estilo base (bordes redondeados, comportamiento
/// flotante) ya viene del SnackBarThemeData en app_theme.dart.
void mostrarMensaje(
  BuildContext context,
  String mensaje, {
  TipoMensaje tipo = TipoMensaje.error,
}) {
  final colorScheme = Theme.of(context).colorScheme;
  final (icono, color) = switch (tipo) {
    TipoMensaje.exito => (Icons.check_circle, const Color(0xFFA8F5B8)),
    TipoMensaje.error => (Icons.error, colorScheme.error),
    TipoMensaje.info => (Icons.info, colorScheme.primary),
    TipoMensaje.advertencia => (Icons.warning, const Color(0xFFFFCB8E)),
  };

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(icono, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(mensaje)),
        ],
      ),
    ),
  );
}
