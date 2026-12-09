import 'package:flutter/material.dart';
import '../services/api_exception.dart';
import '../services/chatbot_service.dart';
import '../utils/app_theme.dart';

class _ChatMessage {
  const _ChatMessage({
    required this.isUser,
    required this.text,
    this.actionLabel,
    this.actionUrl,
  });

  final bool isUser;
  final String text;
  final String? actionLabel;
  final String? actionUrl;
}

class ClienteChatbot extends StatefulWidget {
  const ClienteChatbot({this.onNavigatePath, super.key});

  final ValueChanged<String>? onNavigatePath;

  @override
  State<ClienteChatbot> createState() => _ClienteChatbotState();
}

class _ClienteChatbotState extends State<ClienteChatbot> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _service = ChatbotService();
  bool _sending = false;

  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      isUser: false,
      text:
          '¡Hola! Soy tu asistente Huancayoga 🌿\n\nEstoy conectado al sistema en línea. Puedo ayudarte con reservas, horarios, productos, pedidos o publicaciones. ¿Qué deseas consultar?',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send([String? quickText]) async {
    final text = (quickText ?? _controller.text).trim();
    if (text.isEmpty || _sending) {
      return;
    }
    _controller.clear();
    setState(() {
      _messages.add(_ChatMessage(isUser: true, text: text));
      _sending = true;
    });
    _scrollToBottom();

    try {
      final result = await _service.enviarMensaje(text);
      if (!mounted) {
        return;
      }
      setState(() {
        _messages.add(
          _ChatMessage(
            isUser: false,
            text: result.respuesta,
            actionLabel: result.botonTexto,
            actionUrl: result.botonUrl,
          ),
        );
      });
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _messages.add(_ChatMessage(isUser: false, text: error.message));
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _messages.add(
          const _ChatMessage(
            isUser: false,
            text:
                'No se pudo contactar al asistente en este momento. Intenta nuevamente.',
          ),
        );
      });
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
        color: AppColors.beige,
        child: const Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.deepGreen,
              child: Icon(Icons.self_improvement, color: Colors.white),
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Asistente Huancayoga',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepGreen,
                  ),
                ),
                Text(
                  'En línea · Conectado a huancayoga.dpdns.org',
                  style: TextStyle(fontSize: 12, color: AppColors.yogaGreen),
                ),
              ],
            ),
          ],
        ),
      ),
      Expanded(
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          itemCount: _messages.length + (_sending ? 1 : 0),
          itemBuilder: (_, index) {
            if (_sending && index == _messages.length) {
              return const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            }
            final message = _messages[index];
            return Align(
              alignment: message.isUser
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * .80,
                ),
                margin: const EdgeInsets.only(bottom: 11),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: message.isUser ? AppColors.deepGreen : Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(message.isUser ? 18 : 4),
                    bottomRight: Radius.circular(message.isUser ? 4 : 18),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.text,
                      style: TextStyle(
                        color: message.isUser ? Colors.white : AppColors.ink,
                        height: 1.4,
                      ),
                    ),
                    if (!message.isUser &&
                        message.actionLabel != null &&
                        message.actionUrl != null &&
                        widget.onNavigatePath != null) ...[
                      const SizedBox(height: 10),
                      FilledButton.tonalIcon(
                        onPressed: () =>
                            widget.onNavigatePath!(message.actionUrl!),
                        icon: const Icon(Icons.arrow_forward, size: 16),
                        label: Text(message.actionLabel!),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
      SizedBox(
        height: 44,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: ['Reservar cita', 'Horarios', 'Productos', 'Mis pedidos']
              .map(
                (text) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(text),
                    onPressed: _sending ? null : () => _send(text),
                  ),
                ),
              )
              .toList(),
        ),
      ),
      Container(
        padding: const EdgeInsets.all(12),
        color: Colors.white,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                enabled: !_sending,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: const InputDecoration(
                  hintText: 'Escribe tu consulta...',
                  prefixIcon: Icon(Icons.spa_outlined),
                ),
              ),
            ),
            const SizedBox(width: 9),
            IconButton.filled(
              onPressed: _sending ? null : _send,
              style: IconButton.styleFrom(backgroundColor: AppColors.deepGreen),
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    ],
  );
}
