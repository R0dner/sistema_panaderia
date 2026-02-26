// lib/models/pan.dart

class Pan {
  final int id;
  final String nombre;
  final String tipo; // 'dulce', 'salado', 'integral'
  final double precio;
  final int stock;
  final int stockMinimo;
  final bool enOferta;
  final double? precioOferta;
  final String? imagenUrl;
  final String? descripcion;

  Pan({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.precio,
    required this.stock,
    required this.stockMinimo,
    this.enOferta = false,
    this.precioOferta,
    this.imagenUrl,
    this.descripcion,
  });

  factory Pan.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    int toInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is double) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return Pan(
      id: toInt(json['id']),
      nombre: json['nombre'] ?? '',
      tipo: json['tipo'] ?? 'dulce',
      precio: toDouble(json['precio']),
      stock: toInt(json['stock']),
      stockMinimo: toInt(json['stock_minimo']),
      enOferta: json['en_oferta'] == 1 || json['en_oferta'] == true,
      precioOferta: toDouble(json['precio_oferta']),
      imagenUrl: json['imagen_url'],
      descripcion: json['descripcion'],
    );
  }

  // Precio actual (con oferta si aplica)
  double get precioActual => enOferta && precioOferta != null ? precioOferta! : precio;

  // Para mostrar stock bajo
  bool get stockBajo => stock <= stockMinimo;

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'tipo': tipo,
      'precio': precio,
      'stock': stock,
      'stock_minimo': stockMinimo,
      'en_oferta': enOferta ? 1 : 0,
      'precio_oferta': precioOferta,
      'imagen_url': imagenUrl,
      'descripcion': descripcion,
    };
  }
}