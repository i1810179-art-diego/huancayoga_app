import 'package:flutter/material.dart';
import '../services/api_exception.dart';
import '../services/cliente_service.dart';
import '../utils/app_theme.dart';
import '../utils/reservation_categories.dart';

class ClienteReservas extends StatefulWidget {
  const ClienteReservas({super.key});

  @override
  State<ClienteReservas> createState() => _ClienteReservasState();
}

class _ClienteReservasState extends State<ClienteReservas> {
  final _service = ClienteService();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _organization = TextEditingController();
  final _ageRange = TextEditingController();
  final _supportNeeds = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  late Future<Map<String, dynamic>> _options;
  Map<String, dynamic>? _selectedService;
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  String? _time;
  String? _category;
  int? _duration;
  int _people = 1;
  bool _institutional = false;
  bool _externalPlace = false;
  bool _loading = false;
  String? _error;
  String? _confirmation;

  @override
  void initState() {
    super.initState();
    _options = _loadOptions();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _organization.dispose();
    _ageRange.dispose();
    _supportNeeds.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _loadOptions() async {
    final options = await _service.opcionesReserva();
    final services = (options['servicios'] as List)
        .whereType<Map>()
        .map((item) => item.cast<String, dynamic>())
        .toList();
    if (services.isEmpty) {
      throw const FormatException(
        'No hay servicios disponibles para reservar.',
      );
    }
    if (mounted && _selectedService == null) {
      final hours = (options['horas'] as List).cast<String>();
      final categories = parseReservationCategories(
        options['categorias_programa'],
      );
      final durations = (options['duraciones_programa'] as List)
          .map((value) => (value as num).toInt())
          .toList();
      setState(() {
        _selectedService = services.first;
        _time = hours.isEmpty ? null : hours.first;
        _category = categories.isEmpty ? null : categories.keys.first;
        _duration = durations.isEmpty ? null : durations.first;
      });
    }
    return options;
  }

  Future<void> _pickDate(Map<String, dynamic> options) async {
    final minimum = DateTime.parse(options['fecha_minima'] as String);
    final maximum = DateTime.parse(options['fecha_maxima'] as String);
    final initial = _date.isBefore(minimum)
        ? minimum
        : _date.isAfter(maximum)
        ? maximum
        : _date;
    final selected = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: minimum,
      lastDate: maximum,
      locale: const Locale('es', 'PE'),
    );
    if (selected != null) setState(() => _date = selected);
  }

  Future<void> _submit(Map<String, dynamic> options) async {
    final selectedService = _selectedService;
    if (selectedService == null || _time == null) {
      setState(() => _error = 'Selecciona un servicio y un horario.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _confirmation = null;
    });
    try {
      final body = <String, dynamic>{
        'tipo_reserva': _institutional ? 'institucional' : 'regular',
        'nombre_cliente': _name.text.trim(),
        'celular': _phone.text.trim(),
        'correo': _email.text.trim(),
        'servicio_id': (selectedService['id'] as num).toInt(),
        'cantidad_personas': _people,
        'fecha':
            '${_date.year.toString().padLeft(4, '0')}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
        'hora': _time,
        'comentario': _notes.text.trim(),
      };
      if (_institutional) {
        body.addAll({
          'duracion_minutos': _duration,
          'categoria': _category,
          'nombre_organizacion': _organization.text.trim(),
          'rango_edad': _ageRange.text.trim(),
          'necesidades_apoyo': _supportNeeds.text.trim(),
          'tipo_lugar': _externalPlace ? 'externo' : 'local',
          'direccion_externa': _externalPlace ? _address.text.trim() : '',
        });
      }
      final result = await _service.crearReserva(body);
      if (mounted) {
        setState(() {
          _confirmation =
              'Solicitud #${result['id']} enviada. El equipo confirmará la disponibilidad.';
        });
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo enviar la reserva. Intenta nuevamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _options,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          final message = snapshot.error is ApiException
              ? (snapshot.error as ApiException).message
              : 'No se pudieron cargar las opciones de reserva.';
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _options = _loadOptions()),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          );
        }

        final options = snapshot.data!;
        final services = (options['servicios'] as List)
            .whereType<Map>()
            .map((item) => item.cast<String, dynamic>())
            .toList();
        final hours = (options['horas'] as List).cast<String>();
        final categories = parseReservationCategories(
          options['categorias_programa'],
        );
        final durations = (options['duraciones_programa'] as List)
            .map((value) => (value as num).toInt())
            .toList();
        final maxPeople = (options['max_asistentes'] as num).toInt();
        final dateText =
            '${_date.day.toString().padLeft(2, '0')}/${_date.month.toString().padLeft(2, '0')}/${_date.year}';

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Elige cómo deseas reservar',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.deepGreen,
              ),
            ),
            const SizedBox(height: 6),
            const Text('Clases regulares y programas institucionales.'),
            const SizedBox(height: 16),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Clase regular')),
                ButtonSegment(value: true, label: Text('Institución')),
              ],
              selected: {_institutional},
              onSelectionChanged: _loading
                  ? null
                  : (values) => setState(() {
                      _institutional = values.first;
                      _error = null;
                    }),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              enabled: !_loading,
              decoration: const InputDecoration(labelText: 'Nombre completo'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phone,
              enabled: !_loading,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Celular'),
            ),
            if (_institutional) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _email,
                enabled: !_loading,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Correo'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _organization,
                enabled: !_loading,
                decoration: const InputDecoration(
                  labelText: 'Institución, empresa o grupo',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Tipo de grupo'),
                items: categories.entries
                    .map(
                      (entry) => DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                    )
                    .toList(),
                onChanged: _loading
                    ? null
                    : (value) => setState(() => _category = value),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _duration,
                decoration: const InputDecoration(labelText: 'Duración'),
                items: durations
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text('$value minutos'),
                      ),
                    )
                    .toList(),
                onChanged: _loading
                    ? null
                    : (value) => setState(() => _duration = value),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _ageRange,
                enabled: !_loading,
                decoration: const InputDecoration(
                  labelText: 'Rango de edad (opcional)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _supportNeeds,
                enabled: !_loading,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Necesidades de apoyo (opcional)',
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _externalPlace,
                onChanged: _loading
                    ? null
                    : (value) => setState(() => _externalPlace = value),
                title: const Text('La actividad será fuera del local'),
              ),
              if (_externalPlace) ...[
                TextField(
                  controller: _address,
                  enabled: !_loading,
                  decoration: const InputDecoration(labelText: 'Dirección'),
                ),
                const SizedBox(height: 12),
              ],
            ],
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _selectedService == null
                  ? null
                  : (_selectedService!['id'] as num).toInt(),
              decoration: const InputDecoration(labelText: 'Servicio'),
              items: services.map((service) {
                final id = (service['id'] as num).toInt();
                return DropdownMenuItem(
                  value: id,
                  child: Text('${service['nombre']}'),
                );
              }).toList(),
              onChanged: _loading
                  ? null
                  : (id) => setState(() {
                      _selectedService = services.firstWhere(
                        (service) => (service['id'] as num).toInt() == id,
                      );
                    }),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _loading ? null : () => _pickDate(options),
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(dateText),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _time,
              decoration: const InputDecoration(labelText: 'Hora de inicio'),
              items: hours
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
              onChanged: _loading
                  ? null
                  : (value) => setState(() => _time = value),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Cantidad de asistentes',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      onPressed: !_loading && _people > 1
                          ? () => setState(() => _people--)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('$_people'),
                    IconButton(
                      onPressed: !_loading && _people < maxPeople
                          ? () => setState(() => _people++)
                          : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notes,
              enabled: !_loading,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Observaciones',
                alignLabelWithHint: true,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: Colors.red.shade700)),
            ],
            if (_confirmation != null) ...[
              const SizedBox(height: 12),
              Text(
                _confirmation!,
                style: const TextStyle(
                  color: AppColors.deepGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _loading ? null : () => _submit(options),
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check_circle_outline),
              label: const Text('Enviar solicitud de reserva'),
            ),
          ],
        );
      },
    );
  }
}
