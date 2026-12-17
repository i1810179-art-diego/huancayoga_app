import 'api_service.dart';

class ClienteService {
  ClienteService({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  Future<Map<String, dynamic>> perfil() async {
    final response = await _api.get('/client/profile', authenticated: true);
    return _object(response['data']);
  }

  Future<Map<String, dynamic>> opcionesReserva() async {
    final response = await _api.get(
      '/client/reservation-options',
      authenticated: true,
    );
    return _object(response['data']);
  }

  Future<List<Map<String, dynamic>>> reservas() async {
    final response = await _api.get(
      '/client/reservations',
      authenticated: true,
    );
    return _objects(response['data']);
  }

  Future<Map<String, dynamic>> crearReserva(Map<String, dynamic> body) async {
    final response = await _api.post(
      '/client/reservations',
      body: body,
      authenticated: true,
    );
    return _object(response['data']);
  }

  Future<List<Map<String, dynamic>>> pedidos() async {
    final response = await _api.get('/client/orders', authenticated: true);
    return _objects(response['data']);
  }

  Future<String> crearIntencionPedido(int productId) async {
    final response = await _api.post(
      '/client/order-intents',
      body: {'producto_id': productId},
      authenticated: true,
    );
    return _object(response['data'])['pedido_token'] as String;
  }

  Future<Map<String, dynamic>> crearPedido({
    required String pedidoToken,
    required String nombre,
    required String celular,
    required String correo,
    required int cantidad,
  }) async {
    final response = await _api.post(
      '/client/orders',
      body: {
        'pedido_token': pedidoToken,
        'nombre_cliente': nombre,
        'celular': celular,
        'correo': correo,
        'cantidad': cantidad,
      },
      authenticated: true,
    );
    return _object(response['data']);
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
