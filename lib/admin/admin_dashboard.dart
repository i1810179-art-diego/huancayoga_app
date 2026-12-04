import 'package:flutter/material.dart';

import 'admin_inicio.dart';
import 'admin_clientes.dart';
import 'admin_reservas.dart';
import 'admin_citas.dart';
import 'admin_productos.dart';
import 'admin_pedidos.dart';
import 'admin_publicaciones.dart';
import 'admin_reportes.dart';
import 'admin_perfil.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _paginaActual = 0;

  final List<Widget> _paginas = const [
    AdminInicio(),
    AdminClientes(),
    AdminReservas(),
    AdminCitas(),
    AdminProductos(),
    AdminPedidos(),
    AdminPublicaciones(),
    AdminReportes(),
    AdminPerfil(),
  ];

  final List<String> _titulos = const [
    'Inicio',
    'Clientes',
    'Reservas',
    'Citas',
    'Productos',
    'Pedidos',
    'Publicaciones',
    'Reportes',
    'Perfil',
  ];

  void cambiarPagina(int index) {
    setState(() {
      _paginaActual = index;
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titulos[_paginaActual]),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: Column(
          children: [
            const UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF2E7D32)),
              accountName: Text('Dueña Huancayoga'),
              accountEmail: Text('admin@huancayoga.com'),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.self_improvement,
                  color: Color(0xFF2E7D32),
                  size: 40,
                ),
              ),
            ),

            _itemMenu(Icons.dashboard, 'Inicio', 0),
            _itemMenu(Icons.people, 'Clientes', 1),
            _itemMenu(Icons.event_available, 'Reservas', 2),
            _itemMenu(Icons.calendar_month, 'Citas', 3),
            _itemMenu(Icons.shopping_bag, 'Productos', 4),
            _itemMenu(Icons.receipt_long, 'Pedidos', 5),
            _itemMenu(Icons.article, 'Publicaciones', 6),
            _itemMenu(Icons.bar_chart, 'Reportes', 7),
            _itemMenu(Icons.person, 'Perfil', 8),

            const Spacer(),

            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Cerrar sesión'),
              onTap: () {
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
          ],
        ),
      ),
      body: _paginas[_paginaActual],
    );
  }

  Widget _itemMenu(IconData icono, String titulo, int index) {
    return ListTile(
      leading: Icon(
        icono,
        color: _paginaActual == index ? const Color(0xFF2E7D32) : Colors.grey,
      ),
      title: Text(
        titulo,
        style: TextStyle(
          fontWeight: _paginaActual == index
              ? FontWeight.bold
              : FontWeight.normal,
          color: _paginaActual == index
              ? const Color(0xFF2E7D32)
              : Colors.black,
        ),
      ),
      selected: _paginaActual == index,
      onTap: () => cambiarPagina(index),
    );
  }
}
