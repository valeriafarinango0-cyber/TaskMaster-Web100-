import 'package:flutter/material.dart';

import '../models/tarea.dart';
import '../repositories/tarea_repository.dart';
import '../viewmodels/tarea_viewmodel.dart';
import 'chatbot_service.dart';

class ChatbotView extends StatefulWidget {
  const ChatbotView({
    super.key,
    required this.viewModel,
  });

  final TareaViewModel viewModel;

  @override
  State<ChatbotView> createState() => _ChatbotViewState();
}

class _ChatbotViewState extends State<ChatbotView> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final ChatbotService _chatbot = ChatbotService();
  final TareaRepository _tareaRepository = TareaRepository();

  final List<Map<String, String>> _mensajes = [];

  bool _respondiendo = false;

  List<Tarea> get tareas => widget.viewModel.tareas;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final texto = _controller.text.trim();

    if (texto.isEmpty || _respondiendo) {
      return;
    }

    _controller.clear();

    setState(() {
      _respondiendo = true;

      _mensajes.add({
        'usuario': texto,
        'bot': '',
      });
    });

    try {
      // Recarga tareas activas.
      await widget.viewModel.cargar();

      // Consulta también las tareas eliminadas.
      final tareasPapelera =
      await _tareaRepository.obtenerPapelera(
        widget.viewModel.idUsuario,
      );

      if (!mounted) {
        return;
      }

      // El servicio recibe tareas activas y papelera.
      final respuesta = _chatbot.responder(
        texto,
        widget.viewModel.tareas,
        tareasPapelera,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _mensajes[_mensajes.length - 1] = {
          'usuario': texto,
          'bot': respuesta,
        };

        _respondiendo = false;
      });

      _desplazarAlFinal();
    } catch (e) {
      debugPrint(
        'ERROR CHATBOT: $e',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _mensajes[_mensajes.length - 1] = {
          'usuario': texto,
          'bot':
          'No pude consultar tus tareas en este momento.',
        };

        _respondiendo = false;
      });
    }
  }

  void _desplazarAlFinal() {
    WidgetsBinding.instance.addPostFrameCallback(
          (_) {
        if (!_scrollController.hasClients) {
          return;
        }

        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(
            milliseconds: 300,
          ),
          curve: Curves.easeOut,
        );
      },
    );
  }

  Widget _mensajeUsuario(
      String texto,
      ) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(
          maxWidth: 300,
        ),
        margin: const EdgeInsets.only(
          left: 48,
          right: 12,
          top: 6,
          bottom: 6,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          texto,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
      ),
    );
  }

  Widget _mensajeBot(
      String texto,
      ) {
    final esperando =
        texto.isEmpty && _respondiendo;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(
          maxWidth: 310,
        ),
        margin: const EdgeInsets.only(
          left: 12,
          right: 48,
          top: 6,
          bottom: 6,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18),
        ),
        child: esperando
            ? const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'Consultando tus tareas...',
            ),
          ],
        )
            : Text(texto),
      ),
    );
  }

  Widget _estadoInicial() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.forum_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 20),
            Text(
              '¿En qué puedo ayudarte?',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Prueba preguntas como:\n'
                  '• ¿Cuántas tareas tengo?\n'
                  '• ¿Cuáles están pendientes?\n'
                  '• ¿Qué tareas cíclicas tengo?\n'
                  '• ¿Qué tareas tienen retroalimentación?\n'
                  '• ¿Cuántas tareas tengo en la papelera?\n'
                  '• ¿Cuáles tareas eliminé?',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(
      BuildContext context,
      ) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(
              Icons.smart_toy_outlined,
            ),
            SizedBox(width: 10),
            Text(
              'Asistente de tareas',
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(
                16,
                12,
                16,
                8,
              ),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.storage_outlined,
                    color: Theme.of(context)
                        .colorScheme
                        .onPrimaryContainer,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Puedes preguntarme sobre tareas normales, '
                          'tareas cíclicas, completadas, pendientes '
                          'y también sobre la papelera.',
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: _mensajes.isEmpty
                  ? _estadoInicial()
                  : ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                ),
                itemCount: _mensajes.length,
                itemBuilder: (context, index) {
                  final mensaje =
                  _mensajes[index];

                  final usuario =
                      mensaje['usuario'] ?? '';

                  final bot =
                      mensaje['bot'] ?? '';

                  return Column(
                    children: [
                      _mensajeUsuario(
                        usuario,
                      ),
                      _mensajeBot(
                        bot,
                      ),
                    ],
                  );
                },
              ),
            ),

            Container(
              padding: const EdgeInsets.fromLTRB(
                12,
                8,
                12,
                12,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .surface,
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context)
                        .colorScheme
                        .outlineVariant,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      enabled: !_respondiendo,
                      textInputAction:
                      TextInputAction.send,
                      decoration:
                      const InputDecoration(
                        hintText:
                        'Pregunta sobre tus tareas...',
                        prefixIcon: Icon(
                          Icons.chat_bubble_outline,
                        ),
                        border:
                        OutlineInputBorder(),
                      ),
                      onSubmitted: (_) {
                        _enviar();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed:
                    _respondiendo
                        ? null
                        : _enviar,
                    icon: const Icon(
                      Icons.send,
                    ),
                    tooltip: 'Enviar',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
