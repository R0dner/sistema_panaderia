// lib/screens/gestion_panes_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pan_provider.dart';
import '../providers/auth_provider.dart';
import '../models/pan.dart';

class GestionPanesScreen extends StatefulWidget {
  const GestionPanesScreen({super.key});

  @override
  State<GestionPanesScreen> createState() => _GestionPanesScreenState();
}

class _GestionPanesScreenState extends State<GestionPanesScreen> {
  bool _showForm = false;
  final _formKey = GlobalKey<FormState>();
  
  // Controladores para el formulario
  final _nombreController = TextEditingController();
  final _precioController = TextEditingController();
  final _stockController = TextEditingController();
  final _stockMinimoController = TextEditingController();
  final _precioOfertaController = TextEditingController();
  final _descripcionController = TextEditingController();
  
  bool _enOferta = false;
  String _tipoSeleccionado = 'dulce';
  Pan? _panEditando;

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
                const Text(
                  'Gestión de Panes',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _showForm = !_showForm;
                      if (!_showForm) _limpiarFormulario();
                    });
                  },
                  icon: Icon(_showForm ? Icons.close : Icons.add),
                  label: Text(_showForm ? 'Cancelar' : 'Nuevo Pan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _showForm ? Colors.grey : Colors.brown,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            const Text('Administra los productos de la panadería'),
            const SizedBox(height: 16),

            // Formulario (si está visible)
            if (_showForm) _buildFormulario(),

            // Lista de panes - ENVUELTA EN EXPANDED PARA EVITAR OVERFLOW
            Expanded(
              child: Consumer<PanProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.error != null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error, color: Colors.red, size: 48),
                          const SizedBox(height: 16),
                          Text('Error: ${provider.error}'),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => provider.cargarPanes(),
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (provider.panes.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bakery_dining, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('No hay panes registrados'),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: provider.panes.length,
                    itemBuilder: (context, index) {
                      final pan = provider.panes[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: pan.tipo == 'dulce' 
                                ? Colors.pink.shade100 
                                : pan.tipo == 'integral'
                                    ? Colors.brown.shade100
                                    : Colors.orange.shade100,
                            child: Icon(
                              pan.tipo == 'dulce' 
                                  ? Icons.cake 
                                  : pan.tipo == 'integral'
                                      ? Icons.health_and_safety
                                      : Icons.bakery_dining,
                              color: pan.tipo == 'dulce' 
                                  ? Colors.pink 
                                  : pan.tipo == 'integral'
                                      ? Colors.brown
                                      : Colors.orange,
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  pan.nombre,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              if (pan.enOferta)
                                Container(
                                  margin: const EdgeInsets.only(left: 8),
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.orange,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'OFERTA',
                                    style: TextStyle(color: Colors.white, fontSize: 10),
                                  ),
                                ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Stock: ${pan.stock} (Mín: ${pan.stockMinimo})'),
                              if (pan.enOferta)
                                Text(
                                  'Precio: \$${pan.precioActual.toStringAsFixed(2)} (Antes: \$${pan.precio.toStringAsFixed(2)})',
                                  style: const TextStyle(color: Colors.orange),
                                )
                              else
                                Text('Precio: \$${pan.precio.toStringAsFixed(2)}'),
                            ],
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'editar') {
                                _editarPan(pan);
                              } else if (value == 'stock') {
                                _ajustarStock(pan);
                              } else if (value == 'eliminar') {
                                _eliminarPan(context, provider, pan);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'editar',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, color: Colors.blue),
                                    SizedBox(width: 8),
                                    Text('Editar'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'stock',
                                child: Row(
                                  children: [
                                    Icon(Icons.tune, color: Colors.green),
                                    SizedBox(width: 8),
                                    Text('Ajustar Stock'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'eliminar',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('Eliminar'),
                                  ],
                                ),
                              ),
                            ],
                          ),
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

  Widget _buildFormulario() {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del Pan',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.bakery_dining),
                ),
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _tipoSeleccionado,
                decoration: const InputDecoration(
                  labelText: 'Tipo',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: const [
                  DropdownMenuItem(value: 'dulce', child: Text('Dulce')),
                  DropdownMenuItem(value: 'salado', child: Text('Salado')),
                  DropdownMenuItem(value: 'integral', child: Text('Integral')),
                ],
                onChanged: (v) => setState(() => _tipoSeleccionado = v!),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _precioController,
                      decoration: const InputDecoration(
                        labelText: 'Precio',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? 'Requerido' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _stockController,
                      decoration: const InputDecoration(
                        labelText: 'Stock',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.numbers),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? 'Requerido' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stockMinimoController,
                decoration: const InputDecoration(
                  labelText: 'Stock Mínimo',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.warning),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                title: const Text('En Oferta'),
                value: _enOferta,
                onChanged: (v) => setState(() => _enOferta = v!),
              ),
              if (_enOferta) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _precioOfertaController,
                  decoration: const InputDecoration(
                    labelText: 'Precio de Oferta',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.local_offer),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _limpiarFormulario,
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _guardarPan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.brown,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(_panEditando == null ? 'Guardar' : 'Actualizar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _limpiarFormulario() {
    _nombreController.clear();
    _precioController.clear();
    _stockController.clear();
    _stockMinimoController.clear();
    _precioOfertaController.clear();
    _descripcionController.clear();
    _enOferta = false;
    _tipoSeleccionado = 'dulce';
    _panEditando = null;
    setState(() => _showForm = false);
  }

  Future<void> _guardarPan() async {
    if (!_formKey.currentState!.validate()) return;

    final pan = Pan(
      id: _panEditando?.id ?? 0,
      nombre: _nombreController.text,
      tipo: _tipoSeleccionado,
      precio: double.parse(_precioController.text),
      stock: int.parse(_stockController.text),
      stockMinimo: int.tryParse(_stockMinimoController.text) ?? 5,
      enOferta: _enOferta,
      precioOferta: _enOferta ? double.tryParse(_precioOfertaController.text) : null,
      descripcion: _descripcionController.text,
    );

    final provider = Provider.of<PanProvider>(context, listen: false);
    bool exito;

    if (_panEditando == null) {
      exito = await provider.agregarPan(pan);
    } else {
      exito = await provider.actualizarPan(pan.id, pan);
    }

    if (exito && context.mounted) {
      _limpiarFormulario();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pan ${_panEditando == null ? 'agregado' : 'actualizado'}'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _editarPan(Pan pan) {
    setState(() {
      _panEditando = pan;
      _nombreController.text = pan.nombre;
      _tipoSeleccionado = pan.tipo;
      _precioController.text = pan.precio.toString();
      _stockController.text = pan.stock.toString();
      _stockMinimoController.text = pan.stockMinimo.toString();
      _enOferta = pan.enOferta;
      if (pan.enOferta && pan.precioOferta != null) {
        _precioOfertaController.text = pan.precioOferta!.toString();
      }
      _descripcionController.text = pan.descripcion ?? '';
      _showForm = true;
    });
  }

  void _ajustarStock(Pan pan) {
    final cantidadController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Ajustar Stock: ${pan.nombre}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Stock actual: ${pan.stock}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 12),
            TextField(
              controller: cantidadController,
              decoration: const InputDecoration(
                labelText: 'Cantidad (+ para aumentar, - para disminuir)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final cantidad = int.tryParse(cantidadController.text);
              if (cantidad != null && cantidad != 0) {
                final motivo = cantidad > 0 ? 'Ajuste manual' : 'Baja manual';
                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                final panProvider = Provider.of<PanProvider>(context, listen: false);
                
                Navigator.pop(ctx);
                
                final exito = await panProvider.ajustarStock(
                  pan.id, 
                  cantidad, 
                  motivo, 
                  authProvider.token ?? ''
                );
                
                if (exito && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Stock ajustado correctamente'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } else {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cantidad inválida'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.brown,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ajustar'),
          ),
        ],
      ),
    );
  }

  void _eliminarPan(BuildContext context, PanProvider provider, Pan pan) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de eliminar "${pan.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final exito = await provider.eliminarPan(pan.id);
              if (exito && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Pan eliminado'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _precioController.dispose();
    _stockController.dispose();
    _stockMinimoController.dispose();
    _precioOfertaController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }
}