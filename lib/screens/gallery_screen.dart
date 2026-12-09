
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/photo_provider.dart';
import '../widgets/photo_tile.dart';
import '../widgets/empty_state.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final photoProvider = context.watch<PhotoProvider>();
    final photos = photoProvider.photos;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mi Galería',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () {
              context.go('/ajustes');
            },
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Ajustes',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: photoProvider.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : photos.isEmpty
              ? EmptyState(
                  icon: Icons.photo_library_outlined,
                  title: 'Tu galería está vacía',
                  description:
                      'Agrega tu primera fotografía y comienza a editarla.',
                  buttonText: 'Agregar fotografía',
                  onPressed: () {
                    context.push('/seleccionar');
                  },
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tus recuerdos',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${photos.length} fotografías',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final crossAxisCount =
                                constraints.maxWidth >= 600 ? 4 : 2;

                            return GridView.builder(
                              itemCount: photos.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.78,
                              ),
                              itemBuilder: (context, index) {
                                final photo = photos[index];

                                return PhotoTile(
                                  imagePath: photo.imagePath,
                                  title: photo.name,
                                  date: 'Agregada: '
                                      '${photo.createdAt.day}/'
                                      '${photo.createdAt.month}/'
                                      '${photo.createdAt.year}',
                                  onTap: () {
                                    context.push('/foto/${photo.id}');
                                  },
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push('/seleccionar');
        },
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: const Text('Agregar foto'),
      ),
    );
  }
}
