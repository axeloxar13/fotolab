import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../providers/performance_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const double _maxContentWidth = 640;
  static const double _gutter = 20;

  double _exportQuality = 85;

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final performanceProvider = context.watch<PerformanceProvider>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        toolbarHeight: 72,
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Text(
          'Ajustes',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
          ),
        ),
      ),
      // Controles monocromáticos, igual que la galería.
      body: Theme(
        data: theme.copyWith(
          colorScheme: colors.copyWith(
            primary: colors.onSurface,
            onPrimary: colors.surface,
          ),
        ),
        child: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxContentWidth),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(_gutter, 0, _gutter, 32),
                children: [
                  const _SectionTitle('Personalización'),
                  _Panel(
                    child: SwitchListTile(
                      secondary: const Icon(Icons.dark_mode_outlined),
                      title: const Text('Tema oscuro'),
                      subtitle: const Text('Cambia la apariencia de FotoLab'),
                      value: themeProvider.isDarkMode,
                      onChanged: themeProvider.toggleTheme,
                    ),
                  ),
                  const _SectionTitle('Exportación'),
                  _buildQualityPanel(context),
                  const _SectionTitle('Rendimiento'),
                  _Panel(
                    child: RadioGroup<String>(
                      groupValue: performanceProvider.comparisonMode,
                      onChanged: (value) {
                        if (value != null) {
                          performanceProvider.setComparisonMode(value);
                        }
                      },
                      child: Column(
                        children: [
                          const RadioListTile<String>(
                            value: 'isolate',
                            controlAffinity: ListTileControlAffinity.trailing,
                            title: Text('Usar Isolate'),
                            subtitle: Text('Procesamiento en segundo plano'),
                            secondary: Icon(Icons.speed_outlined),
                          ),
                          Divider(
                            height: 1,
                            indent: 16,
                            endIndent: 16,
                            color: colors.outlineVariant,
                          ),
                          const RadioListTile<String>(
                            value: 'main',
                            controlAffinity: ListTileControlAffinity.trailing,
                            title: Text('Hilo principal'),
                            subtitle: Text('Procesamiento tradicional'),
                            secondary: Icon(Icons.memory_outlined),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'FotoLab te permite experimentar con diferentes '
                    'configuraciones de imagen y rendimiento.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQualityPanel(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final percent = '${_exportQuality.round()}%';

    return _Panel(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.high_quality_outlined),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Calidad de imagen',
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
                Text(
                  percent,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Slider(
              value: _exportQuality,
              min: 10,
              max: 100,
              divisions: 18,
              label: percent,
              onChanged: (value) => setState(() => _exportQuality = value),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Menor peso', style: muted),
                Text('Mayor calidad', style: muted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
        ),
      ),
    );
  }
}

/// Contenedor plano con borde fino.
class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: child,
    );
  }
}