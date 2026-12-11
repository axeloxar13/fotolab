import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/photo_provider.dart';
import '../providers/performance_provider.dart';
import '../services/filter_service.dart';
import '../services/photo_storage_service.dart';
import '../widgets/filter_chip_card.dart';

class EditorScreen extends StatefulWidget {
  final String imagePath;

  const EditorScreen({
    super.key,
    this.imagePath = 'assets/images/sample_1.jpg',
  });

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  static const Color _backgroundColor = Color(0xFF17191D);
  static const Color _panelColor = Color(0xFF22252B);
  static const Color _goldColor = Color(0xFFD8BD95);

  int _selectedFilter = 0;
  double _intensity = 1.0;

  bool _isProcessing = false;
  bool _allowExit = false;
  bool _showOriginal = false;

  int? _lastProcessingTime;
  String? _lastProcessingMode;
  String? _lastProcessedFilter;

  Uint8List? _originalBytes;
  Uint8List? _editedBytes;

  final PhotoStorageService _storageService = PhotoStorageService();

  static const List<String> filters = [
    'Original',
    'B y N',
    'Sepia',
    'Desenfoque',
    'Brillo',
  ];

  static const List<String> filterNames = [
    'original',
    'grayscale',
    'sepia',
    'blur',
    'brightness',
  ];

  @override
  void initState() {
    super.initState();
    _loadOriginalImage();
  }

  Future<void> _loadOriginalImage() async {
    try {
      Uint8List bytes;

      if (widget.imagePath.startsWith('assets/')) {
        final data = await rootBundle.load(widget.imagePath);
        bytes = data.buffer.asUint8List();
      } else {
        bytes = await File(widget.imagePath).readAsBytes();
      }

      if (!mounted) return;

      setState(() {
        _originalBytes = bytes;
        _editedBytes = bytes;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo cargar la fotografía: $error'),
        ),
      );
    }
  }

  Future<void> _selectFilter(int index) async {
    if (_isProcessing || _originalBytes == null) return;

    setState(() {
      _selectedFilter = index;
      _intensity = 1.0;
    });

    await _processFilter(1.0);
  }

  Future<void> _processFilter(double intensity) async {
    if (_originalBytes == null || _isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    // Permite que Flutter dibuje el indicador de carga.
    await Future<void>.delayed(
      const Duration(milliseconds: 50),
    );

    if (!mounted) return;

    final performanceProvider = context.read<PerformanceProvider>();

    try {
      final stopwatch = Stopwatch()..start();

      final result = performanceProvider.useIsolate
          ? await FilterService.applyFilter(
              imageBytes: _originalBytes!,
              filterName: filterNames[_selectedFilter],
              intensity: intensity,
            )
          : await FilterService.applyFilterOnMain(
              imageBytes: _originalBytes!,
              filterName: filterNames[_selectedFilter],
              intensity: intensity,
            );

      stopwatch.stop();

      if (!mounted) return;

      setState(() {
        _editedBytes = result;
        _isProcessing = false;
        _lastProcessingTime = stopwatch.elapsedMilliseconds;
        _lastProcessingMode = performanceProvider.useIsolate
            ? 'Isolate'
            : 'Hilo principal';
        _lastProcessedFilter = filters[_selectedFilter];
      });

      debugPrint(
        'Filtro ${filters[_selectedFilter]} | '
        'Intensidad: ${(intensity * 100).round()}% | '
        'Modo: ${performanceProvider.useIsolate ? "isolate" : "main"} | '
        'Tiempo: ${stopwatch.elapsedMilliseconds} ms',
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isProcessing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo procesar la imagen: $error'),
        ),
      );
    }
  }

  void _resetIntensity() {
    if (_isProcessing || _selectedFilter == 0) return;

    setState(() {
      _intensity = 1.0;
    });

    _processFilter(1.0);
  }

  Future<void> _confirmExit() async {
    if (_isProcessing || _allowExit) return;

    final shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.warning_amber_rounded),
          title: const Text('Salir del editor'),
          content: const Text(
            '¿Estás seguro de que deseas salir? '
            'Perderás los cambios de esta edición.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Salir'),
            ),
          ],
        );
      },
    );

    if (!mounted || shouldExit != true) return;

    setState(() {
      _allowExit = true;
    });

    context.pop();
  }

  Future<void> _savePhoto() async {
    if (_editedBytes == null || _isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final savedPath = await _storageService.saveImageBytes(
        _editedBytes!,
      );

      if (!mounted) return;

      await context.read<PhotoProvider>().addPhoto(
        imagePath: savedPath,
        name: 'Fotografía ${filters[_selectedFilter]}',
        filterName: filters[_selectedFilter],
      );

      if (!mounted) return;

      setState(() {
        _isProcessing = false;
      });

      context.go('/');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fotografía guardada correctamente'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isProcessing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo guardar la fotografía: $error'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildPreview() {
    final bytes = _showOriginal ? _originalBytes : _editedBytes;

    if (bytes == null) {
      return const Center(
        child: CircularProgressIndicator(
          color: _goldColor,
        ),
      );
    }

    return Image.memory(
      bytes,
      fit: BoxFit.contain,
      width: double.infinity,
      height: double.infinity,
    );
  }

  void _openExpandedPreview() {
    if (_editedBytes == null || _isProcessing) return;

    showDialog<void>(
      context: context,
      barrierColor: Colors.black,
      builder: (dialogContext) {
        return Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(
                  child: InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 5,
                    child: Center(
                      child: Image.memory(
                        _showOriginal ? _originalBytes! : _editedBytes!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: IconButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                    tooltip: 'Cerrar vista ampliada',
                  ),
                ),
                const Positioned(
                  bottom: 24,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      'Pellizca para acercar o alejar',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildIntensityPanel() {
    final isOriginal = _selectedFilter == 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _panelColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.tune_rounded,
                    color: _goldColor,
                    size: 19,
                  ),
                  SizedBox(width: 9),
                  Text(
                    'Intensidad',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              Text(
                isOriginal
                    ? 'Original'
                    : '${(_intensity * 100).round()}%',
                style: const TextStyle(
                  color: _goldColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: _goldColor,
              inactiveTrackColor: Colors.white12,
              thumbColor: _goldColor,
              overlayColor: _goldColor.withValues(alpha: 0.15),
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: 7,
              ),
            ),
            child: Slider(
              value: _intensity,
              min: 0,
              max: 1,
              divisions: 100,
              onChanged: isOriginal || _isProcessing
                  ? null
                  : (value) {
                      setState(() {
                        _intensity = value;
                      });
                    },
              onChangeEnd: isOriginal || _isProcessing
                  ? null
                  : _processFilter,
            ),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '0%',
                style: TextStyle(color: Colors.white54, fontSize: 11),
              ),
              Text(
                '100%',
                style: TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: isOriginal || _isProcessing
                  ? null
                  : _resetIntensity,
              icon: const Icon(Icons.restart_alt_rounded, size: 17),
              label: const Text('Restablecer'),
              style: TextButton.styleFrom(
                foregroundColor: _goldColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final darkTheme = Theme.of(context).copyWith(
      brightness: Brightness.dark,
      colorScheme: Theme.of(context).colorScheme.copyWith(
        brightness: Brightness.dark,
        primary: _goldColor,
        onSurface: Colors.white,
      ),
    );

    return Theme(
      data: darkTheme,
      child: PopScope(
        canPop: _allowExit,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && !_allowExit) {
            _confirmExit();
          }
        },
        child: Scaffold(
          backgroundColor: _backgroundColor,
          appBar: AppBar(
            backgroundColor: _backgroundColor,
            foregroundColor: Colors.white,
            elevation: 0,
            automaticallyImplyLeading: false,
            leading: IconButton(
              onPressed: _isProcessing ? null : _confirmExit,
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              tooltip: 'Regresar',
            ),
            title: const Text(
              'Editor de fotografía',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              color: Colors.black,
                              child: GestureDetector(
                                onLongPressStart: (_) {
                                  if (_originalBytes != null) {
                                    setState(() {
                                      _showOriginal = true;
                                    });
                                  }
                                },
                                onLongPressEnd: (_) {
                                  setState(() {
                                    _showOriginal = false;
                                  });
                                },
                                onLongPressCancel: () {
                                  setState(() {
                                    _showOriginal = false;
                                  });
                                },
                                child: _buildPreview(),
                              ),
                            ),
                          ),
                        ),
                        if (!_isProcessing)
                          Positioned(
                            top: 14,
                            right: 14,
                            child: Material(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(30),
                              child: IconButton(
                                onPressed: _openExpandedPreview,
                                icon: const Icon(
                                  Icons.zoom_out_map_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                tooltip: 'Ampliar fotografía',
                              ),
                            ),
                          ),
                        if (_showOriginal)
                          Positioned(
                            top: 14,
                            left: 14,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black87,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'ORIGINAL',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ),
                        if (_isProcessing)
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: _goldColor,
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          bottom: 14,
                          right: 14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.compare_rounded,
                                  color: Colors.white,
                                  size: 15,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Mantén para comparar',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_lastProcessingTime != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF242424),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _goldColor.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.speed_rounded,
                            color: _goldColor,
                            size: 21,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Rendimiento del filtro',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$_lastProcessedFilter · $_lastProcessingMode',
                                  style: const TextStyle(
                                    color: Colors.white60,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${(_lastProcessingTime! / 1000).toStringAsFixed(2)} s',
                            style: const TextStyle(
                              color: _goldColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filtros',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${filters.length} disponibles',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 125,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: filters.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      return FilterChipCard(
                        title: filters[index],
                        imagePath: widget.imagePath,
                        isSelected: _selectedFilter == index,
                        onTap: _isProcessing || _originalBytes == null
                            ? null
                            : () => _selectFilter(index),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  child: _buildIntensityPanel(),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: _isProcessing || _editedBytes == null
                          ? null
                          : _savePhoto,
                      style: FilledButton.styleFrom(
                        backgroundColor: _goldColor,
                        foregroundColor: const Color(0xFF242424),
                        disabledBackgroundColor: Colors.white12,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      icon: const Icon(Icons.save_outlined),
                      label: const Text(
                        'Guardar fotografía',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}