import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../models/publicacion.dart';
import '../services/api_exception.dart';
import '../services/api_service.dart';
import '../services/admin_service.dart';
import '../services/producto_service.dart';
import '../services/publicacion_service.dart';
import '../utils/app_theme.dart';
import '../widgets/huancayoga_ui.dart';

class _AdminResumen {
  const _AdminResumen({
    required this.productos,
    required this.publicaciones,
    required this.reservas,
    required this.pedidos,
  });
  final List<Producto> productos;
  final List<Publicacion> publicaciones;
  final List<Map<String, dynamic>> reservas;
  final List<Map<String, dynamic>> pedidos;
}

class AdminInicio extends StatefulWidget {
  const AdminInicio({this.onOpen, super.key});
  final ValueChanged<int>? onOpen;

  @override
  State<AdminInicio> createState() => _AdminInicioState();
}

class _AdminInicioState extends State<AdminInicio> {
  final _productoService = ProductoService();
  final _publicacionService = PublicacionService();
  final _adminService = AdminService();
  late Future<_AdminResumen> _future;

  @override
  void initState() {
    super.initState();
    _future = _cargar();
  }

  Future<_AdminResumen> _cargar() async {
    final results = await Future.wait<dynamic>([
      _productoService.listar(perPage: 100),
      _publicacionService.listar(perPage: 100),
      _adminService.reservas(),
      _adminService.pedidos(),
    ]);
    return _AdminResumen(
      productos: (results[0] as ProductoListado).items,
      publicaciones: (results[1] as PublicacionListado).items,
      reservas: results[2] as List<Map<String, dynamic>>,
      pedidos: results[3] as List<Map<String, dynamic>>,
    );
  }

  Future<void> _reload() async {
    final future = _cargar();
    setState(() => _future = future);
    await future;
  }

  @override
  Widget build(BuildContext context) {
    final user = ApiSession.instance.user;
    final isCompact = MediaQuery.sizeOf(context).width < 560;
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.deepGreen, AppColors.yogaGreen],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hola, ${user?.nombre ?? 'Administradora'}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Sesión conectada al backend configurado',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FutureBuilder<_AdminResumen>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              if (snapshot.hasError) {
                final err = snapshot.error;
                final isAuth = err is ApiException && err.isAuthError;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        Text(err.toString(), textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: isAuth
                              ? () => Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  '/login',
                                  (_) => false,
                                )
                              : _reload,
                          child: Text(
                            isAuth ? 'Iniciar sesión de nuevo' : 'Reintentar',
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final data = snapshot.data!;
              final prodActivos = data.productos
                  .where((p) => p.isActive)
                  .length;
              final stockBajo = data.productos
                  .where((p) => p.isActive && p.stock <= 3)
                  .length;
              final pubActivas = data.publicaciones
                  .where((p) => p.isActive)
                  .length;
              final reservasPendientes = data.reservas
                  .where((item) => item['estado'] == 'pendiente')
                  .length;
              final pedidosPendientes = data.pedidos
                  .where((item) => item['estado'] == 'pendiente')
                  .length;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle(
                    'Resumen API REST',
                    subtitle: 'Datos recibidos desde el servidor Huancayoga.',
                  ),
                  const SizedBox(height: 14),
                  YogaListCard(
                    icon: Icons.shopping_bag,
                    title: 'Productos registrados: ${data.productos.length}',
                    subtitle:
                        '$prodActivos activos · $stockBajo con stock bajo (≤ 3)',
                    trailing: IconButton(
                      icon: const Icon(Icons.arrow_forward_ios, size: 16),
                      onPressed: () => widget.onOpen?.call(1),
                    ),
                  ),
                  YogaListCard(
                    icon: Icons.article,
                    title:
                        'Publicaciones registradas: ${data.publicaciones.length}',
                    subtitle: '$pubActivas visibles en el sitio público',
                    trailing: IconButton(
                      icon: const Icon(Icons.arrow_forward_ios, size: 16),
                      onPressed: () => widget.onOpen?.call(2),
                    ),
                  ),
                  YogaListCard(
                    icon: Icons.event_available,
                    title: 'Reservas: ${data.reservas.length}',
                    subtitle: '$reservasPendientes pendientes de revisión',
                    trailing: IconButton(
                      icon: const Icon(Icons.arrow_forward_ios, size: 16),
                      onPressed: () => widget.onOpen?.call(3),
                    ),
                  ),
                  YogaListCard(
                    icon: Icons.receipt_long,
                    title: 'Pedidos: ${data.pedidos.length}',
                    subtitle: '$pedidosPendientes pendientes de atención',
                    trailing: IconButton(
                      icon: const Icon(Icons.arrow_forward_ios, size: 16),
                      onPressed: () => widget.onOpen?.call(4),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          const SectionTitle(
            'Gestión nativa',
            subtitle:
                'Administra solicitudes, pedidos y clientes desde Flutter.',
          ),
          const SizedBox(height: 14),
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isCompact ? 1 : 2,
              mainAxisExtent: 155,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            children: [
              FeatureCard(
                icon: Icons.event_available,
                title: 'Reservas',
                subtitle: 'Confirmar, completar o cancelar citas',
                onTap: () => widget.onOpen?.call(3),
              ),
              FeatureCard(
                icon: Icons.receipt_long,
                title: 'Pedidos',
                subtitle: 'Actualizar estado de compras',
                color: AppColors.beige,
                onTap: () => widget.onOpen?.call(4),
              ),
              FeatureCard(
                icon: Icons.people,
                title: 'Clientes',
                subtitle: 'Ver cuentas y actividad',
                color: AppColors.blush.withValues(alpha: .55),
                onTap: () => widget.onOpen?.call(5),
              ),
              FeatureCard(
                icon: Icons.calendar_month,
                title: 'Google Calendar',
                subtitle: 'Sincronización de agenda',
                onTap: () => widget.onOpen?.call(6),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
