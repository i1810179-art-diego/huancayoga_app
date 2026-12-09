import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../config/app_config.dart';
import '../utils/app_theme.dart';

/// Vista web integrada conectada directamente a https://huancayoga.dpdns.org.
/// Comparte cookies de sesión entre pestañas para que Turnstile, OAuth,
/// reservas, pedidos y el panel web funcionen de extremo a extremo.
class HuancayogaWebView extends StatefulWidget {
  const HuancayogaWebView({
    required this.path,
    this.onUrlVisited,
    this.showToolbar = true,
    super.key,
  });

  final String path;
  final ValueChanged<String>? onUrlVisited;
  final bool showToolbar;

  static Future<void> clearSessionCookies() async {
    if (kIsWeb) {
      return;
    }
    try {
      await WebViewCookieManager().clearCookies();
    } catch (_) {
      // Ignora si el WebView aún no se inicializó en este dispositivo.
    }
  }

  @override
  State<HuancayogaWebView> createState() => _HuancayogaWebViewState();
}

class _HuancayogaWebViewState extends State<HuancayogaWebView> {
  static const _mobileUserAgent =
      'Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36';

  late final WebViewController _controller;
  int _progress = 0;
  bool _canGoBack = false;
  String? _errorMessage;

  Uri get _initialUri => AppConfig.webUri(widget.path);

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.cream)
      ..setUserAgent(_mobileUserAgent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) {
              setState(() => _progress = progress);
            }
          },
          onPageStarted: (_) {
            if (mounted) {
              setState(() => _errorMessage = null);
            }
          },
          onPageFinished: (url) async {
            final canBack = await _controller.canGoBack();
            if (mounted) {
              setState(() {
                _progress = 100;
                _canGoBack = canBack;
              });
            }
            widget.onUrlVisited?.call(url);
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted) {
              setState(() {
                _errorMessage =
                    'No se pudo cargar Huancayoga. Verifica tu conexión a internet.';
              });
            }
          },
          onNavigationRequest: (request) async {
            final uri = Uri.tryParse(request.url);
            if (uri == null) {
              return NavigationDecision.navigate;
            }
            if (_shouldOpenExternally(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(_initialUri);
  }

  @override
  void didUpdateWidget(covariant HuancayogaWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      _controller.loadRequest(_initialUri);
    }
  }

  bool _shouldOpenExternally(Uri uri) {
    if (uri.scheme == 'tel' ||
        uri.scheme == 'mailto' ||
        uri.scheme == 'whatsapp') {
      return true;
    }
    final host = uri.host.toLowerCase();
    return host == 'wa.me' ||
        host == 'api.whatsapp.com' ||
        host == 'maps.google.com';
  }

  Future<void> _reload() async {
    setState(() {
      _errorMessage = null;
      _progress = 0;
    });
    await _controller.reload();
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.wifi_off_rounded,
                    size: 48,
                    color: AppColors.terracotta,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        if (_progress < 100)
          LinearProgressIndicator(
            value: _progress / 100,
            minHeight: 3,
            color: AppColors.yogaGreen,
            backgroundColor: AppColors.softGreen,
          ),
        if (widget.showToolbar)
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            color: AppColors.beige.withValues(alpha: .7),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Atrás',
                  iconSize: 18,
                  onPressed: _canGoBack ? () => _controller.goBack() : null,
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                ),
                const Icon(
                  Icons.lock_outline,
                  size: 14,
                  color: AppColors.deepGreen,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'huancayoga.dpdns.org${widget.path}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepGreen,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Recargar',
                  iconSize: 18,
                  onPressed: _reload,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
        Expanded(child: WebViewWidget(controller: _controller)),
      ],
    );
  }
}

/// Pantalla completa con AppBar para rutas web independientes (registro, mapa, etc.).
class HuancayogaWebPage extends StatelessWidget {
  const HuancayogaWebPage({
    required this.title,
    required this.path,
    this.onUrlVisited,
    super.key,
  });

  final String title;
  final String path;
  final ValueChanged<String>? onUrlVisited;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: HuancayogaWebView(path: path, onUrlVisited: onUrlVisited),
    );
  }
}
