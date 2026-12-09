
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double _exportQuality = 85;
  String _comparisonMode = 'isolate';

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ajustes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Personalización',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),

          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Tema oscuro'),
              subtitle: const Text(
                'Personaliza la apariencia de FotoLab',
              ),
              value: themeProvider.isDarkMode,
              onChanged: themeProvider.toggleTheme,
            ),
          ),

          const SizedBox(height: 32),

          Text(
            'Exportación',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.high_quality_outlined),
                      SizedBox(width: 12),
                      Text(
                        'Calidad de imagen',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Slider(
                    value: _exportQuality,
                    min: 10,
                    max: 100,
                    divisions: 18,
                    label: '${_exportQuality.round()}%',
                    onChanged: (value) {
                      setState(() {
                        _exportQuality = value;
                      });
                    },
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${_exportQuality.round()}%',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),

          Text(
            'Rendimiento',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),

          Card(
            child: RadioGroup<String>(
              groupValue: _comparisonMode,
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  _comparisonMode = value;
                });
              },
              child: const Column(
                children: [
                  RadioListTile<String>(
                    value: 'isolate',
                    title: Text('Usar Isolate'),
                    subtitle: Text(
                      'Procesamiento en segundo plano',
                    ),
                    secondary: Icon(Icons.speed),
                  ),
                  Divider(height: 1),
                  RadioListTile<String>(
                    value: 'main',
                    title: Text('Hilo principal'),
                    subtitle: Text(
                      'Procesamiento tradicional',
                    ),
                    secondary: Icon(Icons.memory),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),

          Card(
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.info_outline),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'FotoLab te permite experimentar con '
                      'diferentes configuraciones de imagen '
                      'y rendimiento.',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
