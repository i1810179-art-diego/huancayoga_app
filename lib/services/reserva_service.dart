import 'api_service.dart';

class ReservaService {
  ReservaService({ApiService? api}) : _api = api ?? ApiService();
  final ApiService _api;

  Future<List<Map<String, dynamic>>> listarMias() async {
    final payload = await _api.get(
      '/reservas/mias',
      query: {'page': 1, 'per_page': 50},
      authenticated: true,
    );
    final data = payload['data'] as Map<String, dynamic>;
    return (data['items'] as List)
        .map((item) => (item as Map).cast<String, dynamic>())
        .toList();
  }

  Future<List<Map<String, dynamic>>> servicios() async {
    final payload = await _api.get(
      '/servicios',
      query: {'page': 1, 'per_page': 50},
    );
    final data = payload['data'] as Map<String, dynamic>;
    return (data['items'] as List)
        .map((item) => (item as Map).cast<String, dynamic>())
        .toList();
  }

  Future<List<Map<String, dynamic>>> horariosDisponibles({
    required int servicioId,
    required String fecha,
  }) async {
    final payload = await _api.get(
      '/horarios/disponibles',
      query: {'servicio_id': servicioId, 'fecha': fecha},
    );
    final data = payload['data'] as Map<String, dynamic>;
    return (data['horarios'] as List)
        .map((item) => (item as Map).cast<String, dynamic>())
        .toList();
  }

  Future<Map<String, dynamic>> crear({
    required int servicioId,
    required String fecha,
    required String hora,
  }) async {
    final payload = await _api.post(
      '/reservas',
      authenticated: true,
      body: {
        'servicio_id': servicioId,
        'fecha': fecha,
        'hora': hora,
        'cantidad_personas': 1,
        'tipo_reserva': 'regular',
        'observaciones': '',
      },
    );
    return (payload['data'] as Map).cast<String, dynamic>();
  }

  Future<void> cancelar(int id) async {
    await _api.patch('/reservas/$id/cancelar', authenticated: true);
  }
}
