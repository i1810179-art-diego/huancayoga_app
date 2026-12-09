import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/usuario.dart';
import 'api_exception.dart';

class ApiSession {
  ApiSession._();
  static final ApiSession instance = ApiSession._();

  static const _tokenKey = 'hy_admin_token';
  static const _expiresAtKey = 'hy_admin_expires_at';
  static const _userKey = 'hy_admin_user';

  String? accessToken;
  DateTime? expiresAt;
  UsuarioAdmin? user;

  bool get isAuthenticated {
    if (accessToken == null || accessToken!.isEmpty) {
      return false;
    }
    if (expiresAt != null && DateTime.now().isAfter(expiresAt!)) {
      return false;
    }
    return true;
  }

  Future<void> save({
    required String token,
    required UsuarioAdmin usuario,
    int expiresInSeconds = 3600,
  }) async {
    accessToken = token;
    user = usuario;
    expiresAt = DateTime.now().add(Duration(seconds: expiresInSeconds));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_expiresAtKey, expiresAt!.toIso8601String());
    await prefs.setString(_userKey, jsonEncode(usuario.toJson()));
  }

  Future<bool> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    final expiresRaw = prefs.getString(_expiresAtKey);
    final userRaw = prefs.getString(_userKey);
    if (token == null || token.isEmpty || userRaw == null) {
      return false;
    }
    final parsedExpiry = expiresRaw != null
        ? DateTime.tryParse(expiresRaw)
        : null;
    if (parsedExpiry != null && DateTime.now().isAfter(parsedExpiry)) {
      await clear();
      return false;
    }
    try {
      final map = (jsonDecode(userRaw) as Map).cast<String, dynamic>();
      accessToken = token;
      expiresAt = parsedExpiry;
      user = UsuarioAdmin.fromJson(map);
      return true;
    } catch (_) {
      await clear();
      return false;
    }
  }

  Future<void> clear() async {
    accessToken = null;
    expiresAt = null;
    user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_expiresAtKey);
    await prefs.remove(_userKey);
  }
}

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  static const Duration _timeout = Duration(seconds: 20);
  final http.Client _client;
  final ApiSession session = ApiSession.instance;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
    bool authenticated = false,
  }) => _send('GET', AppConfig.apiUri(path, query), authenticated: authenticated);

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = false,
  }) => _send(
    'POST',
    AppConfig.apiUri(path),
    body: body ?? const {},
    authenticated: authenticated,
  );

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = false,
  }) => _send(
    'PUT',
    AppConfig.apiUri(path),
    body: body ?? const {},
    authenticated: authenticated,
  );

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = false,
  }) => _send(
    'PATCH',
    AppConfig.apiUri(path),
    body: body ?? const {},
    authenticated: authenticated,
  );

  Future<Map<String, dynamic>> delete(
    String path, {
    bool authenticated = false,
  }) => _send('DELETE', AppConfig.apiUri(path), authenticated: authenticated);

  /// Llama a endpoints JSON públicos fuera de /api/v1 (chatbot, reniec, rutas).
  Future<Map<String, dynamic>> getPublicJson(String webPath) async {
    final response = await _execute(
      () => _client
          .get(
            AppConfig.webUri(webPath),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(_timeout),
    );
    return _decodeAnyJson(response);
  }

  Future<Map<String, dynamic>> postPublicJson(
    String webPath, {
    required Map<String, dynamic> body,
  }) async {
    final response = await _execute(
      () => _client
          .post(
            AppConfig.webUri(webPath),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(_timeout),
    );
    return _decodeAnyJson(response);
  }

  Future<String> getHtml(String webPath) async {
    final response = await _execute(
      () => _client
          .get(
            AppConfig.webUri(webPath),
            headers: const {'Accept': 'text/html'},
          )
          .timeout(_timeout),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        'No se pudo cargar la información del servidor.',
        statusCode: response.statusCode,
      );
    }
    return utf8.decode(response.bodyBytes);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
    bool authenticated = false,
  }) async {
    if (authenticated && !session.isAuthenticated) {
      await session.clear();
      throw const ApiException(
        'Tu sesión expiró. Inicia sesión nuevamente.',
        code: 'TOKEN_EXPIRADO',
        statusCode: 401,
      );
    }

    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (authenticated && session.accessToken != null)
        'Authorization': 'Bearer ${session.accessToken}',
    };

    final response = await _execute(() {
      return switch (method) {
        'GET' => _client.get(uri, headers: headers).timeout(_timeout),
        'POST' =>
          _client
              .post(uri, headers: headers, body: jsonEncode(body))
              .timeout(_timeout),
        'PUT' =>
          _client
              .put(uri, headers: headers, body: jsonEncode(body))
              .timeout(_timeout),
        'PATCH' =>
          _client
              .patch(uri, headers: headers, body: jsonEncode(body))
              .timeout(_timeout),
        'DELETE' => _client.delete(uri, headers: headers).timeout(_timeout),
        _ => throw UnsupportedError('Método HTTP no soportado: $method'),
      };
    });

    if (response.statusCode == 401 && authenticated) {
      await session.clear();
    }

    return _decodeApiV1(response);
  }

  Future<http.Response> _execute(
    Future<http.Response> Function() requestFn,
  ) async {
    try {
      return await requestFn();
    } on TimeoutException {
      throw const ApiException(
        'La conexión con Huancayoga tardó demasiado. Intenta nuevamente.',
      );
    } on http.ClientException {
      throw const ApiException(
        'No se pudo conectar con Huancayoga. Revisa tu conexión a internet.',
      );
    } catch (_) {
      throw const ApiException(
        'No se pudo establecer comunicación con el servidor.',
      );
    }
  }

  Map<String, dynamic> _decodeApiV1(http.Response response) {
    final payload = _parseJsonMap(response);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        payload['success'] != true) {
      final errorMap = payload['error'] as Map?;
      final message =
          errorMap?['message'] as String? ??
          payload['message'] as String? ??
          'No se pudo completar la operación.';
      final code = errorMap?['code'] as String?;
      final details =
          (errorMap?['details'] as Map?)?.cast<String, dynamic>() ??
          (payload['errors'] as Map?)?.cast<String, dynamic>() ??
          const {};
      throw ApiException(
        message,
        code: code,
        statusCode: response.statusCode,
        details: details,
      );
    }
    return payload;
  }

  Map<String, dynamic> _decodeAnyJson(http.Response response) {
    final payload = _parseJsonMap(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final errorMap = payload['error'] as Map?;
      final message =
          payload['respuesta'] as String? ??
          payload['mensaje'] as String? ??
          errorMap?['message'] as String? ??
          payload['message'] as String? ??
          'No se pudo completar la operación.';
      throw ApiException(message, statusCode: response.statusCode);
    }
    return payload;
  }

  Map<String, dynamic> _parseJsonMap(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(
        'El servidor devolvió una respuesta no válida.',
        statusCode: response.statusCode,
      );
    }
  }
}
