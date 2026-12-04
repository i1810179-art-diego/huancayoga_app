import 'package:flutter/material.dart';

class AdminProductos extends StatelessWidget {
  const AdminProductos({super.key});

  @override
  Widget build(BuildContext context) {
    final productos = [
      ['Aceite esencial', 'S/ 25.00', 'Stock: 10'],
      ['Mat de yoga', 'S/ 60.00', 'Stock: 5'],
      ['Incienso natural', 'S/ 12.00', 'Stock: 20'],
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.add),
          label: const Text('Agregar producto'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2E7D32),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
        const SizedBox(height: 20),
        ...productos.map((p) {
          return Card(
            child: ListTile(
              leading: const Icon(Icons.shopping_bag, color: Color(0xFF2E7D32)),
              title: Text(p[0]),
              subtitle: Text('${p[1]}\n${p[2]}'),
              isThreeLine: true,
              trailing: const Icon(Icons.edit, color: Colors.orange),
            ),
          );
        }),
      ],
    );
  }
}
