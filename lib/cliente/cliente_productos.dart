import 'package:flutter/material.dart';
import '../services/api_exception.dart';
import '../services/pedido_service.dart';
import '../services/producto_service.dart';
import '../utils/app_theme.dart';
import '../widgets/huancayoga_ui.dart';

class ClienteProductos extends StatefulWidget {
  const ClienteProductos({super.key});
  @override
  State<ClienteProductos> createState() => _ClienteProductosState();
}

class _ClienteProductosState extends State<ClienteProductos> {
  final _productos = ProductoService();
  final _pedidos = PedidoService();
  late Future<List<Map<String, dynamic>>> _future;
  int? _orderingId;

  @override
  void initState() {
    super.initState();
    _future = _productos.listar();
  }

  void _reload() => setState(() => _future = _productos.listar());

  Future<void> _order(Map<String, dynamic> product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar pedido'),
        content: Text(
          '¿Deseas pedir 1 unidad de ${product['nombre']} por S/ ${product['precio']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _orderingId = product['id'] as int);
    try {
      await _pedidos.crear(productoId: product['id'] as int);
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pedido registrado correctamente.')),
        );
      _reload();
    } on ApiException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _orderingId = null);
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () async => _reload(),
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SectionTitle(
          'Bienestar para ti',
          subtitle: 'Productos reales disponibles en Huancayoga.',
        ),
        const SizedBox(height: 20),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(),
                ),
              );
            }
            if (snapshot.hasError)
              return _ErrorCard(
                message: snapshot.error.toString(),
                retry: _reload,
              );
            final products = snapshot.data ?? const [];
            if (products.isEmpty)
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Text('No hay productos disponibles.'),
                ),
              );
            return LayoutBuilder(
              builder: (context, constraints) {
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 360,
                    mainAxisExtent: 330,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    final image = product['imagen_url'] as String?;
                    final available = product['disponible'] == true;
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 150,
                            width: double.infinity,
                            child: image == null
                                ? const ColoredBox(
                                    color: AppColors.softGreen,
                                    child: Icon(
                                      Icons.spa,
                                      size: 48,
                                      color: AppColors.deepGreen,
                                    ),
                                  )
                                : Image.network(
                                    image,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const ColoredBox(
                                          color: AppColors.softGreen,
                                          child: Icon(Icons.spa, size: 48),
                                        ),
                                  ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(15),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${product['nombre']}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.deepGreen,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'S/ ${product['precio']}',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.terracotta,
                                    ),
                                  ),
                                  const Spacer(),
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton.icon(
                                      onPressed:
                                          available && _orderingId == null
                                          ? () => _order(product)
                                          : null,
                                      icon: _orderingId == product['id']
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Icon(Icons.add_shopping_cart),
                                      label: Text(
                                        available ? 'Pedir' : 'Sin stock',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ],
    ),
  );
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.retry});
  final String message;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: retry, child: const Text('Reintentar')),
        ],
      ),
    ),
  );
}
