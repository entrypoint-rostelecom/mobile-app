import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_colors.dart';

class ThemeNotifier extends ChangeNotifier with WidgetsBindingObserver {
  ThemeNotifier(this._prefs)
      : _themeMode = _readInitialThemeMode(_prefs) {
    WidgetsBinding.instance.addObserver(this);
    _syncAppPalette();
  }

  static const _themeModeKey = 'theme_mode';

  final SharedPreferences _prefs;
  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  bool get hasSavedThemeMode => _prefs.containsKey(_themeModeKey);

  bool isDarkFor(Brightness platformBrightness) {
    if (_themeMode == ThemeMode.dark) {
      return true;
    }
    if (_themeMode == ThemeMode.light) {
      return false;
    }
    return platformBrightness == Brightness.dark;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setString(_themeModeKey, mode.name);
    _syncAppPalette();
    notifyListeners();
  }

  @override
  void didChangePlatformBrightness() {
    if (_themeMode != ThemeMode.system) {
      return;
    }
    _syncAppPalette();
    notifyListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _syncAppPalette() {
    currentColors.value = _themeMode == ThemeMode.dark
        ? AppColors.dark
        : _themeMode == ThemeMode.light
            ? AppColors.light
            : _platformBrightness() == Brightness.dark
                ? AppColors.dark
                : AppColors.light;
  }

  Brightness _platformBrightness() {
    return WidgetsBinding.instance.platformDispatcher.platformBrightness;
  }

  static ThemeMode _readInitialThemeMode(SharedPreferences prefs) {
    final value = prefs.getString(_themeModeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ThemeMode.system,
    );
  }
}
