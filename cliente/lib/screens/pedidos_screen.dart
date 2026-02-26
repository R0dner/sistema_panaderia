// lib/screens/pedidos_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pedido_provider.dart';
import '../providers/pan_provider.dart';
import '../models/pedido.dart';
import '../models/pan.dart';

class PedidosScreen extends StatefulWidget {
  const PedidosScreen({super.key});

  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  bool _showNuevoPedido = false;
  final _clienteController = TextEditingController();
  final _notasController = TextEditingController();
  List<Map<String, dynamic>> _itemsPedido = [];
  Pan? _panSeleccionado;
  final _cantidadController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabecera
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Pedidos del Día', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                ElevatedButton.icon(
                  onPressed: () => setState(() => _showNuevoPedido = !_showNuevoPedido),
                  icon: Icon(_showNuevoPedido ? Icons.close : Icons.add),
                  label: Text(_showNuevoPedido ? 'Cancelar' : 'Nuevo Pedido'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _showNuevoPedido ? Colors.grey : Colors.brown,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Gestiona los pedidos de los clientes'),
            const SizedBox(height: 16),

            // Formulario nuevo pedido
            if (_showNuevoPedido) _buildNuevoPedido(),

            // Lista de pedidos
            Expanded(
              child: Consumer<PedidoProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.pedidos.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('No hay pedidos hoy'),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: provider.pedidos.length,
                    itemBuilder: (context, index) {
                      final pedido = provider.pedidos[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ExpansionTile(
                          leading: CircleAvatar(
                            backgroundColor: _getColorEstado(pedido.estado).withOpacity(0.2),
                            child: Icon(_getIconEstado(pedido.estado), color: _getColorEstado(pedido.estado)),
                          ),
                          title: Text(pedido.cliente),
                          subtitle: Text('${pedido.items.length} productos · \$${pedido.total.toStringAsFixed(2)}'),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getColorEstado(pedido.estado).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              pedido.estado.toUpperCase(),
                              style: TextStyle(color: _getColorEstado(pedido.estado), fontSize: 11),
                            ),
                          ),
                          children: [
                            ...pedido.items.map((item) => Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              child: Row(
                                children: [
                                  Expanded(child: Text(item.panNombre)),
                                  Text('${item.cantidad} x \$${item.precioUnitario.toStringAsFixed(2)}'),
                                  const SizedBox(width: 8),
                                  Text('\$${item.subtotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                            )),
                            const Divider(),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  _buildEstadoButton(pedido, 'pendiente', Colors.orange),
                                  _buildEstadoButton(pedido, 'preparando', Colors.blue),
                                  _buildEstadoButton(pedido, 'listo', Colors.green),
                                  _buildEstadoButton(pedido, 'entregado', Colors.grey),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNuevoPedido() {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _clienteController,
              decoration: const InputDecoration(
                labelText: 'Nombre del cliente',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            
            // Selector de productos
            Consumer<PanProvider>(
              builder: (context, provider, child) {
                return Column(
                  children: [
                    DropdownButtonFormField<Pan>(
                      value: _panSeleccionado,
                      hint: const Text('Seleccionar pan'),
                      items: provider.panes.map((p) {
                        return DropdownMenuItem(value: p, child: Text('${p.nombre} - \$${p.precioActual.toStringAsFixed(2)}'));
                      }).toList(),
                      onChanged: (p) => setState(() => _panSeleccionado = p),
                    ),
                    if (_panSeleccionado != null) ...[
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
                            onPressed: _agregarItem,
                            child: const Text('Agregar'),
                          ),
                        ],
                      ),
                    ],
                  ],
                );
              },
            ),

            const SizedBox(height: 12),
            
            // Items agregados
            if (_itemsPedido.isNotEmpty) ...[
              const Divider(),
              ..._itemsPedido.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(child: Text(item['nombre'])),
                    Text('${item['cantidad']} x \$${item['precio'].toStringAsFixed(2)}'),
                    const SizedBox(width: 8),
                    Text('\$${(item['cantidad'] * item['precio']).toStringAsFixed(2)}'),
                    IconButton(
                      icon: const Icon(Icons.close, size: 16, color: Colors.red),
                      onPressed: () => setState(() => _itemsPedido.remove(item)),
                    ),
                  ],
                ),
              )),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('\$${_calcularTotalPedido().toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notasController,
                decoration: const InputDecoration(
                  labelText: 'Notas',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _guardarPedido,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.brown,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('GUARDAR PEDIDO'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _agregarItem() {
    if (_panSeleccionado == null) return;
    final cantidad = int.tryParse(_cantidadController.text);
    if (cantidad == null || cantidad <= 0) return;

    setState(() {
      _itemsPedido.add({
        'id': _panSeleccionado!.id,
        'nombre': _panSeleccionado!.nombre,
        'precio': _panSeleccionado!.precioActual,
        'cantidad': cantidad,
      });
      _panSeleccionado = null;
      _cantidadController.clear();
    });
  }

  double _calcularTotalPedido() {
    return _itemsPedido.fold(0.0, (sum, item) => sum + (item['cantidad'] * item['precio']));
  }

  Future<void> _guardarPedido() async {
    if (_clienteController.text.isEmpty || _itemsPedido.isEmpty) return;

    final items = _itemsPedido.map((item) {
      return ItemPedido(
        panId: item['id'],
        panNombre: item['nombre'],
        cantidad: item['cantidad'],
        precioUnitario: item['precio'],
        subtotal: item['cantidad'] * item['precio'],
      );
    }).toList();

    final pedido = Pedido(
      id: 0,
      cliente: _clienteController.text,
      items: items,
      total: _calcularTotalPedido(),
      estado: 'pendiente',
      fechaPedido: DateTime.now(),
      notas: _notasController.text,
    );

    final provider = Provider.of<PedidoProvider>(context, listen: false);
    final exito = await provider.crearPedido(pedido);

    if (exito && context.mounted) {
      setState(() {
        _showNuevoPedido = false;
        _clienteController.clear();
        _notasController.clear();
        _itemsPedido.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pedido creado')),
      );
    }
  }

  Widget _buildEstadoButton(Pedido pedido, String estado, Color color) {
    return TextButton(
      onPressed: pedido.estado == estado ? null : () => _cambiarEstado(pedido.id, estado),
      style: TextButton.styleFrom(
        foregroundColor: pedido.estado == estado ? Colors.grey : color,
        backgroundColor: pedido.estado == estado ? Colors.grey.shade200 : color.withOpacity(0.1),
      ),
      child: Text(estado.toUpperCase()),
    );
  }

  Future<void> _cambiarEstado(int id, String nuevoEstado) async {
    final provider = Provider.of<PedidoProvider>(context, listen: false);
    await provider.actualizarEstadoPedido(id, nuevoEstado);
  }

  Color _getColorEstado(String estado) {
    switch (estado) {
      case 'pendiente': return Colors.orange;
      case 'preparando': return Colors.blue;
      case 'listo': return Colors.green;
      case 'entregado': return Colors.grey;
      default: return Colors.grey;
    }
  }

  IconData _getIconEstado(String estado) {
    switch (estado) {
      case 'pendiente': return Icons.hourglass_empty;
      case 'preparando': return Icons.kitchen;
      case 'listo': return Icons.check_circle;
      case 'entregado': return Icons.done_all;
      default: return Icons.receipt;
    }
  }
}