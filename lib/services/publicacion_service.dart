import 'api_service.dart';

class PublicacionService {
  PublicacionService({ApiService? api}) : _api = api ?? ApiService();
  final ApiService _api;

  Future<List<Map<String, dynamic>>> listar() async {
    final payload = await _api.get(
      '/publicaciones',
      query: {'page': 1, 'per_page': 50},
    );
    final data = payload['data'] as Map<String, dynamic>;
    return (data['items'] as List)
        .map((item) => (item as Map).cast<String, dynamic>())
        .toList();
  }
}
