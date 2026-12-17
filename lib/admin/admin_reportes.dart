import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../models/publicacion.dart';
import '../services/admin_service.dart';
import '../services/api_exception.dart';
import '../services/producto_service.dart';
import '../services/publicacion_service.dart';
import '../utils/app_theme.dart';

class AdminReportes extends StatefulWidget {
  const AdminReportes({super.key});

  @override
  State<AdminReportes> createState() => _AdminReportesState();
}

class _AdminReportesState extends State<AdminReportes> {
  late Future<_ReportSummary> _report;

  @override
  void initState() {
    super.initState();
    _report = _load();
  }

  Future<_ReportSummary> _load() async {
    final results = await Future.wait<dynamic>([
      ProductoService().listar(perPage: 100),
      PublicacionService().listar(perPage: 100),
      AdminService().reservas(),
      AdminService().pedidos(),
    ]);
    return _ReportSummary(
      products: (results[0] as ProductoListado).items,
      publications: (results[1] as PublicacionListado).items,
      reservations: results[2] as List<Map<String, dynamic>>,
      orders: results[3] as List<Map<String, dynamic>>,
    );
  }

  Future<void> _reload() async {
    final request = _load();
    setState(() => _report = request);
    await request;
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _reload,
    child: FutureBuilder<_ReportSummary>(
      future: _report,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                snapshot.error is ApiException
                    ? (snapshot.error as ApiException).message
                    : 'No se pudieron cargar los reportes.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Center(
                child: OutlinedButton.icon(
                  onPressed: _reload,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
              ),
            ],
          );
        }
        final data = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Reportes',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.deepGreen,
              ),
            ),
            const SizedBox(height: 6),
            const Text('Resumen de inventario y actividad del sistema.'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _MetricCard(
                  title: 'Productos activos',
                  value:
                      '${data.products.where((item) => item.isActive).length}',
                ),
                _MetricCard(
                  title: 'Publicaciones activas',
                  value:
                      '${data.publications.where((item) => item.isActive).length}',
                ),
                _MetricCard(
                  title: 'Reservas pendientes',
                  value:
                      '${data.reservations.where((item) => item['estado'] == 'pendiente').length}',
                ),
                _MetricCard(
                  title: 'Pedidos pendientes',
                  value:
                      '${data.orders.where((item) => item['estado'] == 'pendiente').length}',
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}

class _ReportSummary {
  const _ReportSummary({
    required this.products,
    required this.publications,
    required this.reservations,
    required this.orders,
  });

  final List<Producto> products;
  final List<Publicacion> publications;
  final List<Map<String, dynamic>> reservations;
  final List<Map<String, dynamic>> orders;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.title, required this.value});
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 165,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.deepGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
