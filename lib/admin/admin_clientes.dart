import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import '../services/api_exception.dart';
import '../utils/app_theme.dart';

class AdminClientes extends StatefulWidget {
  const AdminClientes({super.key});

  @override
  State<AdminClientes> createState() => _AdminClientesState();
}

class _AdminClientesState extends State<AdminClientes> {
  final _service = AdminService();
  final _searchController = TextEditingController();
  late Future<List<Map<String, dynamic>>> _clients;
  String? _status;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _clients = _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _load() =>
      _service.clientes(query: _query, estado: _status);

  Future<void> _search() async {
    _query = _searchController.text.trim();
    final request = _load();
    setState(() => _clients = request);
    await request;
  }

  Future<void> _reload() async {
    final request = _load();
    setState(() => _clients = request);
    await request;
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                labelText: 'Buscar por nombre, DNI, correo o celular',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: _search,
                  icon: const Icon(Icons.arrow_forward),
                ),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String?>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Estado de cuenta'),
              items: const [
                DropdownMenuItem<String?>(value: null, child: Text('Todos')),
                DropdownMenuItem(value: 'activo', child: Text('Activos')),
                DropdownMenuItem(value: 'inactivo', child: Text('Inactivos')),
              ],
              onChanged: (value) {
                setState(() => _status = value);
                _reload();
              },
            ),
          ],
        ),
      ),
      Expanded(
        child: RefreshIndicator(
          onRefresh: _reload,
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _clients,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(
                      snapshot.error is ApiException
                          ? (snapshot.error as ApiException).message
                          : 'No se pudieron cargar los clientes.',
                      textAlign: TextAlign.center,
                    ),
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
              final clients = snapshot.data ?? const [];
              if (clients.isEmpty) {
                return ListView(
                  padding: const EdgeInsets.all(24),
                  children: const [
                    Text(
                      'No hay clientes que coincidan con la búsqueda.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                itemCount: clients.length,
                itemBuilder: (context, index) =>
                    _ClientCard(client: clients[index]),
              );
            },
          ),
        ),
      ),
    ],
  );
}

class _ClientCard extends StatelessWidget {
  const _ClientCard({required this.client});

  final Map<String, dynamic> client;

  @override
  Widget build(BuildContext context) {
    final name = [
      client['nombres'],
      client['apellido_paterno'],
      client['apellido_materno'],
    ].whereType<String>().where((part) => part.isNotEmpty).join(' ');
    final spent = (client['total_gastado'] as num?)?.toDouble() ?? 0;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: AppColors.softGreen,
          child: Icon(Icons.person_outline, color: AppColors.deepGreen),
        ),
        title: Text(
          name.isEmpty ? 'Cliente ${client['id']}' : name,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          'DNI ${client['dni'] ?? '—'} · ${client['correo'] ?? 'Sin correo'}\n'
          '${client['celular'] ?? 'Sin celular'} · '
          '${client['total_reservas'] ?? 0} reservas · '
          '${client['total_pedidos'] ?? 0} pedidos · '
          'S/ ${spent.toStringAsFixed(2)}',
        ),
        isThreeLine: true,
        trailing: Text(
          '${client['estado'] ?? ''}',
          style: const TextStyle(
            color: AppColors.deepGreen,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
