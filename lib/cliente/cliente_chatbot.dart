import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class ClienteChatbot extends StatefulWidget {
  const ClienteChatbot({super.key});
  @override
  State<ClienteChatbot> createState() => _ClienteChatbotState();
}

class _ClienteChatbotState extends State<ClienteChatbot> {
  final _controller = TextEditingController();
  String _flow = '';
  String _selection = '';
  final List<(bool, String)> _messages = [
    (
      false,
      '¡Hola! Soy tu asistente Huancayoga 🌿\n\nPuedo ayudarte con reservas, productos, horarios y pedidos. ¿Qué deseas hacer?',
    ),
  ];

  void _send([String? quickText]) {
    final text = (quickText ?? _controller.text).trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add((true, text));
      _messages.add((false, _answer(text)));
    });
    _controller.clear();
  }

  String _answer(String message) {
    final text = message.toLowerCase();
    if (text.contains('cancelar')) {
      _flow = '';
      return 'Proceso cancelado. ¿En qué más puedo ayudarte?';
    }
    if (_flow == 'session') {
      const sessions = {
        'a': 'Yoga individual',
        'b': 'Yoga grupal',
        'c': 'Yoga para niños',
        'd': 'Meditación',
      };
      _selection = sessions[text] ?? '';
      if (_selection.isEmpty) return 'Elige A, B, C o D para continuar.';
      _flow = 'schedule';
      return 'Elegiste $_selection.\n\nA) 9:00 a. m.\nB) 2:00 p. m.\nC) 4:00 p. m.\nD) 6:00 p. m.\n\n¿Qué horario prefieres?';
    }
    if (_flow == 'schedule') {
      const times = {
        'a': '9:00 a. m.',
        'b': '2:00 p. m.',
        'c': '4:00 p. m.',
        'd': '6:00 p. m.',
      };
      final time = times[text];
      if (time == null) return 'Elige A, B, C o D para seleccionar un horario.';
      _flow = '';
      return '¡Listo! Tu solicitud quedó preparada ✅\n\nSesión: $_selection\nHorario: $time\nEstado: pendiente de confirmación.';
    }
    if (text.contains('reserva') || text.contains('cita')) {
      _flow = 'session';
      return '¿Qué sesión deseas reservar?\n\nA) Yoga individual\nB) Yoga grupal\nC) Yoga para niños\nD) Meditación';
    }
    if (text.contains('producto'))
      return 'Tenemos mats de yoga, aceites esenciales e incienso natural. Puedes verlos en la sección Productos.';
    if (text.contains('horario'))
      return 'Los horarios referenciales son 9:00 a. m., 2:00 p. m., 4:00 p. m. y 6:00 p. m.';
    if (text.contains('pedido'))
      return 'Puedes consultar el estado de tus compras desde la tarjeta Mis pedidos.';
    return 'Puedo ayudarte con una reserva, los horarios, productos o pedidos. También puedes escribir “cancelar”.';
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 15),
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
                  'En línea · Bienestar y orientación',
                  style: TextStyle(fontSize: 12, color: AppColors.yogaGreen),
                ),
              ],
            ),
          ],
        ),
      ),
      Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _messages.length,
          itemBuilder: (_, index) {
            final (user, text) = _messages[index];
            return Align(
              alignment: user ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * .78,
                ),
                margin: const EdgeInsets.only(bottom: 11),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: user ? AppColors.deepGreen : Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(user ? 18 : 4),
                    bottomRight: Radius.circular(user ? 4 : 18),
                  ),
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    color: user ? Colors.white : AppColors.ink,
                    height: 1.4,
                  ),
                ),
              ),
            );
          },
        ),
      ),
      SizedBox(
        height: 42,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: ['Reserva', 'Horarios', 'Productos', 'Pedidos']
              .map(
                (text) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(text),
                    onPressed: () => _send(text),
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
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: const InputDecoration(
                  hintText: 'Escribe tu mensaje...',
                  prefixIcon: Icon(Icons.spa_outlined),
                ),
              ),
            ),
            const SizedBox(width: 9),
            IconButton.filled(
              onPressed: _send,
              style: IconButton.styleFrom(backgroundColor: AppColors.deepGreen),
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    ],
  );
}
