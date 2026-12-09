import 'api_service.dart';

class ChatbotRespuesta {
  const ChatbotRespuesta({
    required this.respuesta,
    this.botonTexto,
    this.botonUrl,
  });

  final String respuesta;
  final String? botonTexto;
  final String? botonUrl;
}

class ChatbotService {
  ChatbotService({ApiService? api}) : _api = api ?? ApiService();
  final ApiService _api;

  Future<ChatbotRespuesta> enviarMensaje(String mensaje) async {
    final payload = await _api.postPublicJson(
      '/api/chatbot',
      body: {'mensaje': mensaje.trim()},
    );
    return ChatbotRespuesta(
      respuesta:
          payload['respuesta'] as String? ??
          '¿En qué más puedo ayudarte hoy?',
      botonTexto: payload['boton_texto'] as String?,
      botonUrl: payload['boton_url'] as String?,
    );
  }
}
