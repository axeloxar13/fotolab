
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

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
  int _selectedFilter = 0;
  bool _isProcessing = false;
  bool _allowExit = false;

  static const List<String> filters = [
    'Original',
    'B y N',
    'Sepia',
    'Desenfoque',
    'Brillo',
  ];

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
    setState(() {
      _isProcessing = true;
    });

    await Future.delayed(const Duration(seconds: 1));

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
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _allowExit,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_allowExit) {
          _confirmExit();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: IconButton(
            onPressed: _isProcessing ? null : _confirmExit,
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Regresar',
          ),
          title: const Text(
            'Editor de fotografía',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: SizedBox.expand(
                          child: Image.asset(
                            widget.imagePath,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      if (_isProcessing)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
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
                    Text(
                      'Filtros',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const Text('5 disponibles'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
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
                      onTap: _isProcessing
                          ? null
                          : () {
                              setState(() {
                                _selectedFilter = index;
                              });
                            },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: _isProcessing ? null : _savePhoto,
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
    );
  }
}
