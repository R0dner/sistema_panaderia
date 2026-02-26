// lib/models/caja.dart

class Caja {
  final int id;
  final double montoInicial;
  final double? montoFinal;
  final DateTime fechaApertura;
  final DateTime? fechaCierre;
  final String estado; // 'abierta', 'cerrada'
  final double totalVentas;
  final int cantidadVentas;
  final String? usuarioApertura;
  final String? usuarioCierre;

  Caja({
    required this.id,
    required this.montoInicial,
    this.montoFinal,
    required this.fechaApertura,
    this.fechaCierre,
    required this.estado,
    this.totalVentas = 0,
    this.cantidadVentas = 0,
    this.usuarioApertura,
    this.usuarioCierre,
  });

  factory Caja.fromJson(Map<String, dynamic> json) {
    return Caja(
      id: json['id'] ?? 0,
      montoInicial: (json['monto_inicial'] ?? 0).toDouble(),
      montoFinal: json['monto_final']?.toDouble(),
      fechaApertura: DateTime.parse(json['fecha_apertura'] ?? DateTime.now()),
      fechaCierre: json['fecha_cierre'] != null 
          ? DateTime.parse(json['fecha_cierre']) 
          : null,
      estado: json['estado'] ?? 'cerrada',
      totalVentas: (json['total_ventas'] ?? 0).toDouble(),
      cantidadVentas: json['cantidad_ventas'] ?? 0,
      usuarioApertura: json['usuario_apertura'],
      usuarioCierre: json['usuario_cierre'],
    );
  }
}