import 'api_service.dart';

class AuthService {
  AuthService({ApiService? api}) : _api = api ?? ApiService();
  final ApiService _api;

  Future<Map<String, dynamic>> login({
    required String dni,
    required String password,
  }) async {
    final payload = await _api.post(
      '/auth/login',
      body: {'dni': dni, 'password': password},
    );
    final data = payload['data'] as Map<String, dynamic>;
    _api.session
      ..accessToken = data['access_token'] as String?
      ..refreshToken = data['refresh_token'] as String?
      ..user = (data['user'] as Map).cast<String, dynamic>();
    return _api.session.user!;
  }

  Future<Map<String, dynamic>> profile() async {
    final payload = await _api.get('/perfil', authenticated: true);
    return (payload['data'] as Map).cast<String, dynamic>();
  }

  Future<void> logout() async {
    try {
      if (_api.session.isAuthenticated) {
        await _api.post('/auth/logout', authenticated: true);
      }
    } finally {
      _api.session.clear();
    }
  }
}
