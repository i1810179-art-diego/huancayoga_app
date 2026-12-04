import 'package:flutter/material.dart';

class AdminClientes extends StatelessWidget {
  const AdminClientes({super.key});

  @override
  Widget build(BuildContext context) {
    final clientes = [
      'María López',
      'Carlos Ramos',
      'Ana Torres',
      'Lucía Quispe',
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: clientes.length,
      itemBuilder: (context, index) {
        return Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFF2E7D32),
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text(clientes[index]),
            subtitle: const Text('cliente@correo.com\n999 999 999'),
            isThreeLine: true,
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          ),
        );
      },
    );
  }
}
