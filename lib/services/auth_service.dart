import '../models/usuario.dart';
import 'api_service.dart';
import 'api_exception.dart';

class AuthService {
  AuthService({ApiService? api}) : _api = api ?? ApiService();
  final ApiService _api;

  UsuarioAdmin? get currentUser => _api.session.user;

  Future<UsuarioAdmin> login({
    required String usuario,
    required String password,
    String? turnstileToken,
  }) async {
    final payload = await _api.post(
      '/auth/login',
      body: {
        'usuario': usuario.trim(),
        'password': password,
        ...?(turnstileToken == null
            ? null
            : {'turnstile_token': turnstileToken}),
      },
    );
    final data = payload['data'] as Map<String, dynamic>;
    final token = data['access_token'] as String;
    final expiresIn = (data['expires_in'] as num?)?.toInt() ?? 3600;
    final rawUser = (data['usuario'] as Map).cast<String, dynamic>();
    final admin = UsuarioAdmin.fromJson({
      ...rawUser,
      'usuario': usuario.trim(),
    });

    await _api.session.save(
      token: token,
      usuario: admin,
      expiresInSeconds: expiresIn,
    );
    return admin;
  }

  Future<UsuarioAdmin> loginCliente({
    required String dni,
    required String password,
    String? turnstileToken,
  }) async {
    final payload = await _api.post(
      '/auth/client/login',
      body: {
        'dni': dni.trim(),
        'password': password,
        ...?(turnstileToken == null
            ? null
            : {'turnstile_token': turnstileToken}),
      },
    );
    return _saveSession(payload, fallbackUsuario: dni.trim());
  }

  Future<UsuarioAdmin> registrarCliente({
    required String dni,
    required String validacionDni,
    required String celular,
    required String correo,
    required String password,
    required String confirmarPassword,
    String? turnstileToken,
  }) async {
    final payload = await _api.post(
      '/auth/client/register',
      body: {
        'dni': dni.trim(),
        'validacion_dni': validacionDni,
        'celular': celular.trim(),
        'correo': correo.trim(),
        'password': password,
        'confirmar_password': confirmarPassword,
        ...?(turnstileToken == null
            ? null
            : {'turnstile_token': turnstileToken}),
      },
    );
    return _saveSession(payload, fallbackUsuario: dni.trim());
  }

  Future<String> solicitarRecuperacion({required String correo}) async {
    final payload = await _api.post(
      '/auth/client/password-reset',
      body: {'correo': correo.trim()},
    );
    return payload['message'] as String;
  }

  Future<UsuarioAdmin> _saveSession(
    Map<String, dynamic> payload, {
    required String fallbackUsuario,
  }) async {
    final data = payload['data'] as Map<String, dynamic>;
    final token = data['access_token'] as String;
    final expiresIn = (data['expires_in'] as num?)?.toInt() ?? 3600;
    final rawUser = (data['usuario'] as Map).cast<String, dynamic>();
    final user = UsuarioAdmin.fromJson({
      ...rawUser,
      'usuario': rawUser['usuario'] ?? fallbackUsuario,
    });

    await _api.session.save(
      token: token,
      usuario: user,
      expiresInSeconds: expiresIn,
    );
    return user;
  }

  Future<bool> restoreSession() => _api.session.restore();

  Future<bool> logout() async {
    if (!_api.session.isAuthenticated) {
      await _api.session.clear();
      return true;
    }

    var revoked = false;
    try {
      await _api.post('/auth/logout', authenticated: true);
      revoked = true;
    } on ApiException catch (error) {
      revoked = error.statusCode == 401;
    } finally {
      await _api.session.clear();
    }
    return revoked;
  }
}
