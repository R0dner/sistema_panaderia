// lib/providers/pan_provider.dart

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/pan.dart';

class PanProvider extends ChangeNotifier {
  List<Pan> _panes = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Pan> get panes => _panes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Estadísticas
  int get totalPanes => _panes.length;
  int get totalStock => _panes.fold(0, (sum, p) => sum + p.stock);
  int get panesBajoStock => _panes.where((p) => p.stockBajo).length;
  List<Pan> get panesOferta => _panes.where((p) => p.enOferta).toList();
  
  double get valorTotalInventario {
    return _panes.fold(0.0, (sum, p) => sum + (p.precioActual * p.stock));
  }

  final ApiService _apiService = ApiService();

  // Cargar todos los panes
  Future<void> cargarPanes() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _panes = await _apiService.getPanes();
    } catch (e) {
      _error = e.toString();
      print('Error cargando panes: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Agregar un pan
  Future<bool> agregarPan(Pan pan) async {
    _isLoading = true;
    notifyListeners();

    try {
      final nuevo = await _apiService.createPan(pan);
      _panes.add(nuevo);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Actualizar un pan
  Future<bool> actualizarPan(int id, Pan pan) async {
    _isLoading = true;
    notifyListeners();

    try {
      final actualizado = await _apiService.updatePan(id, pan);
      final index = _panes.indexWhere((p) => p.id == id);
      if (index != -1) {
        _panes[index] = actualizado;
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Eliminar un pan
  Future<bool> eliminarPan(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.deletePan(id);
      _panes.removeWhere((p) => p.id == id);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Ajustar stock - AHORA RECIBE EL TOKEN COMO PARÁMETRO
  Future<bool> ajustarStock(int id, int cantidad, String motivo, String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (token.isEmpty) return false;
      
      await _apiService.ajustarStock(id, cantidad, motivo, token);
      await cargarPanes(); // Recargar para obtener el stock actualizado
      return true;
    } catch (e) {
      _error = e.toString();
      print('Error ajustando stock: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}