// lib/screens/cierre_caja_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/caja_provider.dart';
import '../providers/auth_provider.dart';

class CierreCajaScreen extends StatefulWidget {
  const CierreCajaScreen({super.key});

  @override
  State<CierreCajaScreen> createState() => _CierreCajaScreenState();
}

class _CierreCajaScreenState extends State<CierreCajaScreen> {
  @override
  Widget build(BuildContext context) {
    final cajaProvider = Provider.of<CajaProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    if (!cajaProvider.cajaAbierta) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('La caja está cerrada', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            const Text('No hay información para mostrar'),
          ],
        ),
      );
    }

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cierre de Caja',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Resumen del día y cierre de operaciones'),
            const SizedBox(height: 24),

            // Información de caja
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Monto Inicial:', style: TextStyle(fontSize: 16)),
                        Text(
                          '\$${cajaProvider.cajaActual?.montoInicial.toStringAsFixed(2) ?? '0.00'}',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Ventas del Día:', style: TextStyle(fontSize: 16)),
                        Text(
                          '\$${cajaProvider.ventasHoy.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Cantidad de Ventas:', style: TextStyle(fontSize: 16)),
                        Text(
                          '${cajaProvider.cantidadVentasHoy}',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total en Caja:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(
                          '\$${(cajaProvider.cajaActual!.montoInicial + cajaProvider.ventasHoy).toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.brown),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Detalle de ventas
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Últimas Ventas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...List.generate(5, (i) {
                      if (i >= cajaProvider.cantidadVentasHoy) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.shopping_cart, size: 16, color: Colors.grey),
                            const SizedBox(width: 8),
                            Expanded(child: Text('Venta #${1000 + i}')),
                            Text('\$${(cajaProvider.ventasHoy / (cajaProvider.cantidadVentasHoy)).toStringAsFixed(2)}'),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            const Spacer(),

            // Botón de cierre
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: cajaProvider.isLoading ? null : () => _cerrarCaja(context, authProvider.token),
                icon: const Icon(Icons.lock),
                label: cajaProvider.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('CERRAR CAJA', style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _cerrarCaja(BuildContext context, String? token) async {
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: No hay sesión activa'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar Cierre'),
        content: const Text('¿Estás seguro de cerrar la caja? No podrás registrar más ventas hoy.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
            child: const Text('Cerrar Caja'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      final cajaProvider = Provider.of<CajaProvider>(context, listen: false);
      final resultado = await cajaProvider.cerrarCaja(token); // ← CORREGIDO: pasamos el token

      if (resultado != null && context.mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Cierre Exitoso'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Total ventas: \$${resultado['total_ventas']}'),
                Text('Cantidad ventas: ${resultado['cantidad_ventas']}'),
                Text('Monto final: \$${resultado['monto_final']}'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }
}