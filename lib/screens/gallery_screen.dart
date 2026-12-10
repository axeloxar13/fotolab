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
  recent('Recientes', Icons.schedule_rounded),
  oldest('Antiguas', Icons.history_rounded),
  alphabetical('A–Z', Icons.sort_by_alpha_rounded);

  const _Sort(this.label, this.icon);

  final String label;
  final IconData icon;
}

abstract final class _Layout {
  static const double maxContentWidth = 1100;
  static const double gutter = 16;
  static const double spacing = 14;
  static const double radius = 24;
  static const double fabClearance = 104;

  static const grid = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 240,
    crossAxisSpacing: spacing,
    mainAxisSpacing: spacing,
    childAspectRatio: 0.78,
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
                _buildAppBar(context),
                if (isLoading)
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: side),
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
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Agregar foto'),
              ),
            )
          : null,
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar.large(
      title: const Text(
        'Mi Galería',
        style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
      ),
      centerTitle: false,
      actions: [
        IconButton.filledTonal(
          onPressed: () => context.go('/ajustes'),
          icon: const Icon(Icons.settings_outlined),
          tooltip: 'Ajustes',
        ),
        const SizedBox(width: 12),
      ],
    );
  }

  List<Widget> _buildContent(
    BuildContext context,
    List<_Item> all,
    double side,
  ) {
    final now = DateTime.now();
    final thisMonth = all
        .where((i) =>
            i.createdAt.year == now.year && i.createdAt.month == now.month)
        .length;

    final visible = _visibleItems(all);
    final isSearching = _query.trim().isNotEmpty;

    // La foto destacada sale de la cuadrícula para no duplicarla
    // (evita además conflictos si PhotoTile usa Hero).
    final featured =
        !isSearching && _sort == _Sort.recent && visible.length >= 3
            ? visible.first
            : null;
    final gridItems = featured == null ? visible : visible.sublist(1);

    final horizontal = EdgeInsets.symmetric(horizontal: side);

    return [
      SliverPadding(
        padding: horizontal,
        sliver: SliverList.list(
          children: [
            _SummaryCard(total: all.length, thisMonth: thisMonth),
            const SizedBox(height: 16),
            _buildSearchBar(context),
            const SizedBox(height: 8),
            _buildSortChips(),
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
            child: SizedBox(height: 300, child: _buildTile(featured)),
          ),
        ),
      ],
      if (_sort == _Sort.alphabetical) ...[
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        _buildGrid(gridItems, side),
      ] else
        for (final section in _groupByMonth(gridItems).entries) ...[
          _SectionHeader(title: section.key, side: side),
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

  Widget _buildSearchBar(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SearchBar(
      controller: _searchController,
      hintText: 'Buscar por nombre',
      leading: const Icon(Icons.search_rounded),
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(colors.surfaceContainerHigh),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 16),
      ),
      textInputAction: TextInputAction.search,
      onChanged: _setQuery,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      trailing: [
        if (_query.isNotEmpty)
          IconButton(
            onPressed: _clearSearch,
            icon: const Icon(Icons.close_rounded),
            tooltip: 'Borrar búsqueda',
          ),
      ],
    );
  }

  Widget _buildSortChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final option in _Sort.values) ...[
            ChoiceChip(
              avatar: Icon(option.icon, size: 18),
              label: Text(option.label),
              showCheckmark: false,
              shape: const StadiumBorder(),
              selected: _sort == option,
              onSelected: (_) => setState(() => _sort = option),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildGrid(List<_Item> items, double side) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: side),
      sliver: SliverGrid.builder(
        gridDelegate: _Layout.grid,
        itemCount: items.length,
        itemBuilder: (context, index) => _buildTile(items[index]),
      ),
    );
  }

  Widget _buildTile(_Item item) {
    return FutureBuilder<String>(
      future: _getThumbnail(item.imagePath),
      builder: (context, snapshot) {
        final thumbnailPath = snapshot.data ?? item.imagePath;

        return PhotoTile(
          key: ValueKey(item.id),
          imagePath: thumbnailPath,
          title: item.name,
          date: _Dates.short(item.createdAt),
          onTap: () => _openPhoto(item.id),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.total, required this.thisMonth});

  final int total;
  final int thisMonth;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primary, colors.tertiary],
        ),
        borderRadius: BorderRadius.circular(_Layout.radius),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -28,
            child: ExcludeSemantics(
              child: Icon(
                Icons.photo_camera_rounded,
                size: 140,
                color: colors.onPrimary.withValues(alpha: 0.12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tus recuerdos',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 32,
                  runSpacing: 12,
                  children: [
                    _Stat(
                      value: total,
                      label: total == 1 ? 'fotografía' : 'fotografías',
                    ),
                    _Stat(value: thisMonth, label: 'este mes'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimary;

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: theme.textTheme.displaySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.side});

  final String title;
  final double side;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(side + 4, 24, side + 4, 12),
      sliver: SliverToBoxAdapter(
        child: Semantics(
          header: true,
          child: Text(
            title,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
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
      padding: const EdgeInsets.fromLTRB(32, 48, 32, 0),
      child: Column(
        children: [
          Icon(
            Icons.image_search_rounded,
            size: 64,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'No encontramos "$query"',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          FilledButton.tonal(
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
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;

    return SliverFadeTransition(
      opacity: _opacity,
      sliver: SliverGrid.builder(
        gridDelegate: _Layout.grid,
        itemCount: 6,
        itemBuilder: (context, index) => DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(_Layout.radius),
          ),
        ),
      ),
    );
  }
}