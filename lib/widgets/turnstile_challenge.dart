import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class TurnstileChallenge extends StatelessWidget {
  const TurnstileChallenge({
    required this.url,
    required this.onToken,
    super.key,
  });

  final Uri url;
  final ValueChanged<String?> onToken;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'La verificación Turnstile está disponible en la aplicación móvil. '
          'Para entrar desde el navegador, usa el acceso web de Huancayoga.',
          textAlign: TextAlign.center,
        ),
      );
    }
    return _TurnstileWebView(url: url, onToken: onToken);
  }
}

class _TurnstileWebView extends StatefulWidget {
  const _TurnstileWebView({required this.url, required this.onToken});

  final Uri url;
  final ValueChanged<String?> onToken;

  @override
  State<_TurnstileWebView> createState() => _TurnstileWebViewState();
}

class _TurnstileWebViewState extends State<_TurnstileWebView> {
  WebViewController? _controller;
  bool _verified = false;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final controller = WebViewController();
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.addJavaScriptChannel(
        'turnstileBridge',
        onMessageReceived: _handleMessage,
      );
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (navigation) {
            if (!navigation.isMainFrame) return NavigationDecision.navigate;
            final target = Uri.tryParse(navigation.url);
            final sameOrigin =
                target != null &&
                target.scheme == widget.url.scheme &&
                target.host == widget.url.host &&
                target.port == widget.url.port &&
                target.path == widget.url.path;
            return sameOrigin
                ? NavigationDecision.navigate
                : NavigationDecision.prevent;
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted) {
              setState(() {
                _loading = false;
                _error = 'No se pudo cargar el reto de seguridad.';
              });
              widget.onToken(null);
            }
          },
        ),
      );
      if (!mounted) return;
      setState(() => _controller = controller);
      await controller.loadRequest(widget.url);
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'No se pudo iniciar la verificación de seguridad.';
        });
        widget.onToken(null);
      }
    }
  }

  void _handleMessage(JavaScriptMessage message) {
    if (!mounted) return;
    try {
      final result = jsonDecode(message.message);
      if (result is! Map) {
        throw const FormatException('Respuesta Turnstile inválida.');
      }
      switch (result['type']) {
        case 'token':
          final token = result['token'];
          if (token is! String || token.isEmpty || token.length > 2048) {
            throw const FormatException('El token Turnstile no es válido.');
          }
          setState(() {
            _verified = true;
            _error = null;
          });
          widget.onToken(token);
          break;
        case 'expired':
          setState(() {
            _verified = false;
            _error = 'La verificación venció. Inténtalo nuevamente.';
          });
          widget.onToken(null);
          break;
        case 'error':
          setState(() {
            _verified = false;
            _error = 'Cloudflare no pudo completar la verificación.';
          });
          widget.onToken(null);
          break;
        default:
          throw const FormatException('Respuesta Turnstile desconocida.');
      }
    } on FormatException catch (error) {
      setState(() {
        _verified = false;
        _error = error.message;
      });
      widget.onToken(null);
    }
  }

  Future<void> _retry() async {
    final controller = _controller;
    if (controller == null) return;
    setState(() {
      _loading = false;
      _verified = false;
      _error = null;
    });
    widget.onToken(null);
    try {
      await controller.runJavaScript('window.resetTurnstile()');
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error =
              'No se pudo reiniciar Turnstile. Vuelve a abrir la pantalla.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 92,
          child: controller == null
              ? const Center(child: CircularProgressIndicator())
              : Stack(
                  children: [
                    WebViewWidget(controller: controller),
                    if (_loading)
                      const ColoredBox(
                        color: Colors.white,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
        ),
        if (_verified)
          const Text(
            'Verificación completada.',
            style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
          ),
        if (_error != null)
          Row(
            children: [
              Expanded(
                child: Text(
                  _error!,
                  style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                ),
              ),
              TextButton(
                onPressed: _loading ? null : _retry,
                child: const Text('Reintentar'),
              ),
            ],
          ),
      ],
    );
  }
}
