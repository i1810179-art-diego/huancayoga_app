import 'package:flutter/material.dart';
import '../widgets/huancayoga_webview.dart';

class ClienteProductos extends StatelessWidget {
  const ClienteProductos({super.key});

  @override
  Widget build(BuildContext context) {
    return const HuancayogaWebView(path: '/productos');
  }
}
