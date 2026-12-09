import 'package:flutter/material.dart';
import '../services/api_exception.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import '../widgets/huancayoga_webview.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usuarioController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = AuthService();

  bool _isAdminMode = false;
  bool _hidePassword = true;
  bool _loading = false;
  bool _navigatedFromWeb = false;
  String? _error;

  @override
  void dispose() {
    _usuarioController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loginAdmin() async {
    final usuario = _usuarioController.text.trim();
    final password = _passwordController.text;
    if (usuario.isEmpty) {
      setState(() => _error = 'Ingresa tu usuario administrador.');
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
      await _auth.login(usuario: usuario, password: password);
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/admin', (_) => false);
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo iniciar sesión. Intenta nuevamente.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _handleWebUrl(String url) {
    if (_navigatedFromWeb || !mounted) {
      return;
    }
    final uri = Uri.tryParse(url);
    if (uri == null) {
      return;
    }
    if (uri.path.startsWith('/cliente/dashboard') ||
        uri.path == '/reservar' ||
        uri.path == '/productos') {
      _navigatedFromWeb = true;
      Navigator.pushNamedAndRemoveUntil(context, '/cliente', (_) => false);
    } else if (uri.path.startsWith('/admin/dashboard')) {
      _navigatedFromWeb = true;
      Navigator.pushNamedAndRemoveUntil(context, '/admin', (_) => false);
    }
  }

  Widget _modeSelector() => Container(
    margin: const EdgeInsets.fromLTRB(16, 12, 16, 10),
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: AppColors.beige,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Expanded(
          child: _ModeTab(
            label: 'Cliente (DNI / Google)',
            icon: Icons.self_improvement,
            selected: !_isAdminMode,
            onTap: () => setState(() => _isAdminMode = false),
          ),
        ),
        Expanded(
          child: _ModeTab(
            label: 'Dueña / Admin',
            icon: Icons.admin_panel_settings_outlined,
            selected: _isAdminMode,
            onTap: () => setState(() => _isAdminMode = true),
          ),
        ),
      ],
    ),
  );

  Widget _adminForm() => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.softGreen,
                    child: Icon(
                      Icons.admin_panel_settings,
                      color: AppColors.deepGreen,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Acceso administrativo',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.deepGreen,
                          ),
                        ),
                        Text(
                          'Conectado vía API REST /api/v1/auth/login',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.yogaGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _usuarioController,
                enabled: !_loading,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Usuario administrador',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _passwordController,
                enabled: !_loading,
                obscureText: _hidePassword,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _loginAdmin(),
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
                  child: Text(
                    _error!,
                    style: TextStyle(color: Colors.red.shade800),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _loginAdmin,
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Ingresar al panel'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ingresar a Huancayoga'),
        actions: [
          if (!_isAdminMode)
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              child: const Text(
                'Registrarme',
                style: TextStyle(
                  color: AppColors.blush,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          _modeSelector(),
          Expanded(
            child: _isAdminMode
                ? _adminForm()
                : HuancayogaWebView(
                    path: '/cliente/login',
                    onUrlVisited: _handleWebUrl,
                  ),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.deepGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : AppColors.deepGreen,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.deepGreen,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
