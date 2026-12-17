import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../utils/app_theme.dart';

class AdminCitas extends StatelessWidget {
  const AdminCitas({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Google Calendar',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.deepGreen,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  size: 44,
                  color: AppColors.deepGreen,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Integración de calendario',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'La sincronización OAuth debe iniciarse desde el servidor autorizado.',
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () async {
                    await launchUrl(
                      Uri.parse(
                        '${AppConfig.webBaseUrl}/admin/integraciones/google-calendar',
                      ),
                      mode: LaunchMode.externalApplication,
                    );
                  },
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Abrir integración'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
