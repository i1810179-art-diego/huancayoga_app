import 'package:flutter/material.dart';
import '../services/publicacion_service.dart';
import '../utils/app_theme.dart';
import '../widgets/huancayoga_ui.dart';

class ClientePublicaciones extends StatefulWidget {
  const ClientePublicaciones({super.key});
  @override
  State<ClientePublicaciones> createState() => _ClientePublicacionesState();
}

class _ClientePublicacionesState extends State<ClientePublicaciones> {
  late Future<List<Map<String, dynamic>>> _future;
  @override
  void initState() {
    super.initState();
    _future = PublicacionService().listar();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const SectionTitle(
        'Inspiración Huancayoga',
        subtitle: 'Publicaciones compartidas desde el sistema web.',
      ),
      const SizedBox(height: 20),
      FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return Center(child: Text(snapshot.error.toString()));
          return Column(
            children: (snapshot.data ?? const []).map((post) {
              final image = post['imagen_url'] as String?;
              return Card(
                margin: const EdgeInsets.only(bottom: 18),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (image != null)
                      Image.network(
                        image,
                        height: 190,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${post['titulo']}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.deepGreen,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${post['contenido']}',
                            style: const TextStyle(height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    ],
  );
}
