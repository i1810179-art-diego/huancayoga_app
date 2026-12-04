import 'package:flutter/material.dart';

class AdminPerfil extends StatelessWidget {
  const AdminPerfil({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const CircleAvatar(
          radius: 50,
          backgroundColor: Color(0xFF2E7D32),
          child: Icon(Icons.person, size: 60, color: Colors.white),
        ),
        const SizedBox(height: 15),
        const Center(
          child: Text(
            'Dueña Huancayoga',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        const Center(
          child: Text(
            'admin@huancayoga.com',
            style: TextStyle(color: Colors.grey),
          ),
        ),
        const SizedBox(height: 25),
        const Card(
          child: ListTile(
            leading: Icon(Icons.phone, color: Color(0xFF2E7D32)),
            title: Text('Teléfono'),
            subtitle: Text('999 999 999'),
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.location_on, color: Color(0xFF2E7D32)),
            title: Text('Ubicación'),
            subtitle: Text('Huancayo, Perú'),
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/login');
          },
          icon: const Icon(Icons.logout),
          label: const Text('Cerrar sesión'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ],
    );
  }
}
