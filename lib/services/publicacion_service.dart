import '../models/publicacion.dart';
import 'api_service.dart';

class PublicacionListado {
  const PublicacionListado({
    required this.items,
    required this.page,
    required this.perPage,
    required this.total,
    required this.pages,
  });

  final List<Publicacion> items;
  final int page;
  final int perPage;
  final int total;
  final int pages;
}

class PublicacionService {
  PublicacionService({ApiService? api}) : _api = api ?? ApiService();
  final ApiService _api;

  /// Consulta publicaciones reales desde la API REST (requiere sesión admin).
  Future<PublicacionListado> listar({
    int page = 1,
    int perPage = 50,
    String? estado,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      if (estado != null && estado.isNotEmpty) 'estado': estado,
    };
    final payload = await _api.get(
      '/publicaciones',
      query: query,
      authenticated: true,
    );
    final rawList = (payload['data'] as List?) ?? const [];
    final meta = (payload['meta'] as Map?)?.cast<String, dynamic>() ?? const {};
    return PublicacionListado(
      items: rawList
          .map(
            (item) =>
                Publicacion.fromJson((item as Map).cast<String, dynamic>()),
          )
          .toList(),
      page: (meta['page'] as num?)?.toInt() ?? page,
      perPage: (meta['per_page'] as num?)?.toInt() ?? perPage,
      total: (meta['total'] as num?)?.toInt() ?? rawList.length,
      pages: (meta['pages'] as num?)?.toInt() ?? 1,
    );
  }

  /// Obtiene las publicaciones públicas activas directamente desde `/publicaciones`.
  Future<List<Publicacion>> listarPublicas() async {
    final html = await _api.getHtml('/publicaciones');
    return parsePublicHtml(html);
  }

  static List<Publicacion> parsePublicHtml(String html) {
    final cardRegex = RegExp(
      r'<div class="card shadow h-100">(.*?)</div>\s*</div>\s*</div>',
      dotAll: true,
    );
    final imgRegex = RegExp(r'<img[^>]+src="([^"]+)"', dotAll: true);
    final badgeRegex = RegExp(
      r'<span class="badge[^"]*">(.*?)</span>',
      dotAll: true,
    );
    final titleRegex = RegExp(r'<h3[^>]*>(.*?)</h3>', dotAll: true);
    final contentRegex = RegExp(r'<p[^>]*>(.*?)</p>', dotAll: true);
    final dateRegex = RegExp(
      r'<small class="text-muted">(.*?)</small>',
      dotAll: true,
    );

    final results = <Publicacion>[];
    var index = 1;
    for (final match in cardRegex.allMatches(html)) {
      final block = match.group(1) ?? '';
      final titulo = _unescapeHtml(titleRegex.firstMatch(block)?.group(1) ?? '');
      if (titulo.isEmpty) {
        continue;
      }
      final contenido = _unescapeHtml(
        contentRegex.firstMatch(block)?.group(1) ?? '',
      );
      final tipo = _unescapeHtml(
        badgeRegex.firstMatch(block)?.group(1) ?? 'noticia',
      );
      final rawImg = imgRegex.firstMatch(block)?.group(1);
      final imagen = rawImg == null ? null : _unescapeHtml(rawImg);
      final fecha = _unescapeHtml(dateRegex.firstMatch(block)?.group(1) ?? '');

      results.add(
        Publicacion(
          id: index++,
          titulo: titulo,
          contenido: contenido,
          imagen: imagen,
          tipo: tipo,
          estado: 'activo',
          fechaPublicacion: fecha.isEmpty ? null : fecha,
        ),
      );
    }
    return results;
  }

  static String _unescapeHtml(String input) {
    return input
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&#x27;', "'")
        .replaceAll('&nbsp;', ' ')
        .trim();
  }

  Future<Publicacion> crear({
    required String titulo,
    required String contenido,
    required String tipo,
    String? imagen,
    String estado = 'activo',
  }) async {
    final payload = await _api.post(
      '/publicaciones',
      authenticated: true,
      body: {
        'titulo': titulo.trim(),
        'contenido': contenido.trim(),
        'tipo': tipo,
        'imagen': imagen?.trim().isEmpty == true ? null : imagen?.trim(),
        'estado': estado,
      },
    );
    return Publicacion.fromJson(
      (payload['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<Publicacion> actualizar(
    int id, {
    String? titulo,
    String? contenido,
    String? tipo,
    String? imagen,
    String? estado,
  }) async {
    final body = <String, dynamic>{
      'titulo': ?titulo?.trim(),
      'contenido': ?contenido?.trim(),
      'tipo': ?tipo,
      if (imagen != null)
        'imagen': imagen.trim().isEmpty ? null : imagen.trim(),
      'estado': ?estado,
    };
    final payload = await _api.patch(
      '/publicaciones/$id',
      authenticated: true,
      body: body,
    );
    return Publicacion.fromJson(
      (payload['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<void> desactivar(int id) async {
    await _api.delete('/publicaciones/$id', authenticated: true);
  }

  Future<Publicacion> activar(int id) => actualizar(id, estado: 'activo');
}
