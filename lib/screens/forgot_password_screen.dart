import 'package:flutter/material.dart';
import '../widgets/huancayoga_webview.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recuperar contraseña')),
      body: const HuancayogaWebView(path: '/cliente/recuperar'),
    );
  }
}
