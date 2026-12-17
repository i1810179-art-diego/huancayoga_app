import 'package:flutter/material.dart';
import '../services/api_exception.dart';
import '../services/cliente_service.dart';
import '../utils/app_theme.dart';

class ClienteCitas extends StatefulWidget {
  const ClienteCitas({super.key});

  @override
  State<ClienteCitas> createState() => _ClienteCitasState();
}

class _ClienteCitasState extends State<ClienteCitas> {
  late Future<List<Map<String, dynamic>>> _reservations;

  @override
  void initState() {
    super.initState();
    _reservations = ClienteService().reservas();
  }

  Future<void> _reload() async {
    final request = ClienteService().reservas();
    setState(() => _reservations = request);
    await request;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _reload,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _reservations,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final message = snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'No se pudieron cargar tus reservas.';
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Center(
                  child: OutlinedButton.icon(
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ),
              ],
            );
          }

          final reservations = snapshot.data ?? const [];
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Mis reservas',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepGreen,
                ),
              ),
              const SizedBox(height: 6),
              const Text('Consulta tus clases regulares y programas privados.'),
              const SizedBox(height: 16),
              if (reservations.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(22),
                    child: Text(
                      'Todavía no tienes reservas registradas.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              for (final reservation in reservations)
                _ReservationCard(reservation: reservation),
            ],
          );
        },
      ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({required this.reservation});

  final Map<String, dynamic> reservation;

  @override
  Widget build(BuildContext context) {
    final state = '${reservation['estado'] ?? 'pendiente'}';
    final date = DateTime.tryParse('${reservation['fecha'] ?? ''}');
    final dateText = date == null
        ? '${reservation['fecha'] ?? ''}'
        : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    final detail = [
      if (dateText.isNotEmpty) dateText,
      if (reservation['hora_texto'] != null) '${reservation['hora_texto']}',
      if (reservation['duracion_minutos'] != null)
        '${reservation['duracion_minutos']} min',
    ].join(' · ');
    final color = switch (state) {
      'confirmada' => AppColors.yogaGreen,
      'cancelada' => Colors.red.shade700,
      'atendida' => AppColors.deepGreen,
      _ => AppColors.terracotta,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: AppColors.softGreen,
          child: Icon(Icons.self_improvement, color: AppColors.deepGreen),
        ),
        title: Text(
          '${reservation['servicio'] ?? 'Reserva'}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(detail),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            state[0].toUpperCase() + state.substring(1),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}
