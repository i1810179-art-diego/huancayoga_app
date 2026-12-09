import 'package:flutter/material.dart';
import '../widgets/huancayoga_webview.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _navigated = false;

  void _onUrlVisited(String url) {
    if (_navigated || !mounted) {
      return;
    }
    final uri = Uri.tryParse(url);
    if (uri == null) {
      return;
    }
    if (uri.path.startsWith('/cliente/dashboard')) {
      _navigated = true;
      Navigator.pushNamedAndRemoveUntil(context, '/cliente', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: HuancayogaWebView(
        path: '/cliente/registro',
        onUrlVisited: _onUrlVisited,
      ),
    );
  }
}
