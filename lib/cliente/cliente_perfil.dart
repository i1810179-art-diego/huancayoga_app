import 'package:flutter/material.dart';
import '../services/api_exception.dart';
import '../services/auth_service.dart';
import '../services/cliente_service.dart';
import '../utils/app_theme.dart';

class ClientePerfil extends StatefulWidget {
  const ClientePerfil({super.key});

  @override
  State<ClientePerfil> createState() => _ClientePerfilState();
}

class _ClientePerfilState extends State<ClientePerfil> {
  late Future<Map<String, dynamic>> _profile;

  @override
  void initState() {
    super.initState();
    _profile = ClienteService().perfil();
  }

  Future<void> _logout() async {
    final revoked = await AuthService().logout();
    if (mounted) {
      if (!revoked) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo revocar la sesión en el servidor. Vuelve a iniciar sesión cuando tengas conexión.',
            ),
          ),
        );
      }
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _profile,
      builder: (context, snapshot) {
        return Column(
          children: [
            Expanded(
              child: snapshot.connectionState == ConnectionState.waiting
                  ? const Center(child: CircularProgressIndicator())
                  : snapshot.hasError
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          snapshot.error is ApiException
                              ? (snapshot.error as ApiException).message
                              : 'No se pudo cargar tu perfil.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : _profileDetails(snapshot.data!),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              color: AppColors.cream,
              child: OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: const Text('Cerrar sesión'),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _profileDetails(Map<String, dynamic> profile) {
    final name = [
      profile['nombres'],
      profile['apellido_paterno'],
      profile['apellido_materno'],
    ].whereType<String>().where((part) => part.isNotEmpty).join(' ');

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Center(
          child: CircleAvatar(
            radius: 44,
            backgroundColor: AppColors.softGreen,
            child: Icon(
              Icons.person_outline,
              size: 48,
              color: AppColors.deepGreen,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            name.isEmpty ? 'Mi perfil' : name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.deepGreen,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Column(
            children: [
              _ProfileRow(
                icon: Icons.badge_outlined,
                title: 'DNI',
                value: '${profile['dni'] ?? 'No registrado'}',
              ),
              const Divider(height: 1),
              _ProfileRow(
                icon: Icons.email_outlined,
                title: 'Correo electrónico',
                value: '${profile['correo'] ?? 'No registrado'}',
              ),
              const Divider(height: 1),
              _ProfileRow(
                icon: Icons.phone_outlined,
                title: 'Celular',
                value: '${profile['celular'] ?? 'No registrado'}',
              ),
              const Divider(height: 1),
              _ProfileRow(
                icon: Icons.verified_user_outlined,
                title: 'Estado del correo',
                value: profile['correo_verificado_at'] == null
                    ? 'Pendiente de verificación'
                    : 'Verificado',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) =>
      ListTile(leading: Icon(icon), title: Text(title), subtitle: Text(value));
}
