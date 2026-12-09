import '../config/app_config.dart';

class Publicacion {
  const Publicacion({
    required this.id,
    required this.titulo,
    required this.contenido,
    required this.tipo,
    required this.estado,
    this.imagen,
    this.fechaPublicacion,
  });

  factory Publicacion.fromJson(Map<String, dynamic> json) {
    return Publicacion(
      id: (json['id'] as num?)?.toInt() ?? 0,
      titulo: '${json['titulo'] ?? ''}',
      contenido: '${json['contenido'] ?? ''}',
      imagen: json['imagen'] as String?,
      tipo: '${json['tipo'] ?? 'noticia'}',
      estado: '${json['estado'] ?? 'activo'}',
      fechaPublicacion: json['fecha_publicacion'] as String?,
    );
  }

  static const tiposPermitidos = [
    'monologo',
    'frase',
    'noticia',
    'foto',
    'promocion',
  ];

  final int id;
  final String titulo;
  final String contenido;
  final String? imagen;
  final String tipo;
  final String estado;
  final String? fechaPublicacion;

  bool get isActive => estado == 'activo';

  String? get imageUrl =>
      AppConfig.resolveImageUrl(imagen, folder: 'publicaciones');
}
