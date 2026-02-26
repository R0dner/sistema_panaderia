// lib/screens/ventas_panaderia.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pan_provider.dart';
import '../providers/caja_provider.dart';
import '../providers/auth_provider.dart';
import '../models/pan.dart';
import '../services/api_service.dart';

class VentasPanaderia extends StatefulWidget {
  const VentasPanaderia({super.key});

  @override
  State<VentasPanaderia> createState() => _VentasPanaderiaState();
}

class _VentasPanaderiaState extends State<VentasPanaderia> {
  final List<Map<String, dynamic>> _carrito = [];
  Pan? _panSeleccionado;
  final _cantidadController = TextEditingController();
  bool _isLoading = false;
  final ApiService _apiService = ApiService();

  @override
  Widget build(BuildContext context) {
    final panProvider = Provider.of<PanProvider>(context);
    final cajaProvider = Provider.of<CajaProvider>(context);

    if (!cajaProvider.cajaAbierta) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('La caja está cerrada'),
            const SizedBox(height: 8),
            const Text('Abre la caja para comenzar a vender'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _abrirCaja,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.brown,
                foregroundColor: Colors.white,
              ),
              child: const Text('Abrir Caja'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Panel izquierdo - Selección de panes
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Seleccionar Panes',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1.2,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: panProvider.panes.length,
                      itemBuilder: (context, index) {
                        final pan = panProvider.panes[index];
                        return Card(
                          elevation: 2,
                          child: InkWell(
                            onTap: () => _seleccionarPan(pan),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    pan.tipo == 'dulce' ? Icons.cake : Icons.bakery_dining,
                                    color: Colors.brown,
                                    size: 32,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    pan.nombre,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                    textAlign: TextAlign.center,
                                  ),
                                  if (pan.enOferta)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.orange,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text('OFERTA', style: TextStyle(color: Colors.white, fontSize: 8)),
                                    ),
                                  Text(
                                    '\$${pan.precioActual.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: pan.enOferta ? Colors.orange : Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text('Stock: ${pan.stock}', style: const TextStyle(fontSize: 10)),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Panel derecho - Carrito
            Expanded(
              flex: 1,
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Carrito de Ventas',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      
                      if (_panSeleccionado != null) ...[
                        Text('Pan seleccionado: ${_panSeleccionado!.nombre}'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _cantidadController,
                                decoration: const InputDecoration(
                                  labelText: 'Cantidad',
                                  border: OutlineInputBorder(),
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _agregarAlCarrito,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                              child: const Text('Agregar'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],

                      Expanded(
                        child: _carrito.isEmpty
                            ? const Center(child: Text('Carrito vacío'))
                            : ListView.builder(
                                itemCount: _carrito.length,
                                itemBuilder: (context, index) {
                                  final item = _carrito[index];
                                  return ListTile(
                                    title: Text(item['nombre']),
                                    subtitle: Text('${item['cantidad']} x \$${item['precio'].toStringAsFixed(2)}'),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '\$${(item['cantidad'] * item['precio']).toStringAsFixed(2)}',
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                                          onPressed: () => _eliminarDelCarrito(index),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),

                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          Text(
                            '\$${_calcularTotal().toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _carrito.isEmpty || _isLoading ? null : _procesarVenta,
                          icon: const Icon(Icons.shopping_cart_checkout),
                          label: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text('PROCESAR VENTA'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.brown,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _seleccionarPan(Pan pan) {
    setState(() {
      _panSeleccionado = pan;
      _cantidadController.clear();
    });
  }

  void _agregarAlCarrito() {
    if (_panSeleccionado == null) return;
    
    final cantidad = int.tryParse(_cantidadController.text);
    if (cantidad == null || cantidad <= 0) {
      _mostrarError('Cantidad inválida');
      return;
    }

    if (cantidad > _panSeleccionado!.stock) {
      _mostrarError('Stock insuficiente. Disponible: ${_panSeleccionado!.stock}');
      return;
    }

    setState(() {
      _carrito.add({
        'id': _panSeleccionado!.id,
        'nombre': _panSeleccionado!.nombre,
        'precio': _panSeleccionado!.precioActual,
        'cantidad': cantidad,
      });
      _panSeleccionado = null;
      _cantidadController.clear();
    });
  }

  void _eliminarDelCarrito(int index) {
    setState(() => _carrito.removeAt(index));
  }

  double _calcularTotal() {
    return _carrito.fold(0.0, (sum, item) => sum + (item['cantidad'] * item['precio']));
  }

  Future<void> _procesarVenta() async {
    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.token == null) throw Exception('No hay sesión');

      final productosVendidos = _carrito.map((item) {
        return {'id': item['id'], 'cantidad': item['cantidad']};
      }).toList();

      final resultado = await _apiService.registrarVenta(productosVendidos, authProvider.token!);

      if (context.mounted) {
        await Provider.of<PanProvider>(context, listen: false).cargarPanes();
        Provider.of<CajaProvider>(context, listen: false).registrarVenta(_calcularTotal());

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ Venta registrada: \$${_calcularTotal().toStringAsFixed(2)}'), backgroundColor: Colors.green),
        );

        setState(() => _carrito.clear());
      }
    } catch (e) {
      if (context.mounted) _mostrarError(e.toString());
    } finally {
      if (context.mounted) setState(() => _isLoading = false);
    }
  }

  void _mostrarError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ $msg'), backgroundColor: Colors.red));
  }

  Future<void> _abrirCaja() async {
    final controller = TextEditingController();
    
    final monto = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Abrir Caja'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Monto inicial',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final monto = double.tryParse(controller.text);
              if (monto != null && monto > 0) {
                Navigator.pop(ctx, monto);
              } else {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('Ingresa un monto válido')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.brown,
              foregroundColor: Colors.white,
            ),
            child: const Text('Abrir'),
          ),
        ],
      ),
    );

    if (monto != null) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final cajaProvider = Provider.of<CajaProvider>(context, listen: false);
      
      if (authProvider.token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error: No hay sesión activa'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      
      final exito = await cajaProvider.abrirCaja(monto, authProvider.token!);
      
      if (context.mounted) {
        if (exito) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ Caja abierta con \$${monto.toStringAsFixed(2)}'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Error al abrir caja: ${cajaProvider.error ?? "Desconocido"}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}