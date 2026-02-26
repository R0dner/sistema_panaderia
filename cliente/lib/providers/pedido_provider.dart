// lib/providers/pedido_provider.dart

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/pedido.dart';

class PedidoProvider extends ChangeNotifier {
  List<Pedido> _pedidos = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Pedido> get pedidos => _pedidos;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Pedidos de hoy
  List<Pedido> get pedidosHoy {
    final hoy = DateTime.now();
    return _pedidos.where((p) {
      return p.fechaPedido.year == hoy.year &&
             p.fechaPedido.month == hoy.month &&
             p.fechaPedido.day == hoy.day;
    }).toList();
  }

  // Pedidos pendientes
  List<Pedido> get pedidosPendientesList {
    return _pedidos.where((p) => p.estado == 'pendiente').toList();
  }

  int get pedidosPendientes => pedidosPendientesList.length;

  final ApiService _apiService = ApiService();

  // Cargar todos los pedidos
  Future<void> cargarPedidos() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _pedidos = await _apiService.getPedidos();
    } catch (e) {
      _error = e.toString();
      print('Error cargando pedidos: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cargar solo pedidos de hoy
  Future<void> cargarPedidosHoy() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _pedidos = await _apiService.getPedidosHoy();
    } catch (e) {
      _error = e.toString();
      print('Error cargando pedidos hoy: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Crear un pedido
  Future<bool> crearPedido(Pedido pedido) async {
    _isLoading = true;
    notifyListeners();

    try {
      final nuevo = await _apiService.createPedido(pedido);
      _pedidos.add(nuevo);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Actualizar estado del pedido
  Future<bool> actualizarEstadoPedido(int id, String nuevoEstado) async {
    try {
      final success = await _apiService.updatePedidoEstado(id, nuevoEstado);
      if (success) {
        final index = _pedidos.indexWhere((p) => p.id == id);
        if (index != -1) {
          final pedido = _pedidos[index];
          _pedidos[index] = Pedido(
            id: pedido.id,
            cliente: pedido.cliente,
            items: pedido.items,
            total: pedido.total,
            estado: nuevoEstado,
            fechaPedido: pedido.fechaPedido,
            fechaEntrega: DateTime.now(),
            notas: pedido.notas,
          );
        }
        notifyListeners();
      }
      return success;
    } catch (e) {
      print('Error actualizando estado: $e');
      return false;
    }
  }
}