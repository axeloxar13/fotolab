import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/photo_provider.dart';
import '../services/thumbnail_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/photo_tile.dart';

/// Datos mínimos que la pantalla necesita de cada foto.
/// Desacopla la UI del modelo concreto del provider.
typedef _Item = ({
  String id,
  String name,
  String imagePath,
  DateTime createdAt,
});

enum _Sort {
  recent('Más recientes'),
  oldest('Más antiguas'),
  alphabetical('Nombre (A–Z)');

  const _Sort(this.label);

  final String label;
}

abstract final class _Layout {
  static const double maxContentWidth = 1100;
  static const double gutter = 20;
  static const double radius = PhotoTile.radius;
  static const double featuredHeight = 280;
  static const double fabClearance = 104;

  static const grid = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 220,
    crossAxisSpacing: 12,
    mainAxisSpacing: 20,
    childAspectRatio: 0.8,
  );
}

abstract final class _Dates {
  static const _months = [
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', //
    'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
  ];

  static String short(DateTime d) =>
      '${d.day} ${_months[d.month - 1].substring(0, 3)} ${d.year}';

  static String monthTitle(DateTime d) {
    final month = _months[d.month - 1];
    return '${month[0].toUpperCase()}${month.substring(1)} ${d.year}';
  }
}

/// Búsqueda sin distinguir mayúsculas ni acentos.
String _normalize(String value) {
  const accents = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u'};
  return value
      .trim()
      .toLowerCase()
      .replaceAllMapped(RegExp('[áéíóúü]'), (m) => accents[m[0]]!);
}

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final _searchController = TextEditingController();
  final _fabExtended = ValueNotifier<bool>(true);

  _Sort _sort = _Sort.recent;
  String _query = '';

  final Map<String, Future<String>> _thumbnailCache = {};

  Future<String> _getThumbnail(String imagePath) {
    return _thumbnailCache.putIfAbsent(
      imagePath,
      () => ThumbnailService.generateThumbnail(imagePath),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fabExtended.dispose();
    super.dispose();
  }

  void _addPhoto() => context.push('/seleccionar');

  void _openPhoto(String id) => context.push('/foto/$id');

  void _setQuery(String value) => setState(() => _query = value);

  void _clearSearch() {
    _searchController.clear();
    _setQuery('');
  }

  bool _onScroll(UserScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;

    switch (notification.direction) {
      case ScrollDirection.reverse:
        _fabExtended.value = false;
      case ScrollDirection.forward:
        _fabExtended.value = true;
      case ScrollDirection.idle:
        break;
    }
    return false;
  }

  /// Filtra y ordena sobre una copia: nunca muta la lista del provider.
  List<_Item> _visibleItems(List<_Item> all) {
    final query = _normalize(_query);
    final result = [
      for (final item in all)
        if (_normalize(item.name).contains(query)) item,
    ];

    result.sort(
      (a, b) => switch (_sort) {
        _Sort.recent => b.createdAt.compareTo(a.createdAt),
        _Sort.oldest => a.createdAt.compareTo(b.createdAt),
        _Sort.alphabetical =>
          _normalize(a.name).compareTo(_normalize(b.name)),
      },
    );
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final provider = context.watch<PhotoProvider>();
    final isLoading = provider.isLoading;
    final items = <_Item>[
      for (final p in provider.photos)
        (
          id: p.id,
          name: p.name,
          imagePath: p.imagePath,
          createdAt: p.createdAt,
        ),
    ];
    final hasPhotos = !isLoading && items.isNotEmpty;

    return Scaffold(
      backgroundColor: colors.surface,
      body: NotificationListener<UserScrollNotification>(
        onNotification: _onScroll,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Centra el contenido en tablets y escritorio.
            final side = math.max(
              _Layout.gutter,
              (constraints.maxWidth - _Layout.maxContentWidth) / 2,
            );

            return CustomScrollView(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                _buildAppBar(context, side),
                if (isLoading)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(side, 16, side, 0),
                    sliver: const _LoadingGrid(),
                  )
                else if (items.isEmpty)
                  SliverFillRemaining(
                    child: EmptyState(
                      icon: Icons.photo_library_outlined,
                      title: 'Tu galería está vacía',
                      description:
                          'Agrega tu primera fotografía y comienza a editarla.',
                      buttonText: 'Agregar fotografía',
                      onPressed: _addPhoto,
                    ),
                  )
                else
                  ..._buildContent(context, items, side),
              ],
            );
          },
        ),
      ),
      floatingActionButton: hasPhotos
          ? ValueListenableBuilder<bool>(
              valueListenable: _fabExtended,
              builder: (context, extended, _) => FloatingActionButton.extended(
                onPressed: _addPhoto,
                isExtended: extended,
                tooltip: 'Agregar foto',
                elevation: 2,
                backgroundColor: colors.onSurface,
                foregroundColor: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Agregar foto'),
              ),
            )
          : null,
    );
  }

  Widget _buildAppBar(BuildContext context, double side) {
    final theme = Theme.of(context);

    return SliverAppBar(
      pinned: true,
      toolbarHeight: 72,
      backgroundColor: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: side,
      title: Text(
        'Mi Galería',
        style: theme.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => context.go('/ajustes'),
          icon: const Icon(Icons.settings_outlined),
          tooltip: 'Ajustes',
        ),
        SizedBox(width: side - 8),
      ],
    );
  }

  List<Widget> _buildContent(
    BuildContext context,
    List<_Item> all,
    double side,
  ) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final thisMonth = all
        .where((i) =>
            i.createdAt.year == now.year && i.createdAt.month == now.month)
        .length;

    final visible = _visibleItems(all);
    final isSearching = _query.trim().isNotEmpty;

    // La foto destacada sale de la cuadrícula para no duplicarla.
    final featured =
        !isSearching && _sort == _Sort.recent && visible.length >= 3
            ? visible.first
            : null;
    final gridItems = featured == null ? visible : visible.sublist(1);

    final horizontal = EdgeInsets.symmetric(horizontal: side);
    final noun = all.length == 1 ? 'fotografía' : 'fotografías';

    return [
      SliverPadding(
        padding: horizontal,
        sliver: SliverList.list(
          children: [
            Text(
              '${all.length} $noun  ·  $thisMonth este mes',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _buildSearchField(context)),
                const SizedBox(width: 10),
                _buildSortButton(context),
              ],
            ),
          ],
        ),
      ),
      if (visible.isEmpty)
        SliverToBoxAdapter(
          child: _NoResults(query: _query.trim(), onClear: _clearSearch),
        ),
      if (featured != null) ...[
        _SectionHeader(title: 'Última foto', side: side),
        SliverPadding(
          padding: horizontal,
          sliver: SliverToBoxAdapter(
            child: SizedBox(
              height: _Layout.featuredHeight,
              // Usa la imagen original para que no se vea borrosa en grande.
              child: _buildPhoto(featured, featured.imagePath),
            ),
          ),
        ),
      ],
      if (_sort == _Sort.alphabetical) ...[
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
        _buildGrid(gridItems, side),
      ] else
        for (final section in _groupByMonth(gridItems).entries) ...[
          _SectionHeader(
            title: section.key,
            count: section.value.length,
            side: side,
          ),
          _buildGrid(section.value, side),
        ],
      SliverToBoxAdapter(
        child: SizedBox(
          height: _Layout.fabClearance + MediaQuery.paddingOf(context).bottom,
        ),
      ),
    ];
  }

  /// Conserva el orden de entrada, así respeta "Recientes" y "Antiguas".
  Map<String, List<_Item>> _groupByMonth(List<_Item> items) {
    final sections = <String, List<_Item>>{};
    for (final item in items) {
      sections
          .putIfAbsent(_Dates.monthTitle(item.createdAt), () => [])
          .add(item);
    }
    return sections;
  }

  Widget _buildSearchField(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(_Layout.radius),
          borderSide: BorderSide(color: color),
        );

    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onChanged: _setQuery,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      decoration: InputDecoration(
        hintText: 'Buscar por nombre',
        isDense: true,
        filled: true,
        fillColor: colors.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                onPressed: _clearSearch,
                icon: const Icon(Icons.close_rounded, size: 18),
                tooltip: 'Borrar búsqueda',
              ),
        enabledBorder: border(colors.outlineVariant),
        focusedBorder: border(colors.onSurface),
      ),
    );
  }

  Widget _buildSortButton(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final borderRadius = BorderRadius.circular(_Layout.radius);

    return PopupMenuButton<_Sort>(
      tooltip: 'Ordenar: ${_sort.label}',
      initialValue: _sort,
      position: PopupMenuPosition.under,
      borderRadius: borderRadius,
      onSelected: (option) => setState(() => _sort = option),
      itemBuilder: (context) => [
        for (final option in _Sort.values)
          CheckedPopupMenuItem(
            value: option,
            checked: option == _sort,
            child: Text(option.label),
          ),
      ],
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          border: Border.all(color: colors.outlineVariant),
        ),
        child: const Icon(Icons.swap_vert_rounded, size: 22),
      ),
    );
  }

  Widget _buildGrid(List<_Item> items, double side) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: side),
      sliver: SliverGrid.builder(
        gridDelegate: _Layout.grid,
        itemCount: items.length,
        itemBuilder: (context, index) => _buildThumbnail(items[index]),
      ),
    );
  }

  Widget _buildThumbnail(_Item item) {
    return FutureBuilder<String>(
      key: ValueKey(item.id),
      future: _getThumbnail(item.imagePath),
      builder: (context, snapshot) {
        // Si la miniatura falla, se muestra la imagen original.
        final path =
            snapshot.data ?? (snapshot.hasError ? item.imagePath : null);
        return _buildPhoto(item, path);
      },
    );
  }

  Widget _buildPhoto(_Item item, String? path) {
    return PhotoTile(
      imagePath: path,
      title: item.name,
      date: _Dates.short(item.createdAt),
      onTap: () => _openPhoto(item.id),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.side, this.count});

  final String title;
  final double side;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(side, 28, side, 12),
      sliver: SliverToBoxAdapter(
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
            if (count != null)
              Text(
                '$count',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 56, 32, 0),
      child: Column(
        children: [
          Icon(
            Icons.image_search_rounded,
            size: 40,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'No encontramos "$query"',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onClear,
            child: const Text('Borrar búsqueda'),
          ),
        ],
      ),
    );
  }
}

/// Esqueleto con pulso mientras cargan las fotos.
class _LoadingGrid extends StatefulWidget {
  const _LoadingGrid();

  @override
  State<_LoadingGrid> createState() => _LoadingGridState();
}

class _LoadingGridState extends State<_LoadingGrid>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  late final Animation<double> _opacity =
      Tween<double>(begin: 1, end: 0.45).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respeta la opción de "reducir movimiento" del sistema.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.reset();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHigh;

    Widget block({double? height, double? width}) => Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(
              height == null ? _Layout.radius : 4,
            ),
          ),
        );

    return SliverFadeTransition(
      opacity: _opacity,
      sliver: SliverGrid.builder(
        gridDelegate: _Layout.grid,
        itemCount: 6,
        itemBuilder: (context, index) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: block(width: double.infinity)),
            const SizedBox(height: 12),
            block(height: 10, width: 96),
            const SizedBox(height: 8),
            block(height: 8, width: 64),
          ],
        ),
      ),
    );
  }
}