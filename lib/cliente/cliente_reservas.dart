import 'package:flutter/material.dart';
import '../services/api_exception.dart';
import '../services/reserva_service.dart';
import '../utils/app_theme.dart';
import '../widgets/huancayoga_ui.dart';

class ClienteReservas extends StatefulWidget {
  const ClienteReservas({super.key});
  @override
  State<ClienteReservas> createState() => _ClienteReservasState();
}

class _ClienteReservasState extends State<ClienteReservas> {
  final _service = ReservaService();
  late Future<List<Map<String, dynamic>>> _future;
  bool _creating = false;

  @override
  void initState() {
    super.initState();
    _future = _service.listarMias();
  }

  void _reload() => setState(() => _future = _service.listarMias());

  String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  Future<void> _newReservation() async {
    setState(() => _creating = true);
    try {
      final services = await _service.servicios();
      if (!mounted) return;
      final selectedService = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (context) => SimpleDialog(
          title: const Text('Elige un servicio'),
          children: services
              .map(
                (service) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, service),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.self_improvement,
                      color: AppColors.deepGreen,
                    ),
                    title: Text('${service['nombre']}'),
                    subtitle: Text(
                      '${service['duracion_minutos']} min · S/ ${service['precio']}',
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      );
      if (selectedService == null || !mounted) return;

      final now = DateTime.now();
      final selectedDate = await showDatePicker(
        context: context,
        firstDate: DateTime(
          now.year,
          now.month,
          now.day,
        ).add(const Duration(days: 1)),
        lastDate: now.add(const Duration(days: 365)),
        initialDate: now.add(const Duration(days: 1)),
      );
      if (selectedDate == null || !mounted) return;
      final date = _date(selectedDate);
      final times = await _service.horariosDisponibles(
        servicioId: selectedService['id'] as int,
        fecha: date,
      );
      if (!mounted) return;
      if (times.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No hay horarios disponibles para esa fecha.'),
          ),
        );
        return;
      }
      final selectedTime = await showDialog<String>(
        context: context,
        builder: (context) => SimpleDialog(
          title: const Text('Elige un horario'),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: times
                    .map(
                      (time) => ActionChip(
                        label: Text('${time['hora']}'),
                        onPressed: () =>
                            Navigator.pop(context, '${time['hora']}'),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      );
      if (selectedTime == null || !mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirmar reserva'),
          content: Text(
            '${selectedService['nombre']}\nFecha: $date\nHora: $selectedTime',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Volver'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Reservar'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      await _service.crear(
        servicioId: selectedService['id'] as int,
        fecha: date,
        hora: selectedTime,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reserva registrada. Pendiente de confirmación.'),
          ),
        );
        _reload();
      }
    } on ApiException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  Future<void> _cancel(Map<String, dynamic> reservation) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar reserva'),
        content: const Text('¿Confirmas que deseas cancelar esta reserva?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _service.cancelar(reservation['id'] as int);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Reserva cancelada.')));
        _reload();
      }
    } on ApiException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () async => _reload(),
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SectionTitle(
          'Mis reservas',
          subtitle: 'Agenda y consulta tus sesiones en Huancayoga.',
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _creating ? null : _newReservation,
            icon: _creating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add),
            label: const Text('Nueva reserva'),
          ),
        ),
        const SizedBox(height: 22),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError)
              return Center(child: Text(snapshot.error.toString()));
            final reservations = snapshot.data ?? const [];
            if (reservations.isEmpty)
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Text('Todavía no tienes reservas.'),
                ),
              );
            return Column(
              children: reservations.map((reservation) {
                final state = '${reservation['estado']}';
                final cancellable =
                    state == 'pendiente' || state == 'confirmada';
                return YogaListCard(
                  icon: Icons.self_improvement,
                  title: '${reservation['servicio']}',
                  subtitle:
                      '${reservation['fecha']} · ${reservation['hora']}\nEstado: $state',
                  trailing: cancellable
                      ? IconButton(
                          onPressed: () => _cancel(reservation),
                          icon: const Icon(
                            Icons.cancel_outlined,
                            color: AppColors.terracotta,
                          ),
                        )
                      : null,
                );
              }).toList(),
            );
          },
        ),
      ],
    ),
  );
}
