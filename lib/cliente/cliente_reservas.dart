import 'package:flutter/material.dart';
import '../widgets/huancayoga_webview.dart';

class ClienteReservas extends StatelessWidget {
  const ClienteReservas({super.key});

  @override
  Widget build(BuildContext context) {
    return const HuancayogaWebView(path: '/reservar');
  }
}
