import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import 'api_exception.dart';

class ApiSession {
  ApiSession._();
  static final ApiSession instance = ApiSession._();

  String? accessToken;
  String? refreshToken;
  Map<String, dynamic>? user;

  bool get isAuthenticated => accessToken != null;

  void clear() {
    accessToken = null;
    refreshToken = null;
    user = null;
  }
}

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  final ApiSession session = ApiSession.instance;
  bool _refreshing = false;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
    bool authenticated = false,
  }) => _send('GET', path, query: query, authenticated: authenticated);

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = false,
  }) =>
      _send('POST', path, body: body ?? const {}, authenticated: authenticated);

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = false,
  }) => _send(
    'PATCH',
    path,
    body: body ?? const {},
    authenticated: authenticated,
  );

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? body,
    bool authenticated = false,
    bool retryAfterRefresh = true,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (authenticated && session.accessToken != null)
        'Authorization': 'Bearer ${session.accessToken}',
    };

    http.Response response;
    final uri = AppConfig.apiUri(path, query);
    try {
      response = switch (method) {
        'GET' => await _client.get(uri, headers: headers),
        'POST' => await _client.post(
          uri,
          headers: headers,
          body: jsonEncode(body),
        ),
        'PATCH' => await _client.patch(
          uri,
          headers: headers,
          body: jsonEncode(body),
        ),
        _ => throw UnsupportedError('Método HTTP no soportado: $method'),
      };
    } on http.ClientException {
      throw const ApiException(
        'No se pudo conectar con Huancayoga. Revisa tu conexión a internet.',
      );
    } catch (_) {
      throw const ApiException(
        'La conexión tardó demasiado o no está disponible.',
      );
    }

    if (response.statusCode == 401 &&
        authenticated &&
        retryAfterRefresh &&
        session.refreshToken != null) {
      final refreshed = await _refresh();
      if (refreshed) {
        return _send(
          method,
          path,
          query: query,
          body: body,
          authenticated: authenticated,
          retryAfterRefresh: false,
        );
      }
    }
    return _decode(response);
  }

  Future<bool> _refresh() async {
    if (_refreshing) return false;
    _refreshing = true;
    try {
      final response = await _client.post(
        AppConfig.apiUri('/auth/refresh'),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'refresh_token': session.refreshToken}),
      );
      final payload = _decode(response);
      final data = payload['data'] as Map<String, dynamic>;
      session.accessToken = data['access_token'] as String?;
      session.refreshToken = data['refresh_token'] as String?;
      return session.accessToken != null && session.refreshToken != null;
    } catch (_) {
      session.clear();
      return false;
    } finally {
      _refreshing = false;
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> payload;
    try {
      payload =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(
        'El servidor devolvió una respuesta no válida.',
        statusCode: response.statusCode,
      );
    }
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        payload['success'] != true) {
      throw ApiException(
        payload['message'] as String? ?? 'No se pudo completar la operación.',
        statusCode: response.statusCode,
        errors:
            (payload['errors'] as Map?)?.cast<String, dynamic>() ?? const {},
      );
    }
    return payload;
  }
}
