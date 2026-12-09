import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../widgets/huancayoga_webview.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/huancayoga_1.jpg', fit: BoxFit.cover),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x22315545), Color(0xDD243B32), Color(0xFF243B32)],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.self_improvement, color: AppColors.blush),
                    SizedBox(width: 8),
                    Text(
                      'HUANCAYOGA',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                const Text(
                  'Respira. Conecta.\nVuelve a ti.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 38,
                    height: 1.08,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Un espacio de yoga, meditación y bienestar conectado en tiempo real con Huancayoga.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/login'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.blush,
                      foregroundColor: AppColors.deepGreen,
                    ),
                    child: const Text('Ingresar'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pushNamed(context, '/register'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                    ),
                    child: const Text('Crear una cuenta'),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: () =>
                          Navigator.pushReplacementNamed(context, '/cliente'),
                      icon: const Icon(
                        Icons.explore_outlined,
                        color: Colors.white70,
                        size: 18,
                      ),
                      label: const Text(
                        'Explorar sin cuenta',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                    const Text('·', style: TextStyle(color: Colors.white38)),
                    TextButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const HuancayogaWebPage(
                            title: 'Cómo llegar',
                            path: '/como-llegar',
                          ),
                        ),
                      ),
                      icon: const Icon(
                        Icons.location_on_outlined,
                        color: Colors.white70,
                        size: 18,
                      ),
                      label: const Text(
                        'Cómo llegar',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
