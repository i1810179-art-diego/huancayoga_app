import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import '../services/api_exception.dart';
import '../utils/app_theme.dart';

class AdminPedidos extends StatefulWidget {
  const AdminPedidos({super.key});

  @override
  State<AdminPedidos> createState() => _AdminPedidosState();
}

class _AdminPedidosState extends State<AdminPedidos> {
  final _service = AdminService();
  late Future<List<Map<String, dynamic>>> _orders;

  @override
  void initState() {
    super.initState();
    _orders = _service.pedidos();
  }

  Future<void> _reload() async {
    final request = _service.pedidos();
    setState(() => _orders = request);
    await request;
  }

  Future<void> _update(Map<String, dynamic> order, String status) async {
    try {
      await _service.actualizarPedido((order['id'] as num).toInt(), status);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Pedido actualizado: $status.')));
        _reload();
      }
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _reload,
    child: FutureBuilder<List<Map<String, dynamic>>>(
      future: _orders,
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
                    : 'No se pudieron cargar los pedidos.',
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
        final orders = snapshot.data ?? const [];
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Pedidos',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.deepGreen,
              ),
            ),
            const SizedBox(height: 6),
            Text('${orders.length} pedidos registrados'),
            const SizedBox(height: 16),
            if (orders.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No hay pedidos registrados.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            for (final order in orders)
              _OrderCard(
                order: order,
                onChange: (status) => _update(order, status),
              ),
          ],
        );
      },
    ),
  );
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onChange});

  final Map<String, dynamic> order;
  final ValueChanged<String> onChange;

  @override
  Widget build(BuildContext context) {
    final status = '${order['estado'] ?? 'pendiente'}';
    final total = (order['total'] as num?)?.toDouble() ?? 0;
    final date = DateTime.tryParse('${order['fecha_pedido'] ?? ''}');
    final dateText = date == null
        ? ''
        : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pedido #${order['id']} · ${order['nombre_cliente'] ?? 'Cliente'}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                Chip(label: Text(status), visualDensity: VisualDensity.compact),
              ],
            ),
            Text(
              '${order['producto'] ?? 'Producto'} × ${order['cantidad'] ?? 1}',
            ),
            if (order['celular'] != null) Text('Celular: ${order['celular']}'),
            if (dateText.isNotEmpty) Text('Fecha: $dateText'),
            Text(
              'Total: S/ ${total.toStringAsFixed(2)}',
              style: const TextStyle(
                color: AppColors.deepGreen,
                fontWeight: FontWeight.w900,
              ),
            ),
            if (status == 'pendiente' || status == 'pagado') ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  if (status == 'pendiente')
                    OutlinedButton(
                      onPressed: () => onChange('pagado'),
                      child: const Text('Marcar pagado'),
                    ),
                  if (status == 'pagado')
                    OutlinedButton(
                      onPressed: () => onChange('entregado'),
                      child: const Text('Marcar entregado'),
                    ),
                  TextButton(
                    onPressed: () => onChange('cancelado'),
                    child: const Text('Cancelar'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
