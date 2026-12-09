import 'package:flutter/material.dart';
import '../widgets/huancayoga_webview.dart';

class AdminCitas extends StatelessWidget {
  const AdminCitas({super.key});

  @override
  Widget build(BuildContext context) {
    return const HuancayogaWebView(path: '/admin/integraciones/google-calendar');
  }
}
