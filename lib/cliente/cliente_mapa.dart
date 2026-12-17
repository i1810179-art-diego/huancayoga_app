import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/app_theme.dart';

class ClienteMapa extends StatelessWidget {
  const ClienteMapa({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cómo llegar')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 280,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.softGreen, AppColors.beige],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.spa, size: 88, color: AppColors.yogaGreen),
                Positioned(
                  bottom: 38,
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Text(
                        'Huancayoga · Huancayo',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: const ListTile(
              leading: Icon(Icons.location_on_outlined,
                  color: AppColors.terracotta),
              title: Text('Huancayo, Junín'),
              subtitle: Text('Perú'),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () async {
              final uri = Uri.parse(
                'https://maps.google.com/?q=Huancayoga,Huancayo,Peru',
              );
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            },
            icon: const Icon(Icons.directions_outlined),
            label: const Text('Abrir en Google Maps'),
          ),
        ],
      ),
    );
  }
}
