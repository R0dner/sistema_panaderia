// lib/screens/dashboard_panaderia.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pan_provider.dart';
import '../providers/pedido_provider.dart';
import '../providers/caja_provider.dart';
import '../providers/auth_provider.dart';
import 'ventas_panaderia.dart';
import 'pedidos_screen.dart';
import 'cierre_caja_screen.dart';
import 'gestion_panes_screen.dart';
import 'reportes_screen.dart';
import 'usuarios_screen.dart';
import 'login_screen.dart';
import '../widgets/app_drawer_panaderia.dart';

class DashboardPanaderia extends StatefulWidget {
  const DashboardPanaderia({super.key});

  @override
  State<DashboardPanaderia> createState() => _DashboardPanaderiaState();
}

class _DashboardPanaderiaState extends State<DashboardPanaderia> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardContentPanaderia(),
    const GestionPanesScreen(),
    const VentasPanaderia(),
    const PedidosScreen(),
    const CierreCajaScreen(),
    const ReportesScreen(),
    const UsuariosScreen(),
    const Center(child: Text('Configuración - Próximamente')),
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    if (!authProvider.isAuthenticated) {
      return const LoginScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_getAppBarTitle()),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.person, size: 16),
                const SizedBox(width: 6),
                Text(
                  authProvider.usuario?.nombre ?? 'Usuario',
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) async {
              if (value == 'logout') {
                await authProvider.logout();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red, size: 20),
                    SizedBox(width: 8),
                    Text('Cerrar Sesión'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      drawer: AppDrawerPanaderia(
        selectedIndex: _selectedIndex,
        onItemSelected: (index) {
          setState(() => _selectedIndex = index);
          Navigator.pop(context);
          
          if (index == 0) {
            Provider.of<PanProvider>(context, listen: false).cargarPanes();
            Provider.of<PedidoProvider>(context, listen: false).cargarPedidosHoy();
            Provider.of<CajaProvider>(context, listen: false).cargarEstadoCaja();
          }
        },
      ),
      body: _screens[_selectedIndex],
    );
  }

  String _getAppBarTitle() {
    switch (_selectedIndex) {
      case 0: return 'Panel Panadería';
      case 1: return 'Gestión de Panes';
      case 2: return 'Ventas';
      case 3: return 'Pedidos del Día';
      case 4: return 'Cierre de Caja';
      case 5: return 'Reportes';
      case 6: return 'Usuarios';
      case 7: return 'Configuración';
      default: return 'Sistema Panadería';
    }
  }
}

// Contenido del Dashboard
class DashboardContentPanaderia extends StatelessWidget {
  const DashboardContentPanaderia({super.key});

  @override
  Widget build(BuildContext context) {
    final panProvider = Provider.of<PanProvider>(context);
    final pedidoProvider = Provider.of<PedidoProvider>(context);
    final cajaProvider = Provider.of<CajaProvider>(context);

    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([
          panProvider.cargarPanes(),
          pedidoProvider.cargarPedidosHoy(),
          cajaProvider.cargarEstadoCaja(),
        ]);
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Tarjeta de bienvenida
            _buildWelcomeCard(context),
            const SizedBox(height: 20),
            
            // Grid de 4 módulos principales
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                _buildModuleCard(
                  'Caja Actual',
                  '\$${cajaProvider.montoActual?.toStringAsFixed(2) ?? '0.00'}',
                  Icons.point_of_sale,
                  Colors.green,
                  context,
                ),
                _buildModuleCard(
                  'Panes Disponibles',
                  panProvider.totalPanes.toString(),
                  Icons.bakery_dining,
                  Colors.brown,
                  context,
                  badge: panProvider.panesBajoStock > 0 ? '${panProvider.panesBajoStock} bajo stock' : null,
                ),
                _buildModuleCard(
                  'Ofertas',
                  panProvider.panesOferta.length.toString(),
                  Icons.local_offer,
                  Colors.orange,
                  context,
                ),
                _buildModuleCard(
                  'Pedidos Hoy',
                  pedidoProvider.pedidosHoy.length.toString(),
                  Icons.receipt,
                  Colors.purple,
                  context,
                  badge: pedidoProvider.pedidosPendientes > 0 ? '${pedidoProvider.pedidosPendientes} pend.' : null,
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Resumen de ventas del día
            _buildVentasResumen(context, cajaProvider),
            
            const SizedBox(height: 24),
            
            // Panes en oferta
            _buildPanesOferta(context, panProvider),
            
            const SizedBox(height: 24),
            
            // Pedidos pendientes
            _buildPedidosPendientes(context, pedidoProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.brown.shade700, Colors.brown.shade500],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¡Bienvenido, ${authProvider.usuario?.nombre ?? "Panadero"}!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Panadería - Control de ventas y producción',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Icon(Icons.bakery_dining, size: 40, color: Colors.brown),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleCard(String title, String value, IconData icon, Color color, BuildContext context, {String? badge}) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
          ),
          if (badge != null)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 9)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildVentasResumen(BuildContext context, CajaProvider cajaProvider) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Resumen de Ventas Hoy', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildResumenItem('Ventas', '${cajaProvider.ventasHoy}', Icons.shopping_cart, Colors.blue),
                _buildResumenItem('Total', '\$${cajaProvider.totalVentasHoy?.toStringAsFixed(2) ?? '0.00'}', Icons.attach_money, Colors.green),
                _buildResumenItem('Caja', cajaProvider.cajaAbierta ? 'Abierta' : 'Cerrada', Icons.lock, cajaProvider.cajaAbierta ? Colors.green : Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResumenItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildPanesOferta(BuildContext context, PanProvider provider) {
    final ofertas = provider.panesOferta;
    
    if (ofertas.isEmpty) return const SizedBox.shrink();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('🍞 Panes en Oferta', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: ofertas.length,
            itemBuilder: (context, index) {
              final pan = ofertas[index];
              return Container(
                width: 120,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.local_offer, color: Colors.orange, size: 24),
                    Text(pan.nombre, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      '\$${pan.precioActual.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                    ),
                    Text('Stock: ${pan.stock}', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPedidosPendientes(BuildContext context, PedidoProvider provider) {
    final pendientes = provider.pedidosPendientesList;
    
    if (pendientes.isEmpty) return const SizedBox.shrink();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('📋 Pedidos Pendientes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: pendientes.length > 3 ? 3 : pendientes.length,
          itemBuilder: (context, index) {
            final pedido = pendientes[index];
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.receipt, size: 16)),
              title: Text(pedido.cliente),
              subtitle: Text('${pedido.items.length} productos · \$${pedido.total.toStringAsFixed(2)}'),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(pedido.estado, style: TextStyle(fontSize: 11, color: Colors.orange.shade800)),
              ),
            );
          },
        ),
      ],
    );
  }
}