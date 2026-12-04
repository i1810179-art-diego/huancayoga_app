import 'api_service.dart';

class ProductoService {
  ProductoService({ApiService? api}) : _api = api ?? ApiService();
  final ApiService _api;

  Future<List<Map<String, dynamic>>> listar({
    int page = 1,
    int perPage = 50,
  }) async {
    final payload = await _api.get(
      '/productos',
      query: {'page': page, 'per_page': perPage},
    );
    final data = payload['data'] as Map<String, dynamic>;
    return (data['items'] as List)
        .map((item) => (item as Map).cast<String, dynamic>())
        .toList();
  }
}
