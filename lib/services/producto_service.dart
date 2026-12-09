import '../models/producto.dart';
import 'api_service.dart';

class ProductoListado {
  const ProductoListado({
    required this.items,
    required this.page,
    required this.perPage,
    required this.total,
    required this.pages,
  });

  final List<Producto> items;
  final int page;
  final int perPage;
  final int total;
  final int pages;
}

class ProductoService {
  ProductoService({ApiService? api}) : _api = api ?? ApiService();
  final ApiService _api;

  Future<ProductoListado> listar({
    int page = 1,
    int perPage = 50,
    String? estado,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      if (estado != null && estado.isNotEmpty) 'estado': estado,
    };
    final payload = await _api.get(
      '/productos',
      query: query,
      authenticated: true,
    );
    final rawList = (payload['data'] as List?) ?? const [];
    final meta = (payload['meta'] as Map?)?.cast<String, dynamic>() ?? const {};
    return ProductoListado(
      items: rawList
          .map((item) => Producto.fromJson((item as Map).cast<String, dynamic>()))
          .toList(),
      page: (meta['page'] as num?)?.toInt() ?? page,
      perPage: (meta['per_page'] as num?)?.toInt() ?? perPage,
      total: (meta['total'] as num?)?.toInt() ?? rawList.length,
      pages: (meta['pages'] as num?)?.toInt() ?? 1,
    );
  }

  Future<Producto> crear({
    required String nombre,
    String? descripcion,
    required double precio,
    required int stock,
    String? imagen,
    String estado = 'activo',
  }) async {
    final payload = await _api.post(
      '/productos',
      authenticated: true,
      body: {
        'nombre': nombre.trim(),
        'descripcion':
            descripcion?.trim().isEmpty == true ? null : descripcion?.trim(),
        'precio': precio,
        'stock': stock,
        'imagen': imagen?.trim().isEmpty == true ? null : imagen?.trim(),
        'estado': estado,
      },
    );
    return Producto.fromJson((payload['data'] as Map).cast<String, dynamic>());
  }

  Future<Producto> actualizar(
    int id, {
    String? nombre,
    String? descripcion,
    double? precio,
    int? stock,
    String? imagen,
    String? estado,
  }) async {
    final body = <String, dynamic>{
      'nombre': ?nombre?.trim(),
      if (descripcion != null)
        'descripcion':
            descripcion.trim().isEmpty ? null : descripcion.trim(),
      'precio': ?precio,
      'stock': ?stock,
      if (imagen != null)
        'imagen': imagen.trim().isEmpty ? null : imagen.trim(),
      'estado': ?estado,
    };
    final payload = await _api.patch(
      '/productos/$id',
      authenticated: true,
      body: body,
    );
    return Producto.fromJson((payload['data'] as Map).cast<String, dynamic>());
  }

  Future<void> desactivar(int id) async {
    await _api.delete('/productos/$id', authenticated: true);
  }

  Future<Producto> activar(int id) => actualizar(id, estado: 'activo');
}
