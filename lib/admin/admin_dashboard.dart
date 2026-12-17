import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import 'admin_citas.dart';
import 'admin_clientes.dart';
import 'admin_inicio.dart';
import 'admin_pedidos.dart';
import 'admin_perfil.dart';
import 'admin_productos.dart';
import 'admin_publicaciones.dart';
import 'admin_reportes.dart';
import 'admin_reservas.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _paginaActual = 0;

  late final List<Widget> _paginas = [
    AdminInicio(onOpen: _seleccionarPagina),
    const AdminProductos(),
    const AdminPublicaciones(),
    const AdminReservas(),
    const AdminPedidos(),
    const AdminClientes(),
    const AdminCitas(),
    const AdminReportes(),
    const AdminPerfil(),
  ];

  final List<String> _titulos = const [
    'Inicio Admin',
    'Productos',
    'Publicaciones',
    'Reservas',
    'Pedidos',
    'Clientes',
    'Google Calendar',
    'Reportes',
    'Mi Perfil',
  ];

  void _seleccionarPagina(int index) {
    setState(() => _paginaActual = index);
  }

  void _cambiarDesdeDrawer(int index) {
    _seleccionarPagina(index);
    Navigator.pop(context);
  }

  Future<void> _logout() async {
    final revoked = await AuthService().logout();
    if (mounted) {
      if (!revoked) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo revocar la sesión en el servidor. Vuelve a iniciar sesión cuando tengas conexión.',
            ),
          ),
        );
      }
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ApiSession.instance.user;
    final accountName = user?.nombre ?? 'Dueña Huancayoga';
    final accountSubtitle = user?.usuario != null
        ? '@${user!.usuario} · ${user.rol}'
        : 'Sesión administrativa API v1';

    return Scaffold(
      appBar: AppBar(
        title: Text(_titulos[_paginaActual]),
        backgroundColor: AppColors.deepGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(color: AppColors.deepGreen),
                accountName: Text(
                  accountName,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                accountEmail: Text(accountSubtitle),
                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.self_improvement,
                    color: AppColors.deepGreen,
                    size: 40,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _itemMenu(Icons.dashboard, 'Inicio', 0),
                    _itemMenu(Icons.shopping_bag, 'Productos', 1),
                    _itemMenu(Icons.article, 'Publicaciones', 2),
                    const Divider(height: 16),
                    _itemMenu(Icons.event_available, 'Reservas', 3),
                    _itemMenu(Icons.receipt_long, 'Pedidos', 4),
                    _itemMenu(Icons.people, 'Clientes', 5),
                    _itemMenu(Icons.calendar_month, 'Google Calendar', 6),
                    _itemMenu(Icons.bar_chart, 'Reportes', 7),
                    const Divider(height: 16),
                    _itemMenu(Icons.person, 'Perfil', 8),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('Cerrar sesión'),
                onTap: _logout,
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(top: false, child: _paginas[_paginaActual]),
    );
  }

  Widget _itemMenu(IconData icono, String titulo, int index) {
    final selected = _paginaActual == index;
    return ListTile(
      leading: Icon(
        icono,
        color: selected ? AppColors.deepGreen : Colors.grey.shade700,
      ),
      title: Text(
        titulo,
        style: TextStyle(
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          color: selected ? AppColors.deepGreen : AppColors.ink,
        ),
      ),
      selected: selected,
      selectedTileColor: AppColors.softGreen.withValues(alpha: .45),
      onTap: () => _cambiarDesdeDrawer(index),
    );
  }
}
