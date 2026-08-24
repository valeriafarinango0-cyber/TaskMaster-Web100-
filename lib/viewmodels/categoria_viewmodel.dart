import 'package:flutter/foundation.dart';

import '../models/categoria.dart';
import '../repositories/categoria_repository.dart';

class CategoriaViewModel extends ChangeNotifier {
  CategoriaViewModel({
    required this.idUsuario,
    CategoriaRepository? categoriaRepository,
  }) : _categoriaRepository = categoriaRepository ?? CategoriaRepository();

  final int idUsuario;
  final CategoriaRepository _categoriaRepository;

  List<Categoria> _categorias = [];
  List<Categoria> get categorias => List.unmodifiable(_categorias);

  bool _cargando = false;
  bool get cargando => _cargando;

  String? _mensajeError;
  String? get mensajeError => _mensajeError;

  /// HU-03: cuando eliminar() detecta tareas activas y no se confirma,
  /// aquí queda el número de tareas para que la vista arme el mensaje
  /// de confirmación antes de reintentar con confirmado: true.
  int? _tareasActivasPendientes;
  int? get tareasActivasPendientes => _tareasActivasPendientes;

  Future<void> cargar() async {
    _cargando = true;
    notifyListeners();
    try {
      _categorias = await _categoriaRepository.obtenerPorUsuario(idUsuario);
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<bool> crear({required String nombre, required String color}) async {
    _mensajeError = null;

    if (nombre.trim().isEmpty) {
      _mensajeError = 'El nombre no puede estar vacío.';
      notifyListeners();
      return false;
    }

    try {
      await _categoriaRepository.crear(Categoria(
        nombre: nombre.trim(),
        color: color,
        idUsuario: idUsuario,
      ));
    } catch (e) {
      _mensajeError = 'No se pudo crear la categoría. Intenta nuevamente.';
      notifyListeners();
      return false;
    }

    await cargar();
    return true;
  }

  Future<bool> actualizar(Categoria categoria) async {
    _mensajeError = null;

    if (categoria.nombre.trim().isEmpty) {
      _mensajeError = 'El nombre no puede estar vacío.';
      notifyListeners();
      return false;
    }

    try {
      await _categoriaRepository.actualizar(categoria);
    } catch (e) {
      _mensajeError = 'No se pudo actualizar la categoría. Intenta nuevamente.';
      notifyListeners();
      return false;
    }

    await cargar();
    return true;
  }

  /// HU-03: si la categoría tiene tareas activas y [confirmado] es false,
  /// no elimina nada — guarda el conteo en [tareasActivasPendientes] y
  /// devuelve false para que la vista muestre el diálogo de confirmación
  /// y vuelva a llamar a este método con confirmado: true.
  Future<bool> eliminar(int id, {bool confirmado = false}) async {
    _mensajeError = null;
    _tareasActivasPendientes = null;

    if (!confirmado) {
      final activas = await _categoriaRepository.contarTareasActivas(id);
      if (activas > 0) {
        _tareasActivasPendientes = activas;
        notifyListeners();
        return false;
      }
    }

    try {
      await _categoriaRepository.eliminar(id);
    } catch (e) {
      _mensajeError = 'No se pudo eliminar la categoría. Intenta nuevamente.';
      notifyListeners();
      return false;
    }

    await cargar();
    return true;
  }
}
