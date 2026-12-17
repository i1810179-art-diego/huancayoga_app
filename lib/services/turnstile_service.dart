import '../config/app_config.dart';
import 'api_exception.dart';
import 'api_service.dart';

class TurnstileConfiguration {
  const TurnstileConfiguration({
    required this.enabled,
    this.siteKey,
  });

  final bool enabled;
  final String? siteKey;
}

class TurnstileService {
  TurnstileService({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  Future<TurnstileConfiguration> configuration() async {
    final response = await _api.get('/public/security-config');
    final data = response['data'];
    if (data is! Map) {
      throw const ApiException(
        'El servidor no devolvió la configuración de seguridad.',
        code: 'TURNSTILE_CONFIG_INVALIDA',
      );
    }

    final requested = data['turnstile_requested'] == true;
    final enabled = data['turnstile_enabled'] == true;
    final siteKey = data['turnstile_site_key'];
    if (requested && (!enabled || siteKey is! String || siteKey.isEmpty)) {
      throw const ApiException(
        'Turnstile está activado en el servidor, pero falta completar su configuración.',
        code: 'TURNSTILE_CONFIG_INVALIDA',
      );
    }
    if (enabled && (siteKey is! String || siteKey.isEmpty)) {
      throw const ApiException(
        'El servidor no proporcionó la clave pública de Turnstile.',
        code: 'TURNSTILE_CONFIG_INVALIDA',
      );
    }
    return TurnstileConfiguration(
      enabled: enabled,
      siteKey: enabled ? siteKey as String : null,
    );
  }

  static Uri challengeUri(String purpose) => AppConfig.apiUri(
    '/public/turnstile-widget',
    {'purpose': purpose},
  );
}
