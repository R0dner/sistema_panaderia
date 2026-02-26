// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/pan_provider.dart';
import 'providers/pedido_provider.dart';
import 'providers/caja_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/movimiento_provider.dart';
import 'screens/dashboard_panaderia.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PanProvider()..cargarPanes()),
        ChangeNotifierProvider(create: (_) => PedidoProvider()..cargarPedidosHoy()),
        ChangeNotifierProvider(create: (_) => CajaProvider()..cargarEstadoCaja()),
        ChangeNotifierProvider(create: (_) => MovimientoProvider()..cargarMovimientos()),
      ],
      child: MaterialApp(
        title: 'Panadería Don Juan',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.brown,
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: true,
            backgroundColor: Colors.brown,
            foregroundColor: Colors.white,
          ),
        ),
        home: const DashboardPanaderia(),
      ),
    );
  }
}