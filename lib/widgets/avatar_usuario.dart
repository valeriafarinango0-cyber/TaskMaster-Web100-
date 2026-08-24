import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Foto de perfil compatible con Android y Web.
/// La imagen se guarda como Base64 en SharedPreferences para evitar
/// depender de dart:io/File, que no existe en el navegador.
class AvatarUsuario extends StatefulWidget {
  const AvatarUsuario({
    super.key,
    required this.idUsuario,
    this.radio = 40,
    this.editable = false,
  });

  final int idUsuario;
  final double radio;
  final bool editable;

  @override
  State<AvatarUsuario> createState() => _AvatarUsuarioState();
}

class _AvatarUsuarioState extends State<AvatarUsuario> {
  Uint8List? _fotoBytes;
  final ImagePicker _picker = ImagePicker();

  String get _clavePrefs => 'tm_foto_perfil_b64_${widget.idUsuario}';

  @override
  void initState() {
    super.initState();
    _cargarFoto();
  }

  Future<void> _cargarFoto() async {
    final prefs = await SharedPreferences.getInstance();
    final base64Foto = prefs.getString(_clavePrefs);
    if (!mounted) return;

    setState(() {
      if (base64Foto == null || base64Foto.isEmpty) {
        _fotoBytes = null;
      } else {
        try {
          _fotoBytes = base64Decode(base64Foto);
        } catch (_) {
          _fotoBytes = null;
        }
      }
    });
  }

  Future<void> _seleccionarFoto() async {
    final img = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 400,
      maxHeight: 400,
      imageQuality: 85,
    );
    if (img == null) return;

    final bytes = await img.readAsBytes();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_clavePrefs, base64Encode(bytes));

    if (!mounted) return;
    setState(() => _fotoBytes = bytes);
  }

  Future<void> _eliminarFoto() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_clavePrefs);
    if (!mounted) return;
    setState(() => _fotoBytes = null);
  }

  @override
  Widget build(BuildContext context) {
    final avatar = CircleAvatar(
      radius: widget.radio,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      backgroundImage: _fotoBytes != null ? MemoryImage(_fotoBytes!) : null,
      child: _fotoBytes == null
          ? Icon(
              Icons.person,
              size: widget.radio,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            )
          : null,
    );

    if (!widget.editable) return avatar;

    return GestureDetector(
      onTap: () => _mostrarOpciones(context),
      child: Stack(
        children: [
          avatar,
          Positioned(
            bottom: 0,
            right: 0,
            child: CircleAvatar(
              radius: widget.radio * 0.3,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Icon(
                Icons.camera_alt,
                size: widget.radio * 0.3,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarOpciones(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Elegir imagen'),
              onTap: () {
                Navigator.pop(context);
                _seleccionarFoto();
              },
            ),
            if (_fotoBytes != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Eliminar foto', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _eliminarFoto();
                },
              ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('Cancelar'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
