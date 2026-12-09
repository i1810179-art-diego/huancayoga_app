import 'package:flutter/material.dart';
import '../widgets/huancayoga_webview.dart';

class AdminPedidos extends StatelessWidget {
  const AdminPedidos({super.key});

  @override
  Widget build(BuildContext context) {
    return const HuancayogaWebView(path: '/admin/pedidos');
  }
}
