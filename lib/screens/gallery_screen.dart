import 'package:material_ui/material_ui.dart';

import '../widgets/photo_tile.dart';
import '../widgets/empty_state.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  static const List<Map<String, String>> photos = [
    {
      'image': 'assets/images/sample_1.jpg',
      'title': 'Naturaleza',
      'date': 'Fotografía de ejemplo',
    },
    {
      'image': 'assets/images/sample_2.jpg',
      'title': 'Retrato',
      'date': 'Fotografía de ejemplo',
    },
    {
      'image': 'assets/images/sample_3.jpg',
      'title': 'Ciudad',
      'date': 'Fotografía de ejemplo',
    },
  ];

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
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
              _showMessage(context, 'Ajustes disponibles próximamente');
            },
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: photos.isEmpty
          ? EmptyState(
              icon: Icons.photo_library_outlined,
              title: 'Tu galería está vacía',
              description:
                  'Agrega tu primera fotografía y comienza a editarla.',
              buttonText: 'Agregar fotografía',
              onPressed: () {
                _showMessage(context, 'Seleccionar imagen próximamente');
              },
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tus recuerdos',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${photos.length} fotografías',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: GridView.builder(
                      itemCount: photos.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.78,
                          ),
                      itemBuilder: (context, index) {
                        final photo = photos[index];

                        return PhotoTile(
                          imagePath: photo['image']!,
                          title: photo['title']!,
                          date: photo['date']!,
                          onTap: () {
                            _showMessage(
                              context,
                              'Detalle de ${photo['title']} próximamente',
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
          _showMessage(context, 'Seleccionar imagen próximamente');
        },
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: const Text('Agregar foto'),
      ),
    );
  }
}
