import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import '../widgets/huancayoga_ui.dart';

class AdminPerfil extends StatefulWidget {
  const AdminPerfil({super.key});

  @override
  State<AdminPerfil> createState() => _AdminPerfilState();
}

class _AdminPerfilState extends State<AdminPerfil> {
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
    final user = ApiSession.instance.user;
    final expiresAt = ApiSession.instance.expiresAt;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Center(
          child: CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.deepGreen,
            child: Icon(Icons.person, size: 58, color: Colors.white),
          ),
        ),
        const SizedBox(height: 15),
        Center(
          child: Text(
            user?.nombre ?? 'Dueña Huancayoga',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.deepGreen,
            ),
          ),
        ),
        Center(
          child: Text(
            user?.usuario != null
                ? '@${user!.usuario} · Rol: ${user.rol}'
                : 'Administrador',
            style: const TextStyle(
              color: AppColors.terracotta,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 24),
        YogaListCard(
          icon: Icons.cloud_done_outlined,
          title: 'Servidor conectado',
          subtitle: AppConfig.apiBaseUrl,
        ),
        YogaListCard(
          icon: Icons.verified_user_outlined,
          title: 'Estado del token Bearer',
          subtitle: ApiSession.instance.isAuthenticated
              ? 'Activo${expiresAt != null ? ' hasta ${expiresAt.hour.toString().padLeft(2, '0')}:${expiresAt.minute.toString().padLeft(2, '0')}' : ''}'
              : 'Sin sesión API activa',
        ),
        const YogaListCard(
          icon: Icons.location_on_outlined,
          title: 'Ubicación',
          subtitle: 'Huancayo, Perú',
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: _logout,
          icon: const Icon(Icons.logout),
          label: const Text('Cerrar sesión'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade700,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}
