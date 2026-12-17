import 'package:flutter/material.dart';
import '../services/api_exception.dart';
import '../services/auth_service.dart';
import '../services/turnstile_service.dart';
import '../utils/app_theme.dart';
import '../widgets/turnstile_challenge.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _identificadorController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = AuthService();
  late final Future<TurnstileConfiguration> _turnstileConfig;

  bool _isAdminMode = false;
  bool _hidePassword = true;
  bool _loading = false;
  String? _turnstileToken;
  Key _turnstileKey = UniqueKey();
  String? _error;

  @override
  void initState() {
    super.initState();
    _turnstileConfig = TurnstileService().configuration();
  }

  @override
  void dispose() {
    _identificadorController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final identifier = _identificadorController.text.trim();
    final password = _passwordController.text;
    if (identifier.isEmpty) {
      setState(() => _error = 'Ingresa tu DNI o usuario.');
      return;
    }
    if (password.isEmpty) {
      setState(() => _error = 'Ingresa tu contraseña.');
      return;
    }

    var turnstileSubmitted = false;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final security = await _turnstileConfig;
      final token = security.enabled ? _turnstileToken : null;
      if (security.enabled && token == null) {
        throw const ApiException('Completa la verificación de Cloudflare.');
      }
      turnstileSubmitted = security.enabled;

      if (_isAdminMode) {
        await _auth.login(
          usuario: identifier,
          password: password,
          turnstileToken: token,
        );
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(context, '/admin', (_) => false);
        }
        return;
      }

      if (!RegExp(r'^\d{8}$').hasMatch(identifier)) {
        throw const ApiException(
          'El acceso de cliente utiliza un DNI de 8 dígitos.',
        );
      }
      await _auth.loginCliente(
        dni: identifier,
        password: password,
        turnstileToken: token,
      );
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/cliente', (_) => false);
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(
          () => _error = error.code == 'VERIFICACION_REQUERIDA'
              ? 'La verificación de Cloudflare venció o no fue válida. Complétala nuevamente.'
              : error.message,
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'No se pudo validar el acceso. Revisa tu conexión e intenta nuevamente.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          if (turnstileSubmitted) {
            _turnstileToken = null;
            _turnstileKey = UniqueKey();
          }
        });
      }
    }
  }

  Widget _turnstileSection() => FutureBuilder<TurnstileConfiguration>(
    future: _turnstileConfig,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (snapshot.hasError) {
        final message = snapshot.error is ApiException
            ? (snapshot.error as ApiException).message
            : 'No se pudo cargar la verificación de seguridad.';
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(message, style: TextStyle(color: Colors.red.shade700)),
        );
      }
      if (snapshot.data?.enabled != true) return const SizedBox.shrink();
      return TurnstileChallenge(
        key: _turnstileKey,
        url: TurnstileService.challengeUri(
          _isAdminMode ? 'admin-login' : 'login',
        ),
        onToken: (token) {
          if (mounted) setState(() => _turnstileToken = token);
        },
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ingresar a Huancayoga')),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.beige,
              borderRadius: BorderRadius.circular(14),
            ),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Cliente'),
                  icon: Icon(Icons.self_improvement),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('Administradora'),
                  icon: Icon(Icons.admin_panel_settings_outlined),
                ),
              ],
              selected: {_isAdminMode},
              onSelectionChanged: (values) {
                setState(() {
                  _isAdminMode = values.first;
                  _error = null;
                  _turnstileToken = null;
                  _turnstileKey = UniqueKey();
                });
              },
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: AppColors.softGreen,
                                child: Icon(
                                  Icons.lock_outline,
                                  color: AppColors.deepGreen,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _isAdminMode
                                      ? 'Acceso administrativo'
                                      : 'Acceso de cliente',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.deepGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          TextField(
                            controller: _identificadorController,
                            enabled: !_loading,
                            textInputAction: TextInputAction.next,
                            keyboardType: _isAdminMode
                                ? TextInputType.text
                                : TextInputType.number,
                            decoration: InputDecoration(
                              labelText: _isAdminMode
                                  ? 'Usuario administrador'
                                  : 'DNI',
                              prefixIcon: const Icon(Icons.person_outline),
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
                                    : () => setState(
                                        () => _hidePassword = !_hidePassword,
                                      ),
                                icon: Icon(
                                  _hidePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                          ),
                          _turnstileSection(),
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
                            child: FilledButton(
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
                          if (!_isAdminMode) ...[
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: () => Navigator.pushNamed(
                                context,
                                '/forgot-password',
                              ),
                              child: const Text('¿Olvidaste tu contraseña?'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  Navigator.pushNamed(context, '/register'),
                              child: const Text('Crear una cuenta'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
