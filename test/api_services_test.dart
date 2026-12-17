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
import 'package:huancayoga_app/services/turnstile_service.dart';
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

  test(
    'ApiService decodifica error.message y error.details del backend',
    () async {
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
    },
  );

  test(
    'ApiService explica cuando el backend no tiene publicada una ruta',
    () async {
      final api = ApiService(
        client: MockClient(
          (_) async => http.Response('<html>Not found</html>', 404),
        ),
      );
      await expectLater(
        api.post('/auth/client/login', body: const {}),
        throwsA(
          isA<ApiException>().having(
            (error) => error.code,
            'code',
            'API_ENDPOINT_NO_DISPONIBLE',
          ),
        ),
      );
    },
  );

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
    final admin = await auth.login(
      usuario: 'admin',
      password: 'secret',
      turnstileToken: 'captcha-proof',
    );

    expect(sentBody, {
      'usuario': 'admin',
      'password': 'secret',
      'turnstile_token': 'captcha-proof',
    });
    expect(admin.nombre, 'Dueña');
    expect(admin.rol, 'admin');
    expect(ApiSession.instance.isAuthenticated, isTrue);
    expect(ApiSession.instance.accessToken, 'tok-123');
  });

  test('TurnstileService obtiene la clave pública desde la API', () async {
    final client = MockClient((request) async {
      expect(request.url.path, endsWith('/api/v1/public/security-config'));
      return _jsonResponse({
        'success': true,
        'data': {
          'turnstile_requested': true,
          'turnstile_enabled': true,
          'turnstile_site_key': 'public-site-key',
        },
      }, 200);
    });

    final service = TurnstileService(api: ApiService(client: client));
    final configuration = await service.configuration();

    expect(configuration.enabled, isTrue);
    expect(configuration.siteKey, 'public-site-key');
    expect(
      TurnstileService.challengeUri('login').path,
      endsWith('/api/v1/public/turnstile-widget'),
    );
    expect(
      TurnstileService.challengeUri('login').queryParameters['purpose'],
      'login',
    );
  });

  test(
    'TurnstileService falla cerrado si el servidor lo exige sin configurarlo',
    () async {
      final api = ApiService(
        client: MockClient(
          (_) async => _jsonResponse({
            'success': true,
            'data': {
              'turnstile_requested': true,
              'turnstile_enabled': false,
              'turnstile_site_key': null,
            },
          }, 200),
        ),
      );

      await expectLater(
        TurnstileService(api: api).configuration(),
        throwsA(
          isA<ApiException>().having(
            (error) => error.code,
            'code',
            'TURNSTILE_CONFIG_INVALIDA',
          ),
        ),
      );
    },
  );

  test(
    'AuthService.loginCliente autentica contraseña y guarda rol cliente',
    () async {
      late Map<String, dynamic> sentBody;
      final client = MockClient((request) async {
        expect(request.url.path, endsWith('/api/v1/auth/client/login'));
        sentBody = jsonDecode(request.body) as Map<String, dynamic>;
        return _jsonResponse({
          'success': true,
          'data': {
            'access_token': 'client-token',
            'expires_in': 900,
            'usuario': {
              'id': 42,
              'nombre': 'Cliente de prueba',
              'rol': 'cliente',
              'usuario': '12345678',
            },
          },
        }, 200);
      });

      final auth = AuthService(api: ApiService(client: client));
      final user = await auth.loginCliente(
        dni: '12345678',
        password: 'clave-segura',
        turnstileToken: 'captcha-proof',
      );

      expect(sentBody, {
        'dni': '12345678',
        'password': 'clave-segura',
        'turnstile_token': 'captcha-proof',
      });
      expect(user.rol, 'cliente');
      expect(auth.currentUser?.id, 42);
      expect(ApiSession.instance.accessToken, 'client-token');
    },
  );

  test(
    'AuthService.registrarCliente envía la identidad validada y abre sesión',
    () async {
      late Map<String, dynamic> sentBody;
      final client = MockClient((request) async {
        sentBody = jsonDecode(request.body) as Map<String, dynamic>;
        return _jsonResponse({
          'success': true,
          'data': {
            'access_token': 'registered-client-token',
            'expires_in': 3600,
            'usuario': {'id': 42, 'nombre': 'Cliente', 'rol': 'cliente'},
          },
        }, 201);
      });

      final auth = AuthService(api: ApiService(client: client));
      await auth.registrarCliente(
        dni: '12345678',
        validacionDni: 'signed-dni-token',
        celular: '912345678',
        correo: 'cliente@example.test',
        password: 'secreto',
        confirmarPassword: 'secreto',
        turnstileToken: 'captcha-proof',
      );

      expect(sentBody, {
        'dni': '12345678',
        'validacion_dni': 'signed-dni-token',
        'celular': '912345678',
        'correo': 'cliente@example.test',
        'password': 'secreto',
        'confirmar_password': 'secreto',
        'turnstile_token': 'captcha-proof',
      });
      expect(ApiSession.instance.user?.rol, 'cliente');
      expect(ApiSession.instance.accessToken, 'registered-client-token');
    },
  );

  test(
    'AuthService.solicitarRecuperacion usa el endpoint del backend',
    () async {
      final client = MockClient((request) async {
        expect(
          request.url.path,
          endsWith('/api/v1/auth/client/password-reset'),
        );
        expect(jsonDecode(request.body), {'correo': 'persona@example.test'});
        return _jsonResponse({
          'success': true,
          'message':
              'Si el correo está asociado a una cuenta, recibirás un enlace.',
        }, 200);
      });

      final message = await AuthService(
        api: ApiService(client: client),
      ).solicitarRecuperacion(correo: ' persona@example.test ');

      expect(message, contains('Si el correo está asociado'));
    },
  );

  test('AuthService.logout revoca el token antes de limpiar la sesión', () async {
    await ApiSession.instance.save(
      token: 'logout-token',
      usuario: const UsuarioAdmin(id: 1, nombre: 'Admin', rol: 'admin'),
    );
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, endsWith('/api/v1/auth/logout'));
      expect(request.headers['Authorization'], 'Bearer logout-token');
      return _jsonResponse({'success': true, 'message': 'Sesión cerrada.'}, 200);
    });

    final revoked = await AuthService(
      api: ApiService(client: client),
    ).logout();

    expect(revoked, isTrue);
    expect(ApiSession.instance.isAuthenticated, isFalse);
    expect(ApiSession.instance.accessToken, isNull);
  });

  test('AuthService.logout reporta fallo del servidor y limpia localmente', () async {
    await ApiSession.instance.save(
      token: 'logout-token',
      usuario: const UsuarioAdmin(id: 1, nombre: 'Admin', rol: 'admin'),
    );
    final client = MockClient((_) async {
      return _jsonResponse({
        'success': false,
        'error': {'code': 'ERROR_INTERNO', 'message': 'Intenta luego.'},
      }, 503);
    });

    final revoked = await AuthService(
      api: ApiService(client: client),
    ).logout();

    expect(revoked, isFalse);
    expect(ApiSession.instance.isAuthenticated, isFalse);
    expect(ApiSession.instance.accessToken, isNull);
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

  test(
    'PublicacionService.listarPublicas consume la API JSON nativa',
    () async {
      final client = MockClient((request) async {
        expect(request.url.path, endsWith('/api/v1/public/publicaciones'));
        return _jsonResponse({
          'success': true,
          'data': [
            {
              'id': 12,
              'titulo': 'Respira',
              'contenido': 'Paz y calma',
              'tipo': 'frase',
              'estado': 'activo',
              'imagen': 'respira.jpg',
              'fecha_publicacion': '2026-08-17',
            },
          ],
        }, 200);
      });

      final posts = await PublicacionService(
        api: ApiService(client: client),
      ).listarPublicas();
      expect(posts, hasLength(1));
      expect(posts.single.id, 12);
      expect(posts.single.titulo, 'Respira');
      expect(posts.single.tipo, 'frase');
    },
  );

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
