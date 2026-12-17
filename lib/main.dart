import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'cliente/cliente_dashboard.dart';
import 'admin/admin_dashboard.dart';
import 'utils/app_theme.dart';
import 'cliente/cliente_mapa.dart';

void main() {
  runApp(const HuancayogaApp());
}

class HuancayogaApp extends StatelessWidget {
  const HuancayogaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Huancayoga',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/cliente': (context) => const ClienteDashboard(),
        '/admin': (context) => const AdminDashboard(),
        '/como-llegar': (context) => const ClienteMapa(),
      },
    );
  }
}
