import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../widgets/huancayoga_ui.dart';

class ClienteInicio extends StatelessWidget {
  const ClienteInicio({required this.onOpen, super.key});
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.zero,
    children: [
      Stack(
        children: [
          SizedBox(
            height: 230,
            width: double.infinity,
            child: Image.asset(
              'assets/images/huancayoga_1.jpg',
              fit: BoxFit.cover,
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xE8315545)],
                ),
              ),
            ),
          ),
          const Positioned(
            left: 22,
            right: 22,
            bottom: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TU ESPACIO DE BIENESTAR',
                  style: TextStyle(
                    color: AppColors.blush,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    fontSize: 11,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Hola, bienvenida a Huancayoga',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Respira profundo. Este momento es para ti.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(
              '¿Qué deseas hacer hoy?',
              subtitle: 'Todo conectado en tiempo real con Huancayoga.',
            ),
            const SizedBox(height: 18),
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 310,
                mainAxisExtent: 170,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
              ),
              children: [
                FeatureCard(
                  icon: Icons.self_improvement,
                  title: 'Reservar',
                  subtitle: 'Agenda tu próxima sesión',
                  onTap: () => onOpen(1),
                ),
                FeatureCard(
                  icon: Icons.calendar_month,
                  title: 'Mis citas',
                  subtitle: 'Revisa tus próximos encuentros',
                  color: AppColors.beige,
                  onTap: () => onOpen(2),
                ),
                FeatureCard(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Productos',
                  subtitle: 'Bienestar y autocuidado',
                  color: AppColors.blush.withValues(alpha: .55),
                  onTap: () => onOpen(3),
                ),
                FeatureCard(
                  icon: Icons.receipt_long_outlined,
                  title: 'Pedidos',
                  subtitle: 'Consulta tus compras',
                  onTap: () => onOpen(4),
                ),
                FeatureCard(
                  icon: Icons.auto_stories_outlined,
                  title: 'Inspiración',
                  subtitle: 'Consejos y publicaciones',
                  color: AppColors.beige,
                  onTap: () => onOpen(5),
                ),
                FeatureCard(
                  icon: Icons.chat_bubble_outline,
                  title: 'Asistente',
                  subtitle: 'Resuelve tus dudas',
                  color: AppColors.blush.withValues(alpha: .55),
                  onTap: () => onOpen(6),
                ),
                FeatureCard(
                  icon: Icons.location_on_outlined,
                  title: 'Cómo llegar',
                  subtitle: 'Ruta y ubicación en Huancayo',
                  onTap: () => onOpen(8),
                ),
                FeatureCard(
                  icon: Icons.account_circle_outlined,
                  title: 'Mi perfil',
                  subtitle: 'Cuenta y verificación',
                  color: AppColors.beige,
                  onTap: () => onOpen(7),
                ),
              ],
            ),
            const SizedBox(height: 24),
            InkWell(
              onTap: () => Navigator.pushNamed(context, '/login'),
              borderRadius: BorderRadius.circular(22),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.deepGreen, AppColors.yogaGreen],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.spa, color: Colors.white, size: 35),
                    SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Conectado al servicio Huancayoga',
                            style: TextStyle(
                              color: AppColors.blush,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Inicia sesión o cambia de cuenta',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward, color: Colors.white),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
