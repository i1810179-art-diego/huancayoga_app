import 'package:flutter/material.dart';
import '../widgets/huancayoga_webview.dart';

class AdminReservas extends StatelessWidget {
  const AdminReservas({super.key});

  @override
  Widget build(BuildContext context) {
    return const HuancayogaWebView(path: '/admin/reservas');
  }
}
