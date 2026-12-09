import '../config/app_config.dart';

class Producto {
  const Producto({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.stock,
    required this.estado,
    this.descripcion,
    this.imagen,
    this.fechaCreacion,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nombre: '${json['nombre'] ?? ''}',
      descripcion: json['descripcion'] as String?,
      precio: (json['precio'] as num?)?.toDouble() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      imagen: json['imagen'] as String?,
      estado: '${json['estado'] ?? 'activo'}',
      fechaCreacion: json['fecha_creacion'] as String?,
    );
  }

  final int id;
  final String nombre;
  final String? descripcion;
  final double precio;
  final int stock;
  final String? imagen;
  final String estado;
  final String? fechaCreacion;

  bool get isActive => estado == 'activo';
  bool get isAvailable => isActive && stock > 0;

  String? get imageUrl =>
      AppConfig.resolveImageUrl(imagen, folder: 'productos');
}
