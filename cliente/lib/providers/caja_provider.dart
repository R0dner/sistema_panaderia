// lib/providers/caja_provider.dart

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/caja.dart';

class CajaProvider extends ChangeNotifier {
  Caja? _cajaActual;
  double _ventasHoy = 0;
  int _cantidadVentasHoy = 0;
  bool _isLoading = false;
  String? _error;

  // Getters
  Caja? get cajaActual => _cajaActual;
  double get ventasHoy => _ventasHoy;
  int get cantidadVentasHoy => _cantidadVentasHoy;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  // Estado de caja
  bool get cajaAbierta => _cajaActual?.estado == 'abierta';
  double? get montoActual => _cajaActual?.montoFinal ?? _cajaActual?.montoInicial;
  double get totalVentasHoy => _ventasHoy;

  final ApiService _apiService = ApiService();

  // Cargar estado de caja
  Future<void> cargarEstadoCaja() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _cajaActual = await _apiService.getCajaActual();
      print('📊 Caja actual cargada: ${_cajaActual?.estado} - ${_cajaActual?.montoInicial}');
      await cargarVentasHoy();
    } catch (e) {
      _error = e.toString();
      print('Error cargando caja: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cargar ventas del día
  Future<void> cargarVentasHoy() async {
    try {
      final ventas = await _apiService.getVentasHoy();
      
      // Convertir correctamente los valores
      dynamic totalValue = ventas['total'] ?? 0;
      dynamic cantidadValue = ventas['cantidad'] ?? 0;
      
      if (totalValue is String) {
        _ventasHoy = double.tryParse(totalValue) ?? 0.0;
      } else if (totalValue is int) {
        _ventasHoy = totalValue.toDouble();
      } else if (totalValue is double) {
        _ventasHoy = totalValue;
      } else {
        _ventasHoy = 0.0;
      }
      
      if (cantidadValue is String) {
        _cantidadVentasHoy = int.tryParse(cantidadValue) ?? 0;
      } else if (cantidadValue is int) {
        _cantidadVentasHoy = cantidadValue;
      } else if (cantidadValue is double) {
        _cantidadVentasHoy = cantidadValue.toInt();
      } else {
        _cantidadVentasHoy = 0;
      }
      
      print('💰 Ventas hoy cargadas: total=$_ventasHoy, cantidad=$_cantidadVentasHoy');
    } catch (e) {
      print('Error cargando ventas hoy: $e');
    }
  }

  // Abrir caja
  Future<bool> abrirCaja(double montoInicial, String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔓 Intentando abrir caja con monto: $montoInicial');
      
      final caja = await _apiService.abrirCaja(montoInicial, token);
      
      if (caja != null) {
        _cajaActual = caja;
        print('✅ Caja abierta exitosamente: ID ${caja.id}');
        return true;
      } else {
        _error = 'No se pudo abrir la caja';
        print('❌ Error: Respuesta null del servidor');
        return false;
      }
    } catch (e) {
      _error = e.toString();
      print('❌ Error abriendo caja: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cerrar caja - CORREGIDO: recibe token como parámetro
  Future<Map<String, dynamic>?> cerrarCaja(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('🔒 Intentando cerrar caja');
      final resultado = await _apiService.cerrarCaja(token);
      
      if (resultado != null) {
        print('✅ Caja cerrada exitosamente');
        await cargarEstadoCaja(); // Recargar para actualizar estado
      } else {
        print('❌ Error: Respuesta null al cerrar caja');
      }
      
      return resultado;
    } catch (e) {
      _error = e.toString();
      print('❌ Error cerrando caja: $e');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Registrar venta (actualiza contadores)
  void registrarVenta(double monto) {
    _ventasHoy += monto;
    _cantidadVentasHoy++;
    notifyListeners();
  }
}