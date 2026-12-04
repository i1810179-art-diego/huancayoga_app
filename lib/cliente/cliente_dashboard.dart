import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import 'cliente_inicio.dart';
import 'cliente_chatbot.dart';
import 'cliente_reservas.dart';
import 'cliente_citas.dart';
import 'cliente_productos.dart';
import 'cliente_pedidos.dart';
import 'cliente_publicaciones.dart';
import 'cliente_perfil.dart';

class ClienteDashboard extends StatefulWidget {
  const ClienteDashboard({super.key});
  @override
  State<ClienteDashboard> createState() => _ClienteDashboardState();
}

class _ClienteDashboardState extends State<ClienteDashboard> {
  int _page = 0;

  late final List<Widget> _pages = [
    ClienteInicio(onOpen: _open),
    const ClienteReservas(),
    const ClienteCitas(),
    const ClienteProductos(),
    const ClientePedidos(),
    const ClientePublicaciones(),
    const ClienteChatbot(),
    const ClientePerfil(),
  ];
  final _titles = const [
    'Mi espacio',
    'Reservas',
    'Citas',
    'Productos',
    'Pedidos',
    'Inspiración',
    'Asistente',
    'Mi perfil',
  ];

  void _open(int page) => setState(() => _page = page);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _titles[_page],
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const Text(
            'Huancayoga · Huancayo',
            style: TextStyle(fontSize: 11, color: Colors.white70),
          ),
        ],
      ),
      leading: _page == 0
          ? const Icon(Icons.self_improvement)
          : IconButton(
              onPressed: () => _open(0),
              icon: const Icon(Icons.arrow_back),
            ),
      actions: [
        IconButton(
          onPressed: () => _open(7),
          icon: const Icon(Icons.account_circle_outlined),
        ),
      ],
    ),
    body: _pages[_page],
    bottomNavigationBar: NavigationBar(
      selectedIndex: _page == 0
          ? 0
          : _page == 1
          ? 1
          : _page == 3
          ? 2
          : _page == 6
          ? 3
          : 0,
      backgroundColor: Colors.white,
      indicatorColor: AppColors.softGreen,
      onDestinationSelected: (index) => _open([0, 1, 3, 6][index]),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Inicio',
        ),
        NavigationDestination(
          icon: Icon(Icons.event_available_outlined),
          selectedIcon: Icon(Icons.event_available),
          label: 'Reservar',
        ),
        NavigationDestination(
          icon: Icon(Icons.shopping_bag_outlined),
          selectedIcon: Icon(Icons.shopping_bag),
          label: 'Tienda',
        ),
        NavigationDestination(
          icon: Icon(Icons.chat_bubble_outline),
          selectedIcon: Icon(Icons.chat_bubble),
          label: 'Chat',
        ),
      ],
    ),
  );
}
