import 'package:flutter/material.dart';

class AdminPublicaciones extends StatelessWidget {
  const AdminPublicaciones({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.add),
          label: const Text('Nueva publicación'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2E7D32),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
        const SizedBox(height: 20),
        _post('Beneficios del yoga en niños', 'Publicado'),
        _post('Nueva clase de meditación', 'Borrador'),
      ],
    );
  }

  static Widget _post(String titulo, String estado) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.article, color: Color(0xFF2E7D32)),
        title: Text(titulo),
        subtitle: Text('Estado: $estado'),
        trailing: const Icon(Icons.edit, color: Colors.orange),
      ),
    );
  }
}
