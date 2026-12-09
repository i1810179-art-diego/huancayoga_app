import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import '../widgets/huancayoga_webview.dart';

class ClientePerfil extends StatefulWidget {
  const ClientePerfil({super.key});

  @override
  State<ClientePerfil> createState() => _ClientePerfilState();
}

class _ClientePerfilState extends State<ClientePerfil> {
  Future<void> _logout() async {
    await AuthService().logout();
    await HuancayogaWebView.clearSessionCookies();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Expanded(child: HuancayogaWebView(path: '/cliente/perfil')),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          color: AppColors.cream,
          child: OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar sesión y limpiar cookies'),
          ),
        ),
      ],
    );
  }
}
