import 'package:flutter/material.dart';
import '../widgets/huancayoga_webview.dart';

class ClienteCitas extends StatelessWidget {
  const ClienteCitas({super.key});

  @override
  Widget build(BuildContext context) {
    return const HuancayogaWebView(path: '/cliente/mis-citas');
  }
}
