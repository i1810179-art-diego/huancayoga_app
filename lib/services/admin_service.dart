import 'api_service.dart';

class AdminService {
  AdminService({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  Future<List<Map<String, dynamic>>> reservas() async {
    final response = await _api.get('/admin/reservations', authenticated: true);
    return _objects(response['data']);
  }

  Future<Map<String, dynamic>> actualizarReserva(int id, String estado) async {
    final response = await _api.patch(
      '/admin/reservations/$id',
      body: {'estado': estado},
      authenticated: true,
    );
    return _object(response['data']);
  }

  Future<List<Map<String, dynamic>>> pedidos() async {
    final response = await _api.get('/admin/orders', authenticated: true);
    return _objects(response['data']);
  }

  Future<Map<String, dynamic>> actualizarPedido(int id, String estado) async {
    final response = await _api.patch(
      '/admin/orders/$id',
      body: {'estado': estado},
      authenticated: true,
    );
    return _object(response['data']);
  }

  Future<List<Map<String, dynamic>>> clientes({
    String? query,
    String? estado,
    int page = 1,
  }) async {
    final response = await _api.get(
      '/admin/clients',
      query: {
        'page': page,
        'per_page': 50,
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
        if (estado != null && estado.isNotEmpty) 'estado': estado,
      },
      authenticated: true,
    );
    return _objects(response['data']);
  }

  Map<String, dynamic> _object(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.cast<String, dynamic>();
    throw const FormatException('Respuesta inesperada del servidor.');
  }

  List<Map<String, dynamic>> _objects(Object? value) {
    if (value is! List) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }
    return value.map(_object).toList(growable: false);
  }
}
