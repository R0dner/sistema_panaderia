// lib/services/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/usuario.dart';
import '../models/movimiento.dart';
import '../models/pan.dart';
import '../models/pedido.dart';
import '../models/caja.dart';

class ApiService {
  static const String _baseUrl = 'http://localhost:3000/api';

  // ==================== AUTENTICACIÓN ====================

  // Login
  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      print('Intentando login con: $email');
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      print('Respuesta login status: ${response.statusCode}');
      print('Respuesta login body: ${response.body}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        print('Error en login: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error en login (catch): $e');
      return null;
    }
  }

  // Registrar usuario (solo admin)
  Future<Map<String, dynamic>?> registrarUsuario(
    String nombre, 
    String email, 
    String password, 
    String rol,
    String token
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/register'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'nombre': nombre,
          'email': email,
          'password': password,
          'rol': rol,
        }),
      );

      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        print('Error registrando usuario: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error en registrarUsuario: $e');
      return null;
    }
  }

  // Obtener todos los usuarios (solo admin)
  Future<List<Usuario>> getUsuarios(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/auth/usuarios'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => Usuario.fromJson(json)).toList();
      } else {
        print('Error obteniendo usuarios: ${response.statusCode} - ${response.body}');
        return [];
      }
    } catch (e) {
      print('Error en getUsuarios: $e');
      return [];
    }
  }

  // Actualizar usuario
  Future<bool> actualizarUsuario(int id, Map<String, dynamic> datos, String token) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/auth/usuarios/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(datos),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en actualizarUsuario: $e');
      return false;
    }
  }

  // Eliminar usuario
  Future<bool> eliminarUsuario(int id, String token) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/auth/usuarios/$id'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error en eliminarUsuario: $e');
      return false;
    }
  }

  // ==================== MOVIMIENTOS (para reportes) ====================

  // Obtener historial de movimientos
  Future<List<Movimiento>> getMovimientos(int limite) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/movimientos?limite=$limite'),
      );
      
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => Movimiento.fromJson(json)).toList();
      } else {
        throw Exception('Error cargando movimientos');
      }
    } catch (e) {
      print('Error en getMovimientos: $e');
      throw Exception('Error de conexión');
    }
  }

  // ==================== PANES ====================

  // Obtener todos los panes
  Future<List<Pan>> getPanes() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/panes'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => Pan.fromJson(json)).toList();
      }
      throw Exception('Error cargando panes');
    } catch (e) {
      print('Error en getPanes: $e');
      throw Exception('Error de conexión');
    }
  }

  // Crear un pan
  Future<Pan> createPan(Pan pan) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/panes'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(pan.toJson()),
      );
      if (response.statusCode == 201) {
        return Pan.fromJson(json.decode(response.body));
      }
      throw Exception('Error creando pan');
    } catch (e) {
      throw Exception('Error de conexión');
    }
  }

  // Actualizar un pan
  Future<Pan> updatePan(int id, Pan pan) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/panes/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(pan.toJson()),
      );
      if (response.statusCode == 200) {
        return Pan.fromJson(json.decode(response.body));
      }
      throw Exception('Error actualizando pan');
    } catch (e) {
      throw Exception('Error de conexión');
    }
  }

  // Eliminar un pan
  Future<void> deletePan(int id) async {
    try {
      await http.delete(Uri.parse('$_baseUrl/panes/$id'));
    } catch (e) {
      throw Exception('Error eliminando pan');
    }
  }

  // ==================== VENTAS ====================

  // Registrar una venta
  Future<Map<String, dynamic>> registrarVenta(
      List<Map<String, dynamic>> productosVendidos, 
      String token
    ) async {
      try {
        final response = await http.post(
          Uri.parse('$_baseUrl/ventas'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: json.encode({'productosVendidos': productosVendidos}),
        );

        if (response.statusCode == 200) {
          return json.decode(response.body);
        } else {
          print('Error en venta: ${response.statusCode} - ${response.body}');
          throw Exception('Error al registrar venta: ${response.body}');
        }
      } catch (e) {
        print('Error en registrarVenta: $e');
        throw Exception('Error de conexión');
      }
    }

  // ==================== PEDIDOS ====================

  // Obtener todos los pedidos
  Future<List<Pedido>> getPedidos() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/pedidos'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => Pedido.fromJson(json)).toList();
      }
      throw Exception('Error cargando pedidos');
    } catch (e) {
      throw Exception('Error de conexión');
    }
  }

  // Obtener pedidos de hoy
  Future<List<Pedido>> getPedidosHoy() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/pedidos/hoy'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => Pedido.fromJson(json)).toList();
      }
      throw Exception('Error cargando pedidos hoy');
    } catch (e) {
      throw Exception('Error de conexión');
    }
  }

  // Crear un pedido
  Future<Pedido> createPedido(Pedido pedido) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/pedidos'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(pedido.toJson()),
      );
      if (response.statusCode == 201) {
        return Pedido.fromJson(json.decode(response.body));
      }
      throw Exception('Error creando pedido');
    } catch (e) {
      throw Exception('Error de conexión');
    }
  }

  // Actualizar estado del pedido
  Future<bool> updatePedidoEstado(int id, String estado) async {
    try {
      final response = await http.patch(
        Uri.parse('$_baseUrl/pedidos/$id/estado'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'estado': estado}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

// ==================== CAJA ====================

  // Obtener caja actual (NO necesita token)
  Future<Caja?> getCajaActual() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/caja/actual'));
      if (response.statusCode == 200) {
        if (response.body.isNotEmpty && response.body != 'null') {
          return Caja.fromJson(json.decode(response.body));
        }
      }
      return null;
    } catch (e) {
      print('Error en getCajaActual: $e');
      return null;
    }
  }

  // Obtener ventas de hoy (NO necesita token)
  Future<Map<String, dynamic>> getVentasHoy() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/ventas/hoy'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return {'total': 0, 'cantidad': 0};
    } catch (e) {
      print('Error en getVentasHoy: $e');
      return {'total': 0, 'cantidad': 0};
    }
  }

  // Abrir caja (SÍ necesita token)
  Future<Caja?> abrirCaja(double montoInicial, String token) async {
    try {
      print('📤 Abriendo caja con token: ${token.substring(0, 15)}...');
      
      final response = await http.post(
        Uri.parse('$_baseUrl/caja/abrir'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'monto_inicial': montoInicial}),
      );

      print('📥 Status: ${response.statusCode}');
      print('📥 Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Caja.fromJson(json.decode(response.body));
      } else {
        print('Error abriendo caja: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error en abrirCaja: $e');
      return null;
    }
  }

  // Cerrar caja (SÍ necesita token)
  Future<Map<String, dynamic>?> cerrarCaja(String token) async {
    try {
      print('📤 Cerrando caja con token: ${token.substring(0, 15)}...');
      
      final response = await http.post(
        Uri.parse('$_baseUrl/caja/cerrar'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📥 Status: ${response.statusCode}');
      print('📥 Body: ${response.body}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      print('Error en cerrarCaja: $e');
      return null;
    }
  }

  // ==================== AJUSTES DE STOCK ====================

  // Ajustar stock manualmente
  Future<Map<String, dynamic>> ajustarStock(int id, int cantidad, String motivo, String token) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/panes/ajustar-stock'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'id': id,
          'cantidad': cantidad,
          'motivo': motivo,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['error'] ?? 'Error al ajustar stock');
      }
    } catch (e) {
      print('Error en ajustarStock: $e');
      throw Exception('Error de conexión');
    }
  }
}