// lib/widgets/app_drawer_panaderia.dart

import 'package:flutter/material.dart';

class AppDrawerPanaderia extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const AppDrawerPanaderia({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.brown.shade50,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.brown,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.bakery_dining, size: 50, color: Colors.brown),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Panadería Don Juan',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Versión 2.0',
                    style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: [
                  _buildItem(0, Icons.dashboard, 'Panel Principal'),
                  _buildItem(1, Icons.bakery_dining, 'Gestión de Panes'),
                  _buildItem(2, Icons.shopping_cart, 'Ventas'),
                  _buildItem(3, Icons.receipt, 'Pedidos'),
                  _buildItem(4, Icons.point_of_sale, 'Cierre de Caja'),
                  _buildItem(5, Icons.assessment, 'Reportes'),
                  _buildItem(6, Icons.people, 'Usuarios'),
                  const Divider(height: 32),
                  _buildItem(7, Icons.settings, 'Configuración'),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              child: const Text(
                '© 2024 - Panadería Don Juan',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(int index, IconData icon, String title) {
    final isSelected = selectedIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isSelected ? Colors.brown : Colors.transparent,
      ),
      child: ListTile(
        leading: Icon(icon, color: isSelected ? Colors.white : Colors.brown.shade700),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.brown.shade900,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: () => onItemSelected(index),
      ),
    );
  }
}