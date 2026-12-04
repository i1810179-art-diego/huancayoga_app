import 'package:flutter/material.dart';

class AdminCitas extends StatelessWidget {
  const AdminCitas({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.add),
          label: const Text('Crear nueva cita'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2E7D32),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
        const SizedBox(height: 20),
        _cita('Evaluación personalizada', 'María López', 'Viernes 5:00 PM'),
        _cita('Terapia de relajación', 'Carlos Ramos', 'Sábado 10:00 AM'),
      ],
    );
  }

  static Widget _cita(String titulo, String cliente, String fecha) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.calendar_month, color: Color(0xFF2E7D32)),
        title: Text(titulo),
        subtitle: Text('$cliente\n$fecha'),
        isThreeLine: true,
        trailing: const Icon(Icons.edit, color: Colors.orange),
      ),
    );
  }
}
