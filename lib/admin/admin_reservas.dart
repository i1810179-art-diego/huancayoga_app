import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import '../services/api_exception.dart';
import '../utils/app_theme.dart';

class AdminReservas extends StatefulWidget {
  const AdminReservas({super.key});

  @override
  State<AdminReservas> createState() => _AdminReservasState();
}

class _AdminReservasState extends State<AdminReservas> {
  final _service = AdminService();
  late Future<List<Map<String, dynamic>>> _reservations;

  @override
  void initState() {
    super.initState();
    _reservations = _service.reservas();
  }

  Future<void> _reload() async {
    final request = _service.reservas();
    setState(() => _reservations = request);
    await request;
  }

  Future<void> _update(Map<String, dynamic> reservation, String status) async {
    try {
      await _service.actualizarReserva(
        (reservation['id'] as num).toInt(),
        status,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Reserva actualizada: $status.')),
        );
        _reload();
      }
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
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
            return _ErrorList(
              message: snapshot.error is ApiException
                  ? (snapshot.error as ApiException).message
                  : 'No se pudieron cargar las reservas.',
              onRetry: _reload,
            );
          }
          final reservations = snapshot.data ?? const [];
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Reservas',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepGreen,
                ),
              ),
              const SizedBox(height: 6),
              Text('${reservations.length} solicitudes registradas'),
              const SizedBox(height: 16),
              if (reservations.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No hay reservas registradas.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              for (final reservation in reservations)
                _ReservationCard(
                  reservation: reservation,
                  onChange: (status) => _update(reservation, status),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({required this.reservation, required this.onChange});

  final Map<String, dynamic> reservation;
  final ValueChanged<String> onChange;

  @override
  Widget build(BuildContext context) {
    final status = '${reservation['estado'] ?? 'pendiente'}';
    final date = DateTime.tryParse('${reservation['fecha'] ?? ''}');
    final dateText = date == null
        ? '${reservation['fecha'] ?? ''}'
        : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    final program = reservation['tipo_reserva'] == 'institucional';
    final detail = [
      dateText,
      if (reservation['hora_texto'] != null) '${reservation['hora_texto']}',
      if (reservation['duracion_minutos'] != null)
        '${reservation['duracion_minutos']} min',
      '${reservation['cantidad_personas'] ?? 1} asistentes',
    ].where((item) => item.isNotEmpty).join(' · ');
    final color = switch (status) {
      'confirmada' => AppColors.yogaGreen,
      'cancelada' => Colors.red.shade700,
      'atendida' => AppColors.deepGreen,
      _ => AppColors.terracotta,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${reservation['servicio'] ?? 'Reserva'} · ${reservation['nombre_cliente'] ?? ''}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                Chip(
                  label: Text(status),
                  visualDensity: VisualDensity.compact,
                  labelStyle: TextStyle(color: color),
                ),
              ],
            ),
            Text(detail),
            if (program) ...[
              const SizedBox(height: 6),
              Text(
                'Institución: ${reservation['nombre_organizacion'] ?? '—'} · '
                '${reservation['categoria'] ?? 'Programa'}',
              ),
            ],
            if (reservation['celular'] != null)
              Text('Celular: ${reservation['celular']}'),
            if (reservation['comentario'] != null)
              Text('Nota: ${reservation['comentario']}'),
            if (status == 'pendiente' || status == 'confirmada') ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  if (status == 'pendiente')
                    OutlinedButton(
                      onPressed: () => onChange('confirmada'),
                      child: const Text('Confirmar'),
                    ),
                  if (status == 'confirmada')
                    OutlinedButton(
                      onPressed: () => onChange('atendida'),
                      child: const Text('Marcar atendida'),
                    ),
                  TextButton(
                    onPressed: () => onChange('cancelada'),
                    child: const Text('Cancelar'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorList extends StatelessWidget {
  const _ErrorList({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Text(message, textAlign: TextAlign.center),
      const SizedBox(height: 12),
      Center(
        child: OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Reintentar'),
        ),
      ),
    ],
  );
}
