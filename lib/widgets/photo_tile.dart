import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Tarjeta de fotografía: imagen limpia con borde fino y datos debajo,
/// sin texto encima de la foto.
class PhotoTile extends StatelessWidget {
  const PhotoTile({
    super.key,
    required this.imagePath,
    required this.title,
    required this.date,
    required this.onTap,
  });

  /// `null` mientras se genera la miniatura.
  final String? imagePath;
  final String title;
  final String date;
  final VoidCallback onTap;

  static const double radius = 12;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final borderRadius = BorderRadius.circular(radius);

    return Semantics(
      button: true,
      label: '$title, $date',
      onTap: onTap,
      excludeSemantics: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHigh,
                    borderRadius: borderRadius,
                  ),
                  foregroundDecoration: BoxDecoration(
                    borderRadius: borderRadius,
                    border: Border.all(
                      color: colors.onSurface.withValues(alpha: 0.08),
                    ),
                  ),
                  child: _buildImage(colors),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      date,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Capa táctil encima, para que la respuesta se vea sobre la foto.
          Material(
            type: MaterialType.transparency,
            child: InkWell(borderRadius: borderRadius, onTap: onTap),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(ColorScheme colors) {
    final path = imagePath;
    if (path == null) return const SizedBox.expand();

    return LayoutBuilder(
      builder: (context, constraints) {
        // Decodifica cerca del tamaño visible para ahorrar memoria.
        final cacheWidth =
            (math.max(constraints.maxWidth, constraints.maxHeight) *
                    MediaQuery.devicePixelRatioOf(context) *
                    1.3)
                .round();

        return Image.file(
          File(path),
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          fit: BoxFit.cover,
          cacheWidth: cacheWidth,
          gaplessPlayback: true,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded) return child;
            return AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              child: child,
            );
          },
          errorBuilder: (context, error, stackTrace) => Center(
            child: Icon(Icons.broken_image_outlined, color: colors.outline),
          ),
        );
      },
    );
  }
}