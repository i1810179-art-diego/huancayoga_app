import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/api_exception.dart';
import '../services/producto_service.dart';
import '../utils/app_theme.dart';

class AdminProductos extends StatefulWidget {
  const AdminProductos({super.key});

  @override
  State<AdminProductos> createState() => _AdminProductosState();
}

class _AdminProductosState extends State<AdminProductos> {
  final _service = ProductoService();
  final _searchController = TextEditingController();
  late Future<ProductoListado> _future;
  String? _estadoFiltro;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<ProductoListado> _load() =>
      _service.listar(perPage: 100, estado: _estadoFiltro);

  Future<void> _reload() async {
    final future = _load();
    setState(() => _future = future);
    await future;
  }

  Future<void> _openForm([Producto? existing]) async {
    final nombreCtrl = TextEditingController(text: existing?.nombre ?? '');
    final descCtrl = TextEditingController(text: existing?.descripcion ?? '');
    final precioCtrl = TextEditingController(
      text: existing != null ? existing.precio.toStringAsFixed(2) : '',
    );
    final stockCtrl = TextEditingController(
      text: existing != null ? '${existing.stock}' : '10',
    );
    final imgCtrl = TextEditingController(text: existing?.imagen ?? '');
    var estado = existing?.estado ?? 'activo';
    String? formError;
    var saving = false;

    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Nuevo producto' : 'Editar producto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreCtrl,
                  maxLength: 100,
                  decoration: const InputDecoration(labelText: 'Nombre *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: precioCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Precio (S/) *',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: stockCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Stock *'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: imgCtrl,
                  maxLength: 255,
                  decoration: const InputDecoration(
                    labelText: 'Imagen (URL Pexels o archivo)',
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: estado,
                  decoration: const InputDecoration(labelText: 'Estado'),
                  items: const [
                    DropdownMenuItem(value: 'activo', child: Text('Activo')),
                    DropdownMenuItem(
                      value: 'inactivo',
                      child: Text('Inactivo'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => estado = value);
                    }
                  },
                ),
                if (formError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    formError!,
                    style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      final nombre = nombreCtrl.text.trim();
                      final precio = double.tryParse(
                        precioCtrl.text.trim().replaceAll(',', '.'),
                      );
                      final stock = int.tryParse(stockCtrl.text.trim());
                      if (nombre.isEmpty) {
                        setDialogState(
                          () => formError = 'El nombre es obligatorio.',
                        );
                        return;
                      }
                      if (precio == null || precio < 0) {
                        setDialogState(
                          () => formError = 'Ingresa un precio válido >= 0.',
                        );
                        return;
                      }
                      if (stock == null || stock < 0) {
                        setDialogState(
                          () => formError = 'Ingresa un stock entero >= 0.',
                        );
                        return;
                      }
                      setDialogState(() {
                        saving = true;
                        formError = null;
                      });
                      try {
                        if (existing == null) {
                          await _service.crear(
                            nombre: nombre,
                            descripcion: descCtrl.text,
                            precio: precio,
                            stock: stock,
                            imagen: imgCtrl.text,
                            estado: estado,
                          );
                        } else {
                          await _service.actualizar(
                            existing.id,
                            nombre: nombre,
                            descripcion: descCtrl.text,
                            precio: precio,
                            stock: stock,
                            imagen: imgCtrl.text,
                            estado: estado,
                          );
                        }
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, true);
                        }
                      } on ApiException catch (e) {
                        setDialogState(() {
                          saving = false;
                          formError = e.toString();
                        });
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    nombreCtrl.dispose();
    descCtrl.dispose();
    precioCtrl.dispose();
    stockCtrl.dispose();
    imgCtrl.dispose();

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Producto creado correctamente.'
                : 'Producto actualizado correctamente.',
          ),
        ),
      );
      _reload();
    }
  }

  Future<void> _toggleEstado(Producto product) async {
    final isActivating = !product.isActive;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isActivating ? 'Reactivar producto' : 'Desactivar producto',
        ),
        content: Text(
          isActivating
              ? '¿Deseas volver a activar "${product.nombre}"?'
              : '¿Deseas desactivar "${product.nombre}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(isActivating ? 'Activar' : 'Desactivar'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    try {
      if (isActivating) {
        await _service.activar(product.id);
      } else {
        await _service.desactivar(product.id);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isActivating ? 'Producto reactivado.' : 'Producto desactivado.',
            ),
          ),
        );
        _reload();
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) =>
                          setState(() => _search = value.trim().toLowerCase()),
                      decoration: const InputDecoration(
                        hintText: 'Buscar producto...',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.icon(
                    onPressed: () => _openForm(),
                    icon: const Icon(Icons.add),
                    label: const Text('Nuevo'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final option in <(String?, String)>[
                    (null, 'Todos'),
                    ('activo', 'Activos'),
                    ('inactivo', 'Inactivos'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(option.$2),
                        selected: _estadoFiltro == option.$1,
                        onSelected: (_) {
                          setState(() => _estadoFiltro = option.$1);
                          _reload();
                        },
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _reload,
            child: FutureBuilder<ProductoListado>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _reload,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  );
                }
                final items = (snapshot.data?.items ?? const [])
                    .where(
                      (p) =>
                          _search.isEmpty ||
                          p.nombre.toLowerCase().contains(_search),
                    )
                    .toList();
                if (items.isEmpty) {
                  return ListView(
                    padding: const EdgeInsets.all(40),
                    children: const [
                      Center(child: Text('No hay productos para mostrar.')),
                    ],
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final product = items[index];
                    final img = product.imageUrl;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 56,
                            height: 56,
                            child: img == null
                                ? const ColoredBox(
                                    color: AppColors.softGreen,
                                    child: Icon(
                                      Icons.shopping_bag,
                                      color: AppColors.deepGreen,
                                    ),
                                  )
                                : Image.network(
                                    img,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        const ColoredBox(
                                          color: AppColors.softGreen,
                                          child: Icon(Icons.shopping_bag),
                                        ),
                                  ),
                          ),
                        ),
                        title: Text(
                          product.nombre,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.deepGreen,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'S/ ${product.precio.toStringAsFixed(2)} · Stock: ${product.stock}\nEstado: ${product.estado}',
                          ),
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Editar',
                              onPressed: () => _openForm(product),
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: AppColors.terracotta,
                              ),
                            ),
                            IconButton(
                              tooltip: product.isActive
                                  ? 'Desactivar'
                                  : 'Activar',
                              onPressed: () => _toggleEstado(product),
                              icon: Icon(
                                product.isActive
                                    ? Icons.visibility_off_outlined
                                    : Icons.restore_outlined,
                                color: product.isActive
                                    ? Colors.red.shade700
                                    : AppColors.deepGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
