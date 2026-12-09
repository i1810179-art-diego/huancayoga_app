class UsuarioAdmin {
  const UsuarioAdmin({
    required this.id,
    required this.nombre,
    required this.rol,
    this.usuario,
  });

  factory UsuarioAdmin.fromJson(Map<String, dynamic> json) {
    return UsuarioAdmin(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nombre: '${json['nombre'] ?? 'Administrador'}',
      rol: '${json['rol'] ?? 'admin'}',
      usuario: json['usuario'] as String?,
    );
  }

  final int id;
  final String nombre;
  final String rol;
  final String? usuario;

  Map<String, dynamic> toJson() => {
    'id': id,
    'nombre': nombre,
    'rol': rol,
    if (usuario != null) 'usuario': usuario,
  };
}
