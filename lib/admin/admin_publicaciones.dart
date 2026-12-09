import 'package:flutter/material.dart';
import '../models/publicacion.dart';
import '../services/api_exception.dart';
import '../services/publicacion_service.dart';
import '../utils/app_theme.dart';

class AdminPublicaciones extends StatefulWidget {
  const AdminPublicaciones({super.key});

  @override
  State<AdminPublicaciones> createState() => _AdminPublicacionesState();
}

class _AdminPublicacionesState extends State<AdminPublicaciones> {
  final _service = PublicacionService();
  late Future<PublicacionListado> _future;
  String? _estadoFiltro;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<PublicacionListado> _load() =>
      _service.listar(perPage: 100, estado: _estadoFiltro);

  Future<void> _reload() async {
    final future = _load();
    setState(() => _future = future);
    await future;
  }

  Future<void> _openForm([Publicacion? existing]) async {
    final tituloCtrl = TextEditingController(text: existing?.titulo ?? '');
    final contenidoCtrl = TextEditingController(
      text: existing?.contenido ?? '',
    );
    final imgCtrl = TextEditingController(text: existing?.imagen ?? '');
    var tipo = Publicacion.tiposPermitidos.contains(existing?.tipo)
        ? existing!.tipo
        : 'noticia';
    var estado = existing?.estado ?? 'activo';
    String? formError;
    var saving = false;

    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? 'Nueva publicación' : 'Editar publicación',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: tituloCtrl,
                  maxLength: 150,
                  decoration: const InputDecoration(labelText: 'Título *'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: tipo,
                  decoration: const InputDecoration(labelText: 'Tipo *'),
                  items: Publicacion.tiposPermitidos
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => tipo = value);
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: contenidoCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Contenido *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: imgCtrl,
                  maxLength: 255,
                  decoration: const InputDecoration(
                    labelText: 'Imagen (URL Pexels o archivo)',
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: estado,
                  decoration: const InputDecoration(labelText: 'Estado'),
                  items: const [
                    DropdownMenuItem(value: 'activo', child: Text('Activo')),
                    DropdownMenuItem(
                      value: 'inactivo',
                      child: Text('Inactivo'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => estado = value);
                    }
                  },
                ),
                if (formError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    formError!,
                    style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      final titulo = tituloCtrl.text.trim();
                      final contenido = contenidoCtrl.text.trim();
                      if (titulo.isEmpty || contenido.isEmpty) {
                        setDialogState(
                          () => formError =
                              'Título y contenido son obligatorios.',
                        );
                        return;
                      }
                      setDialogState(() {
                        saving = true;
                        formError = null;
                      });
                      try {
                        if (existing == null) {
                          await _service.crear(
                            titulo: titulo,
                            contenido: contenido,
                            tipo: tipo,
                            imagen: imgCtrl.text,
                            estado: estado,
                          );
                        } else {
                          await _service.actualizar(
                            existing.id,
                            titulo: titulo,
                            contenido: contenido,
                            tipo: tipo,
                            imagen: imgCtrl.text,
                            estado: estado,
                          );
                        }
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, true);
                        }
                      } on ApiException catch (e) {
                        setDialogState(() {
                          saving = false;
                          formError = e.toString();
                        });
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    tituloCtrl.dispose();
    contenidoCtrl.dispose();
    imgCtrl.dispose();

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Publicación creada correctamente.'
                : 'Publicación actualizada correctamente.',
          ),
        ),
      );
      _reload();
    }
  }

  Future<void> _toggleEstado(Publicacion post) async {
    final isActivating = !post.isActive;
    try {
      if (isActivating) {
        await _service.activar(post.id);
      } else {
        await _service.desactivar(post.id);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isActivating
                  ? 'Publicación reactivada.'
                  : 'Publicación desactivada.',
            ),
          ),
        );
        _reload();
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final option in <(String?, String)>[
                      (null, 'Todas'),
                      ('activo', 'Activas'),
                      ('inactivo', 'Inactivas'),
                    ])
                      ChoiceChip(
                        label: Text(option.$2),
                        selected: _estadoFiltro == option.$1,
                        onSelected: (_) {
                          setState(() => _estadoFiltro = option.$1);
                          _reload();
                        },
                      ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: () => _openForm(),
                icon: const Icon(Icons.add),
                label: const Text('Nueva'),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _reload,
            child: FutureBuilder<PublicacionListado>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _reload,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  );
                }
                final posts = snapshot.data?.items ?? const [];
                if (posts.isEmpty) {
                  return ListView(
                    padding: const EdgeInsets.all(40),
                    children: const [
                      Center(
                        child: Text('No hay publicaciones para mostrar.'),
                      ),
                    ],
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(14),
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.softGreen,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.article,
                            color: AppColors.deepGreen,
                          ),
                        ),
                        title: Text(
                          post.titulo,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.deepGreen,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${post.tipo} · Estado: ${post.estado}\n${post.contenido}',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Editar',
                              onPressed: () => _openForm(post),
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: AppColors.terracotta,
                              ),
                            ),
                            IconButton(
                              tooltip: post.isActive ? 'Desactivar' : 'Activar',
                              onPressed: () => _toggleEstado(post),
                              icon: Icon(
                                post.isActive
                                    ? Icons.visibility_off_outlined
                                    : Icons.restore_outlined,
                                color: post.isActive
                                    ? Colors.red.shade700
                                    : AppColors.deepGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
