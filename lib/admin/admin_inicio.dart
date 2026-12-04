import 'package:flutter/material.dart';

class AdminInicio extends StatelessWidget {
  const AdminInicio({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF2E7D32),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Panel de la Dueña',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Control general de Huancayoga.',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _card(Icons.people, 'Clientes registrados', '25 clientes'),
        _card(Icons.event_available, 'Reservas de hoy', '5 reservas'),
        _card(Icons.calendar_month, 'Citas pendientes', '3 citas'),
        _card(Icons.shopping_bag, 'Productos activos', '12 productos'),
        _card(Icons.receipt_long, 'Pedidos recientes', '4 pedidos'),
      ],
    );
  }

  static Widget _card(IconData icon, String title, String subtitle) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        leading: Icon(icon, color: Color(0xFF2E7D32), size: 35),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
      ),
    );
  }
}
