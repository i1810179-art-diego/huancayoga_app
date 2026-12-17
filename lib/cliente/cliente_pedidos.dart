import 'package:flutter/material.dart';
import '../services/api_exception.dart';
import '../services/cliente_service.dart';
import '../utils/app_theme.dart';

class ClientePedidos extends StatefulWidget {
  const ClientePedidos({super.key});

  @override
  State<ClientePedidos> createState() => _ClientePedidosState();
}

class _ClientePedidosState extends State<ClientePedidos> {
  late Future<List<Map<String, dynamic>>> _orders;

  @override
  void initState() {
    super.initState();
    _orders = ClienteService().pedidos();
  }

  Future<void> _reload() async {
    final request = ClienteService().pedidos();
    setState(() => _orders = request);
    await request;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _reload,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _orders,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final message = snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'No se pudieron cargar tus pedidos.';
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(message, textAlign: TextAlign.center),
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
                'Mis pedidos',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepGreen,
                ),
              ),
              const SizedBox(height: 16),
              if (orders.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(22),
                    child: Text(
                      'Todavía no tienes pedidos registrados.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              for (final order in orders) _PedidoCard(order: order),
            ],
          );
        },
      ),
    );
  }
}

class _PedidoCard extends StatelessWidget {
  const _PedidoCard({required this.order});

  final Map<String, dynamic> order;

  @override
  Widget build(BuildContext context) {
    final status = '${order['estado'] ?? 'pendiente'}';
    final total = (order['total'] as num?)?.toDouble() ?? 0;
    final date = DateTime.tryParse('${order['fecha_pedido'] ?? ''}');
    final dateText = date == null
        ? ''
        : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    final delivered = status == 'entregado';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pedido #${order['id']}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: delivered
                        ? AppColors.softGreen
                        : AppColors.terracotta.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status[0].toUpperCase() + status.substring(1),
                    style: TextStyle(
                      color: delivered
                          ? AppColors.deepGreen
                          : AppColors.terracotta,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${order['producto'] ?? 'Producto'} × ${order['cantidad'] ?? 1}',
            ),
            if (dateText.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(dateText, style: const TextStyle(color: AppColors.ink)),
            ],
            const SizedBox(height: 4),
            Text(
              'S/ ${total.toStringAsFixed(2)}',
              style: const TextStyle(
                color: AppColors.deepGreen,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
