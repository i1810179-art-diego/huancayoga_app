import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../services/api_exception.dart';
import '../services/api_service.dart';
import '../services/cliente_service.dart';
import '../utils/app_theme.dart';

class _PublicProduct {
  const _PublicProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    this.imageUrl,
  });

  final int id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String? imageUrl;
}

class ClienteProductos extends StatefulWidget {
  const ClienteProductos({super.key});

  @override
  State<ClienteProductos> createState() => _ClienteProductosState();
}

class _ClienteProductosState extends State<ClienteProductos> {
  late Future<List<_PublicProduct>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<_PublicProduct>> _load() async {
    final response = await ApiService().get('/public/productos');
    final data = response['data'];
    if (data is! List) {
      throw const FormatException('Respuesta inesperada del catálogo.');
    }
    return data
        .map((item) {
          if (item is! Map) {
            throw const FormatException(
              'Producto recibido con formato inválido.',
            );
          }
          final product = item.cast<String, dynamic>();
          return _PublicProduct(
            id: (product['id'] as num).toInt(),
            name: product['nombre'] as String,
            description: product['descripcion'] as String? ?? '',
            price: (product['precio'] as num).toDouble(),
            stock: (product['stock'] as num).toInt(),
            imageUrl: AppConfig.resolveImageUrl(
              product['imagen'] as String?,
              folder: 'productos',
            ),
          );
        })
        .toList(growable: false);
  }

  Future<void> _reload() async {
    final future = _load();
    setState(() => _future = future);
    await future;
  }

  void _openPurchase(BuildContext context, _PublicProduct product) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => _PurchaseScreen(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _reload,
      child: FutureBuilder<List<_PublicProduct>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.cloud_off,
                          size: 42,
                          color: AppColors.terracotta,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          snapshot.error.toString(),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _reload,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          final products = snapshot.data ?? const [];
          if (products.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(24),
              children: const [
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 44),
                        SizedBox(height: 12),
                        Text(
                          'No hay productos disponibles por el momento.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Productos Huancayoga',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepGreen,
                ),
              ),
              const SizedBox(height: 12),
              for (final product in products)
                Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (product.imageUrl != null)
                        Image.network(
                          product.imageUrl!,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox(
                            height: 180,
                            child: Center(
                              child: Icon(Icons.image_not_supported_outlined),
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.deepGreen,
                              ),
                            ),
                            if (product.description.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(product.description),
                            ],
                            const SizedBox(height: 8),
                            Text(
                              'S/ ${product.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              onPressed: product.stock > 0
                                  ? () => _openPurchase(context, product)
                                  : null,
                              icon: const Icon(Icons.shopping_bag_outlined),
                              label: Text(
                                product.stock > 0
                                    ? 'Comprar ahora · Stock ${product.stock}'
                                    : 'Sin stock',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _PurchaseScreen extends StatefulWidget {
  const _PurchaseScreen({required this.product});
  final _PublicProduct product;

  @override
  State<_PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<_PurchaseScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  int _quantity = 1;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await ClienteService().perfil();
      if (!mounted) return;
      _name.text = [
        profile['nombres'],
        profile['apellido_paterno'],
        profile['apellido_materno'],
      ].whereType<String>().where((part) => part.isNotEmpty).join(' ');
      _phone.text = profile['celular'] as String? ?? '';
      _email.text = profile['correo'] as String? ?? '';
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No se pudieron cargar tus datos de perfil.');
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_name.text.trim().isEmpty ||
        _phone.text.trim().isEmpty ||
        _email.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa nombre, celular y correo.')),
      );
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final service = ClienteService();
      final intent = await service.crearIntencionPedido(widget.product.id);
      final order = await service.crearPedido(
        pedidoToken: intent,
        nombre: _name.text.trim(),
        celular: _phone.text.trim(),
        correo: _email.text.trim(),
        cantidad: _quantity,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            color: AppColors.deepGreen,
            size: 42,
          ),
          title: const Text('Pedido registrado'),
          content: Text(
            '${widget.product.name} × ${order['cantidad']}\n'
            'Total: S/ ${(order['total'] as num).toDouble().toStringAsFixed(2)}',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo registrar el pedido. Intenta nuevamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.product.price * _quantity;
    return Scaffold(
      appBar: AppBar(title: const Text('Confirmar pedido')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            widget.product.name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.deepGreen,
            ),
          ),
          Text('S/ ${widget.product.price.toStringAsFixed(2)}'),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            enabled: !_loading,
            decoration: const InputDecoration(labelText: 'Nombre completo'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            enabled: !_loading,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Celular'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _email,
            enabled: !_loading,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Correo electrónico'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(child: Text('Cantidad')),
              IconButton(
                onPressed: !_loading && _quantity > 1
                    ? () => setState(() => _quantity--)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('$_quantity'),
              IconButton(
                onPressed: !_loading && _quantity < widget.product.stock
                    ? () => setState(() => _quantity++)
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Total: S/ ${total.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: Colors.red.shade700)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _loading ? null : _confirm,
            child: _loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Confirmar pedido'),
          ),
        ],
      ),
    );
  }
}
