import 'package:flutter/material.dart';

class AdminPedidos extends StatelessWidget {
  const AdminPedidos({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        Card(
          child: ListTile(
            leading: Icon(Icons.receipt_long, color: Color(0xFF2E7D32)),
            title: Text('Pedido #001 - María López'),
            subtitle: Text('Mat de yoga\nEstado: En proceso'),
            isThreeLine: true,
            trailing: Text('S/ 60.00'),
          ),
        ),
        Card(
          child: ListTile(
            leading: Icon(Icons.receipt_long, color: Color(0xFF2E7D32)),
            title: Text('Pedido #002 - Carlos Ramos'),
            subtitle: Text('Aceite esencial\nEstado: Entregado'),
            isThreeLine: true,
            trailing: Text('S/ 25.00'),
          ),
        ),
      ],
    );
  }
}
