import 'package:flutter/material.dart';
import '../services/reserva_service.dart';
import '../widgets/huancayoga_ui.dart';

class ClienteCitas extends StatefulWidget {
  const ClienteCitas({super.key});
  @override
  State<ClienteCitas> createState() => _ClienteCitasState();
}

class _ClienteCitasState extends State<ClienteCitas> {
  late Future<List<Map<String, dynamic>>> _future;
  @override
  void initState() {
    super.initState();
    _future = ReservaService().listarMias();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const SectionTitle(
        'Próximas citas',
        subtitle: 'Reservas pendientes y confirmadas en Huancayoga.',
      ),
      const SizedBox(height: 20),
      FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return Center(child: Text(snapshot.error.toString()));
          final appointments = (snapshot.data ?? const [])
              .where(
                (item) =>
                    item['estado'] == 'pendiente' ||
                    item['estado'] == 'confirmada',
              )
              .toList();
          if (appointments.isEmpty)
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Text('No tienes próximas citas.'),
              ),
            );
          return Column(
            children: appointments
                .map(
                  (item) => YogaListCard(
                    icon: Icons.calendar_month,
                    title: '${item['servicio']}',
                    subtitle:
                        '${item['fecha']} · ${item['hora']}\nEstado: ${item['estado']}',
                  ),
                )
                .toList(),
          );
        },
      ),
    ],
  );
}
