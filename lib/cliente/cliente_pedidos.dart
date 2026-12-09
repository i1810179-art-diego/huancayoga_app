import 'package:flutter/material.dart';
import '../widgets/huancayoga_webview.dart';

class ClientePedidos extends StatelessWidget {
  const ClientePedidos({super.key});

  @override
  Widget build(BuildContext context) {
    return const HuancayogaWebView(path: '/cliente/mis-pedidos');
  }
}
