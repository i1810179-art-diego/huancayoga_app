import 'package:flutter/material.dart';
import '../widgets/huancayoga_webview.dart';

class AdminReportes extends StatelessWidget {
  const AdminReportes({super.key});

  @override
  Widget build(BuildContext context) {
    return const HuancayogaWebView(path: '/admin/dashboard');
  }
}
