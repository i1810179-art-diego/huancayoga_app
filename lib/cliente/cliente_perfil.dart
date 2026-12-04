import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import '../widgets/huancayoga_ui.dart';

class ClientePerfil extends StatefulWidget {
  const ClientePerfil({super.key});
  @override
  State<ClientePerfil> createState() => _ClientePerfilState();
}

class _ClientePerfilState extends State<ClientePerfil> {
  final _auth = AuthService();
  late Future<Map<String, dynamic>> _future;
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    _future = _auth.profile();
  }

  Future<void> _logout() async {
    setState(() => _loggingOut = true);
    await _auth.logout();
    if (mounted)
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: _future,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting)
        return const Center(child: CircularProgressIndicator());
      if (snapshot.hasError)
        return Center(child: Text(snapshot.error.toString()));
      final profile = snapshot.data!;
      final fullName = [
        profile['nombres'],
        profile['apellido_paterno'],
        profile['apellido_materno'],
      ].where((value) => value != null && '$value'.trim().isNotEmpty).join(' ');
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: AppColors.softGreen,
                shape: BoxShape.circle,
              ),
              child: const CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.deepGreen,
                child: Icon(
                  Icons.person_outline,
                  size: 52,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              fullName.isEmpty ? 'Cliente Huancayoga' : fullName,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                color: AppColors.deepGreen,
              ),
            ),
          ),
          Center(
            child: Text(
              '${profile['correo'] ?? ''}',
              style: const TextStyle(
                color: AppColors.terracotta,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 28),
          const SectionTitle('Mi información'),
          const SizedBox(height: 14),
          YogaListCard(
            icon: Icons.badge_outlined,
            title: 'DNI',
            subtitle: '${profile['dni']}',
          ),
          YogaListCard(
            icon: Icons.phone_outlined,
            title: 'Teléfono',
            subtitle: '${profile['celular'] ?? 'No registrado'}',
          ),
          const YogaListCard(
            icon: Icons.location_on_outlined,
            title: 'Ubicación',
            subtitle: 'Huancayo, Perú',
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _loggingOut ? null : _logout,
              icon: _loggingOut
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout),
              label: const Text('Cerrar sesión'),
            ),
          ),
        ],
      );
    },
  );
}
