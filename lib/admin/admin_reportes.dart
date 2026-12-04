import 'package:flutter/material.dart';

class AdminReportes extends StatelessWidget {
  const AdminReportes({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        Text(
          'Reportes generales',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 15),
        Card(
          child: ListTile(
            leading: Icon(Icons.bar_chart, color: Color(0xFF2E7D32)),
            title: Text('Ventas semanales'),
            subtitle: Text('S/ 450.00 esta semana'),
          ),
        ),
        Card(
          child: ListTile(
            leading: Icon(Icons.attach_money, color: Color(0xFF2E7D32)),
            title: Text('Ventas mensuales'),
            subtitle: Text('S/ 1,850.00 este mes'),
          ),
        ),
        Card(
          child: ListTile(
            leading: Icon(Icons.event_available, color: Color(0xFF2E7D32)),
            title: Text('Reservas realizadas'),
            subtitle: Text('32 reservas este mes'),
          ),
        ),
        Card(
          child: ListTile(
            leading: Icon(Icons.shopping_bag, color: Color(0xFF2E7D32)),
            title: Text('Producto más vendido'),
            subtitle: Text('Mat de yoga'),
          ),
        ),
      ],
    );
  }
}
