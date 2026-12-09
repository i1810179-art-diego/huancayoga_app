abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://huancayoga.dpdns.org/api/v1',
  );

  static const webBaseUrl = String.fromEnvironment(
    'WEB_BASE_URL',
    defaultValue: 'https://huancayoga.dpdns.org',
  );

  static Uri apiUri(String path, [Map<String, dynamic>? query]) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return _withQuery('$apiBaseUrl$normalizedPath', query);
  }

  static Uri webUri(String path, [Map<String, dynamic>? query]) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return _withQuery('$webBaseUrl$normalizedPath', query);
  }

  static Uri _withQuery(String rawUrl, Map<String, dynamic>? query) {
    final uri = Uri.parse(rawUrl);
    if (query == null || query.isEmpty) {
      return uri;
    }
    return uri.replace(
      queryParameters: query.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }

  /// Convierte el campo `imagen` de la BD en una URL utilizable.
  static String? resolveImageUrl(String? image, {required String folder}) {
    final value = image?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    if (value.startsWith('/')) {
      return '$webBaseUrl$value';
    }
    return '$webBaseUrl/static/img/$folder/${Uri.encodeComponent(value)}';
  }
}
