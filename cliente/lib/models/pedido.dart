// lib/models/pedido.dart

class Pedido {
  final int id;
  final String cliente;
  final List<ItemPedido> items;
  final double total;
  final String estado; // 'pendiente', 'preparando', 'listo', 'entregado'
  final DateTime fechaPedido;
  final DateTime? fechaEntrega;
  final String? notas;

  Pedido({
    required this.id,
    required this.cliente,
    required this.items,
    required this.total,
    required this.estado,
    required this.fechaPedido,
    this.fechaEntrega,
    this.notas,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) {
    return Pedido(
      id: json['id'] ?? 0,
      cliente: json['cliente'] ?? '',
      items: (json['items'] as List? ?? [])
          .map((i) => ItemPedido.fromJson(i))
          .toList(),
      total: (json['total'] ?? 0).toDouble(),
      estado: json['estado'] ?? 'pendiente',
      fechaPedido: DateTime.parse(json['fecha_pedido'] ?? DateTime.now()),
      fechaEntrega: json['fecha_entrega'] != null 
          ? DateTime.parse(json['fecha_entrega']) 
          : null,
      notas: json['notas'],
    );
  }

  // MÉTODO NUEVO - para enviar datos al backend
  Map<String, dynamic> toJson() {
    return {
      'cliente': cliente,
      'items': items.map((i) => i.toJson()).toList(),
      'total': total,
      'estado': estado,
      'fecha_pedido': fechaPedido.toIso8601String(),
      'fecha_entrega': fechaEntrega?.toIso8601String(),
      'notas': notas,
    };
  }
}

class ItemPedido {
  final int panId;
  final String panNombre;
  final int cantidad;
  final double precioUnitario;
  final double subtotal;

  ItemPedido({
    required this.panId,
    required this.panNombre,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
  });

  factory ItemPedido.fromJson(Map<String, dynamic> json) {
    return ItemPedido(
      panId: json['pan_id'] ?? 0,
      panNombre: json['pan_nombre'] ?? '',
      cantidad: json['cantidad'] ?? 0,
      precioUnitario: (json['precio_unitario'] ?? 0).toDouble(),
      subtotal: (json['subtotal'] ?? 0).toDouble(),
    );
  }

  // MÉTODO NUEVO - para enviar datos al backend
  Map<String, dynamic> toJson() {
    return {
      'pan_id': panId,
      'pan_nombre': panNombre,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'subtotal': subtotal,
    };
  }
}