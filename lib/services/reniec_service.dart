import 'api_service.dart';

class ReniecDatos {
  const ReniecDatos({
    required this.dni,
    required this.nombres,
    required this.apellidoPaterno,
    required this.apellidoMaterno,
    required this.validacionDni,
  });

  final String dni;
  final String nombres;
  final String apellidoPaterno;
  final String apellidoMaterno;
  final String validacionDni;
}

class ReniecService {
  ReniecService({ApiService? api}) : _api = api ?? ApiService();
  final ApiService _api;

  Future<ReniecDatos> consultarDni(String dni) async {
    final payload = await _api.getPublicJson('/api/reniec/$dni');
    return ReniecDatos(
      dni: '${payload['dni'] ?? dni}',
      nombres: '${payload['nombres'] ?? ''}',
      apellidoPaterno: '${payload['apellido_paterno'] ?? ''}',
      apellidoMaterno: '${payload['apellido_materno'] ?? ''}',
      validacionDni: '${payload['validacion_dni'] ?? ''}',
    );
  }
}
