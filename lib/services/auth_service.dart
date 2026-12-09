import '../models/usuario.dart';
import 'api_service.dart';

class AuthService {
  AuthService({ApiService? api}) : _api = api ?? ApiService();
  final ApiService _api;

  Future<UsuarioAdmin> login({
    required String usuario,
    required String password,
  }) async {
    final payload = await _api.post(
      '/auth/login',
      body: {'usuario': usuario.trim(), 'password': password},
    );
    final data = payload['data'] as Map<String, dynamic>;
    final token = data['access_token'] as String;
    final expiresIn = (data['expires_in'] as num?)?.toInt() ?? 3600;
    final rawUser = (data['usuario'] as Map).cast<String, dynamic>();
    final admin = UsuarioAdmin.fromJson({...rawUser, 'usuario': usuario.trim()});

    await _api.session.save(
      token: token,
      usuario: admin,
      expiresInSeconds: expiresIn,
    );
    return admin;
  }

  Future<bool> restoreSession() => _api.session.restore();

  Future<void> logout() => _api.session.clear();
}
