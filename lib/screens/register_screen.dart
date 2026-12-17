import 'package:flutter/material.dart';
import '../services/api_exception.dart';
import '../services/auth_service.dart';
import '../services/reniec_service.dart';
import '../services/turnstile_service.dart';
import '../utils/app_theme.dart';
import '../widgets/turnstile_challenge.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _dni = TextEditingController();
  final _nombres = TextEditingController();
  final _paterno = TextEditingController();
  final _materno = TextEditingController();
  final _celular = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmarPassword = TextEditingController();
  final _auth = AuthService();
  late final Future<TurnstileConfiguration> _turnstileConfig;
  bool _loading = false;
  String? _turnstileToken;
  Key _turnstileKey = UniqueKey();
  String? _validacionDni;
  String? _dniValidado;
  String? _message;

  @override
  void initState() {
    super.initState();
    _turnstileConfig = TurnstileService().configuration();
  }

  @override
  void dispose() {
    _dni.dispose();
    _nombres.dispose();
    _paterno.dispose();
    _materno.dispose();
    _celular.dispose();
    _email.dispose();
    _password.dispose();
    _confirmarPassword.dispose();
    super.dispose();
  }

  Future<void> _lookupDni() async {
    final dni = _dni.text.trim();
    if (!RegExp(r'^\d{8}$').hasMatch(dni)) {
      setState(() => _message = 'Ingresa un DNI válido de 8 dígitos.');
      return;
    }
    setState(() {
      _loading = true;
      _message = null;
      _validacionDni = null;
      _dniValidado = null;
      _turnstileToken = null;
      _turnstileKey = UniqueKey();
    });
    try {
      final data = await ReniecService().consultarDni(dni);
      if (!mounted) return;
      setState(() {
        _nombres.text = data.nombres;
        _paterno.text = data.apellidoPaterno;
        _materno.text = data.apellidoMaterno;
        _validacionDni = data.validacionDni;
        _dniValidado = dni;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _message = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _message =
              'No se pudo validar el DNI. Verifica tu conexión e intenta nuevamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _register() async {
    if (_nombres.text.trim().isEmpty ||
        _celular.text.trim().isEmpty ||
        !_email.text.contains('@') ||
        _password.text.length < 6 ||
        _confirmarPassword.text != _password.text ||
        _validacionDni == null ||
        _dniValidado != _dni.text.trim()) {
      setState(
        () => _message =
            'Valida tu DNI y completa tus datos. La contraseña debe tener 6 caracteres como mínimo y ambas contraseñas deben coincidir.',
      );
      return;
    }

    var turnstileSubmitted = false;
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      final security = await _turnstileConfig;
      final token = security.enabled ? _turnstileToken : null;
      if (security.enabled && token == null) {
        throw const ApiException('Completa la verificación de Cloudflare.');
      }
      turnstileSubmitted = security.enabled;

      await _auth.registrarCliente(
        dni: _dni.text,
        validacionDni: _validacionDni!,
        celular: _celular.text,
        correo: _email.text,
        password: _password.text,
        confirmarPassword: _confirmarPassword.text,
        turnstileToken: token,
      );
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/cliente', (_) => false);
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(
          () => _message = error.code == 'VERIFICACION_REQUERIDA'
              ? 'La verificación de Cloudflare venció o no fue válida. Complétala nuevamente.'
              : error.message,
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _message = 'No se pudo crear la cuenta. Intenta nuevamente.',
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

  Widget _turnstileSection() {
    if (_dniValidado == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text('Valida tu DNI para continuar con la verificación.'),
      );
    }
    return FutureBuilder<TurnstileConfiguration>(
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
          url: TurnstileService.challengeUri('register'),
          onToken: (token) {
            if (mounted) setState(() => _turnstileToken = token);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Crea tu cuenta',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepGreen,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Valida tu DNI y completa tus datos personales.',
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _dni,
                            enabled: !_loading,
                            keyboardType: TextInputType.number,
                            maxLength: 8,
                            onChanged: (_) {
                              setState(() {
                                _validacionDni = null;
                                _dniValidado = null;
                                _turnstileToken = null;
                                _turnstileKey = UniqueKey();
                                _nombres.clear();
                                _paterno.clear();
                                _materno.clear();
                              });
                            },
                            decoration: const InputDecoration(
                              labelText: 'DNI',
                              counterText: '',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        FilledButton(
                          onPressed: _loading ? null : _lookupDni,
                          child: _loading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Validar'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nombres,
                      readOnly: true,
                      decoration: const InputDecoration(labelText: 'Nombres'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _paterno,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Apellido paterno',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _materno,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Apellido materno',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _celular,
                      enabled: !_loading,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Celular'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _email,
                      enabled: !_loading,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _password,
                      enabled: !_loading,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Contraseña',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _confirmarPassword,
                      enabled: !_loading,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Confirmar contraseña',
                      ),
                    ),
                    _turnstileSection(),
                    if (_message != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _message!,
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _loading ? null : _register,
                        child: _loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Crear mi cuenta'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
