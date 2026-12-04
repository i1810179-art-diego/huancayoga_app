import 'api_service.dart';

class PedidoService {
  PedidoService({ApiService? api}) : _api = api ?? ApiService();
  final ApiService _api;

  Future<List<Map<String, dynamic>>> listarMios() async {
    final payload = await _api.get(
      '/pedidos/mios',
      query: {'page': 1, 'per_page': 50},
      authenticated: true,
    );
    final data = payload['data'] as Map<String, dynamic>;
    return (data['items'] as List)
        .map((item) => (item as Map).cast<String, dynamic>())
        .toList();
  }

  Future<Map<String, dynamic>> crear({
    required int productoId,
    int cantidad = 1,
  }) async {
    final payload = await _api.post(
      '/pedidos',
      authenticated: true,
      body: {
        'items': [
          {'producto_id': productoId, 'cantidad': cantidad},
        ],
        'observaciones': '',
      },
    );
    return (payload['data'] as Map).cast<String, dynamic>();
  }
}
