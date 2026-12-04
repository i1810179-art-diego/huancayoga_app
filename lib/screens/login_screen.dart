import 'package:flutter/material.dart';
import '../services/api_exception.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _dniController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = AuthService();
  bool _hidePassword = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _dniController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final dni = _dniController.text.trim();
    final password = _passwordController.text;
    if (!RegExp(r'^\d{8}$').hasMatch(dni)) {
      setState(() => _error = 'Ingresa un DNI válido de 8 dígitos.');
      return;
    }
    if (password.isEmpty) {
      setState(() => _error = 'Ingresa tu contraseña.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _auth.login(dni: dni, password: password);
      if (mounted) Navigator.pushReplacementNamed(context, '/cliente');
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted)
        setState(
          () => _error = 'No se pudo iniciar sesión. Intenta nuevamente.',
        );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _form() => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: AppColors.cream.withValues(alpha: .96),
      borderRadius: BorderRadius.circular(24),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 30,
          offset: Offset(0, 12),
        ),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _dniController,
          enabled: !_loading,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          maxLength: 8,
          decoration: const InputDecoration(
            labelText: 'DNI',
            prefixIcon: Icon(Icons.badge_outlined),
            counterText: '',
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _passwordController,
          enabled: !_loading,
          obscureText: _hidePassword,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _login(),
          decoration: InputDecoration(
            labelText: 'Contraseña',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              onPressed: _loading
                  ? null
                  : () => setState(() => _hidePassword = !_hidePassword),
              icon: Icon(
                _hidePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(_error!, style: TextStyle(color: Colors.red.shade800)),
          ),
        ],
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _loading
                ? null
                : () => Navigator.pushNamed(context, '/forgot-password'),
            child: const Text('¿Olvidaste tu contraseña?'),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _loading ? null : _login,
            child: _loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Ingresar'),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _loading
              ? null
              : () => Navigator.pushNamed(context, '/register'),
          child: const Text('¿Aún no tienes cuenta? Regístrate'),
        ),
      ],
    ),
  );

  Widget _heading() => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        'HUANCAYOGA · HUANCAYO',
        style: TextStyle(
          color: AppColors.blush,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
          fontSize: 12,
        ),
      ),
      SizedBox(height: 10),
      Text(
        'Bienvenido\nde nuevo',
        style: TextStyle(
          color: Colors.white,
          fontSize: 42,
          height: 1.05,
          fontWeight: FontWeight.w800,
        ),
      ),
      SizedBox(height: 12),
      Text(
        'Ingresa a tu espacio de bienestar, calma y conexión.',
        style: TextStyle(color: Colors.white70, fontSize: 17, height: 1.5),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/huaytapallana.jpg', fit: BoxFit.cover),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0x55315545), Color(0xE8243B32)],
            ),
          ),
        ),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final desktop = constraints.maxWidth >= 760;
              if (desktop) {
                return Stack(
                  children: [
                    Positioned(
                      top: 16,
                      left: 18,
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                    ),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 980),
                        child: Padding(
                          padding: const EdgeInsets.all(36),
                          child: Row(
                            children: [
                              Expanded(child: _heading()),
                              const SizedBox(width: 64),
                              SizedBox(width: 400, child: _form()),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }
              return SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 44,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                      const SizedBox(height: 90),
                      _heading(),
                      const SizedBox(height: 24),
                      _form(),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}
