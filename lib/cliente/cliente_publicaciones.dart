import 'package:flutter/material.dart';
import '../models/publicacion.dart';
import '../services/publicacion_service.dart';
import '../utils/app_theme.dart';
import '../widgets/huancayoga_ui.dart';

class ClientePublicaciones extends StatefulWidget {
  const ClientePublicaciones({super.key});
  @override
  State<ClientePublicaciones> createState() => _ClientePublicacionesState();
}

class _ClientePublicacionesState extends State<ClientePublicaciones> {
  final _service = PublicacionService();
  late Future<List<Publicacion>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.listarPublicas();
  }

  Future<void> _reload() async {
    final future = _service.listarPublicas();
    setState(() => _future = future);
    await future;
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _reload,
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SectionTitle(
          'Inspiración Huancayoga',
          subtitle: 'Publicaciones compartidas en tiempo real desde el sitio web.',
        ),
        const SizedBox(height: 20),
        FutureBuilder<List<Publicacion>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(),
                ),
              );
            }
            if (snapshot.hasError) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _reload,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              );
            }
            final posts = snapshot.data ?? const [];
            if (posts.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Text('Aún no hay publicaciones disponibles.'),
                ),
              );
            }
            return Column(
              children: posts.map((post) {
                final image = post.imageUrl;
                return Card(
                  margin: const EdgeInsets.only(bottom: 18),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (image != null)
                        Image.network(
                          image,
                          height: 195,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.softGreen,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                post.tipo.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.deepGreen,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              post.titulo,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.deepGreen,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              post.contenido,
                              style: const TextStyle(height: 1.5),
                            ),
                            if (post.fechaPublicacion != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                post.fechaPublicacion!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.ink.withValues(alpha: .55),
                                ),
                              ),
                            ],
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
    ),
  );
}
