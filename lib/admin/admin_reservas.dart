import 'package:flutter/material.dart';

class AdminReservas extends StatelessWidget {
  const AdminReservas({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _reserva(
          'María López',
          'Yoga para principiantes',
          'Hoy 6:00 PM',
          'Pendiente',
        ),
        _reserva(
          'Carlos Ramos',
          'Meditación guiada',
          'Mañana 7:00 PM',
          'Confirmada',
        ),
        _reserva('Ana Torres', 'Yoga niños', 'Viernes 4:00 PM', 'Pendiente'),
      ],
    );
  }

  static Widget _reserva(
    String cliente,
    String clase,
    String fecha,
    String estado,
  ) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.event_available, color: Color(0xFF2E7D32)),
        title: Text(
          cliente,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('$clase\n$fecha'),
        isThreeLine: true,
        trailing: Text(
          estado,
          style: const TextStyle(
            color: Color(0xFF2E7D32),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
