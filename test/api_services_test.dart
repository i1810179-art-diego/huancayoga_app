import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:huancayoga_app/config/app_config.dart';
import 'package:huancayoga_app/models/usuario.dart';
import 'package:huancayoga_app/services/api_exception.dart';
import 'package:huancayoga_app/services/api_service.dart';
import 'package:huancayoga_app/services/auth_service.dart';
import 'package:huancayoga_app/services/chatbot_service.dart';
import 'package:huancayoga_app/services/producto_service.dart';
import 'package:huancayoga_app/services/publicacion_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _jsonResponse(Map<String, dynamic> body, int statusCode) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    statusCode,
    headers: const {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ApiSession.instance.clear();
  });

  test('AppConfig.resolveImageUrl normaliza URLs y nombres de archivo', () {
    expect(AppConfig.resolveImageUrl(null, folder: 'productos'), isNull);
    expect(AppConfig.resolveImageUrl('  ', folder: 'productos'), isNull);
    expect(
      AppConfig.resolveImageUrl(
        'https://images.pexels.com/photos/1/test.jpeg',
        folder: 'productos',
      ),
      'https://images.pexels.com/photos/1/test.jpeg',
    );
    expect(
      AppConfig.resolveImageUrl('mat yoga.jpg', folder: 'productos'),
      '${AppConfig.webBaseUrl}/static/img/productos/mat%20yoga.jpg',
    );
    expect(
      AppConfig.resolveImageUrl('/static/img/a.png', folder: 'publicaciones'),
      '${AppConfig.webBaseUrl}/static/img/a.png',
    );
  });

  test('ApiService decodifica error.message y error.details del backend', () async {
    final client = MockClient((request) async {
      return _jsonResponse({
        'success': false,
        'error': {
          'code': 'DATOS_INVALIDOS',
          'message': 'Revisa los datos enviados.',
          'details': {'stock': 'Debe ser un entero no negativo.'},
        },
      }, 422);
    });

    final api = ApiService(client: client);
    expect(
      () => api.post('/auth/login', body: {'usuario': 'admin'}),
      throwsA(
        isA<ApiException>()
            .having((e) => e.message, 'message', 'Revisa los datos enviados.')
            .having((e) => e.code, 'code', 'DATOS_INVALIDOS')
            .having(
              (e) => e.details['stock'],
              'details.stock',
              'Debe ser un entero no negativo.',
            ),
      ),
    );
  });

  test('AuthService.login envía usuario y guarda sesión admin', () async {
    late Map<String, dynamic> sentBody;
    final client = MockClient((request) async {
      sentBody = jsonDecode(request.body) as Map<String, dynamic>;
      return _jsonResponse({
        'success': true,
        'message': 'Autenticación correcta',
        'data': {
          'access_token': 'tok-123',
          'token_type': 'Bearer',
          'expires_in': 3600,
          'usuario': {'id': 1, 'nombre': 'Dueña', 'rol': 'admin'},
        },
      }, 200);
    });

    final auth = AuthService(api: ApiService(client: client));
    final admin = await auth.login(usuario: 'admin', password: 'secret');

    expect(sentBody, {'usuario': 'admin', 'password': 'secret'});
    expect(admin.nombre, 'Dueña');
    expect(admin.rol, 'admin');
    expect(ApiSession.instance.isAuthenticated, isTrue);
    expect(ApiSession.instance.accessToken, 'tok-123');
  });

  test('ProductoService.listar envía Bearer y lee lista en data', () async {
    await ApiSession.instance.save(
      token: 'tok-abc',
      usuario: const UsuarioAdmin(id: 1, nombre: 'Admin', rol: 'admin'),
    );

    String? authHeader;
    final client = MockClient((request) async {
      authHeader = request.headers['Authorization'];
      return _jsonResponse({
        'success': true,
        'data': [
          {
            'id': 5,
            'nombre': 'Mat de yoga',
            'descripcion': '6 mm',
            'precio': 89.9,
            'stock': 12,
            'imagen': 'mat.jpg',
            'estado': 'activo',
          },
        ],
        'meta': {'page': 1, 'per_page': 50, 'total': 1, 'pages': 1},
      }, 200);
    });

    final service = ProductoService(api: ApiService(client: client));
    final listado = await service.listar();

    expect(authHeader, 'Bearer tok-abc');
    expect(listado.total, 1);
    expect(listado.items.single.nombre, 'Mat de yoga');
    expect(listado.items.single.isAvailable, isTrue);
  });

  test('PublicacionService.parsePublicHtml extrae tarjetas reales', () {
    const sampleHtml = '''
      <div class="col-md-6">
        <div class="card shadow h-100">
          <img src="https://images.pexels.com/photos/123.jpeg?auto=compress&amp;w=940" class="card-img-top">
          <div class="card-body p-4">
            <span class="badge bg-success mb-2">frase</span>
            <h3 class="text-success">Respira</h3>
            <p style="white-space: pre-line;">Paz &amp; calma</p>
            <small class="text-muted">2026-08-17 17:33:47</small>
          </div>
        </div>
      </div>
    ''';

    final posts = PublicacionService.parsePublicHtml(sampleHtml);
    expect(posts, hasLength(1));
    expect(posts.first.titulo, 'Respira');
    expect(posts.first.tipo, 'frase');
    expect(posts.first.contenido, 'Paz & calma');
    expect(
      posts.first.imageUrl,
      'https://images.pexels.com/photos/123.jpeg?auto=compress&w=940',
    );
  });

  test('ChatbotService.enviarMensaje parsea respuesta y botón', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/chatbot');
      return _jsonResponse({
        'ok': true,
        'respuesta': 'Puedes reservar aquí.',
        'boton_texto': 'Reservar cita',
        'boton_url': '/reservar',
      }, 200);
    });

    final chatbot = ChatbotService(api: ApiService(client: client));
    final res = await chatbot.enviarMensaje('quiero reservar');

    expect(res.respuesta, 'Puedes reservar aquí.');
    expect(res.botonTexto, 'Reservar cita');
    expect(res.botonUrl, '/reservar');
  });
}
