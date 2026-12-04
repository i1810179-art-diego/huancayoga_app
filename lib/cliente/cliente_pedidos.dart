import 'package:flutter/material.dart';
import '../services/pedido_service.dart';
import '../widgets/huancayoga_ui.dart';

class ClientePedidos extends StatefulWidget {
  const ClientePedidos({super.key});
  @override
  State<ClientePedidos> createState() => _ClientePedidosState();
}

class _ClientePedidosState extends State<ClientePedidos> {
  late Future<List<Map<String, dynamic>>> _future;
  @override
  void initState() {
    super.initState();
    _future = PedidoService().listarMios();
  }

  void _reload() => setState(() => _future = PedidoService().listarMios());

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () async => _reload(),
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SectionTitle(
          'Mis pedidos',
          subtitle: 'Información sincronizada con Huancayoga.',
        ),
        const SizedBox(height: 20),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError)
              return Center(child: Text(snapshot.error.toString()));
            final orders = snapshot.data ?? const [];
            if (orders.isEmpty)
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Text('Todavía no tienes pedidos.'),
                ),
              );
            return Column(
              children: orders
                  .map(
                    (order) => YogaListCard(
                      icon: Icons.receipt_long_outlined,
                      title: 'Pedido #${order['id']} · S/ ${order['total']}',
                      subtitle:
                          '${order['producto']} · ${order['cantidad']} unidad(es)\nEstado: ${order['estado']}',
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    ),
  );
}
