import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../widgets/avatar_usuario.dart';
import '../services/chatbot_view.dart';
import '../viewmodels/tarea_viewmodel.dart';
import 'categorias/categorias_view.dart';
import 'estadisticas/estadisticas_view.dart';
import 'perfil_view.dart';
import 'tareas/tareas_view.dart';
import 'papelera/papelera_view.dart';

class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({
    super.key,
    required this.usuario,
    required this.onCerrarSesion,
  });

  final Usuario usuario;
  final VoidCallback onCerrarSesion;

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  int _indiceSeleccionado = 0;

  late final TareaViewModel _tareaViewModel;

  static const _titulos = [
    'Mis tareas',
    'Categorías',
    'Estadísticas',
  ];

  @override
  void initState() {
    super.initState();

    _tareaViewModel = TareaViewModel(
      idUsuario: widget.usuario.id!,
      notificacionesActivas: widget.usuario.notificacionesActivas,
    );

    _tareaViewModel.cargar();
  }

  @override
  void dispose() {
    _tareaViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // =========================
      // BARRA SUPERIOR
      // =========================
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/images/taskmaster_logo.png',
                width: 32,
                height: 32,
              ),
            ),
            const SizedBox(width: 10),
            Text(_titulos[_indiceSeleccionado]),
          ],
        ),

        actions: [
          // =========================
          // PAPELERA
          // =========================
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Papelera',
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PapeleraView(
                    idUsuario: widget.usuario.id!,
                  ),
                ),
              );

              // Al volver de la papelera actualizamos
              // automáticamente la lista de tareas.
              await _tareaViewModel.cargar();
            },
          ),

          // =========================
          // PERFIL
          // =========================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PerfilView(
                      usuario: widget.usuario,
                      onCerrarSesion: widget.onCerrarSesion,
                    ),
                  ),
                );
              },
              child: AvatarUsuario(
                idUsuario: widget.usuario.id!,
                radio: 18,
              ),
            ),
          ),

          // =========================
          // CERRAR SESIÓN
          // =========================
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: widget.onCerrarSesion,
          ),
        ],
      ),

      // =========================
      // CONTENIDO
      // =========================
      body: IndexedStack(
        index: _indiceSeleccionado,
        children: [
          TareasView(
            usuario: widget.usuario,
            viewModel: _tareaViewModel,
          ),

          CategoriasView(
            idUsuario: widget.usuario.id!,
          ),

          EstadisticasView(
            idUsuario: widget.usuario.id!,
          ),
        ],
      ),

      // =========================
      // CHATBOT
      // =========================
      floatingActionButton: FloatingActionButton(
        tooltip: 'Abrir asistente',
        child: const Icon(Icons.smart_toy),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatbotView(
                viewModel: _tareaViewModel,
              ),
            ),
          );
        },
      ),

      // =========================
      // MENÚ INFERIOR
      // =========================
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceSeleccionado,
        onDestinationSelected: (indice) {
          setState(() {
            _indiceSeleccionado = indice;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Tareas',
          ),

          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category),
            label: 'Categorías',
          ),

          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Estadísticas',
          ),
        ],
      ),
    );
  }
}