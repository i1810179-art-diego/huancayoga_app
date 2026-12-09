import 'package:flutter/material.dart';
import '../widgets/huancayoga_webview.dart';

class AdminClientes extends StatelessWidget {
  const AdminClientes({super.key});

  @override
  Widget build(BuildContext context) {
    return const HuancayogaWebView(path: '/admin/usuarios');
  }
}
