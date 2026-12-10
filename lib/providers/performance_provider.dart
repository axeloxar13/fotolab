
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PerformanceProvider extends ChangeNotifier {
  static const String _storageKey = 'fotolab_comparison_mode';

  String _comparisonMode = 'isolate';

  String get comparisonMode => _comparisonMode;

  bool get useIsolate => _comparisonMode == 'isolate';

  PerformanceProvider() {
    _loadMode();
  }

  Future<void> _loadMode() async {
    final prefs = await SharedPreferences.getInstance();

    _comparisonMode = prefs.getString(_storageKey) ?? 'isolate';

    notifyListeners();
  }

  Future<void> setComparisonMode(String mode) async {
    if (mode != 'isolate' && mode != 'main') return;

    _comparisonMode = mode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, mode);
  }
}
