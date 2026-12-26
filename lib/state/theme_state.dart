import 'package:flutter/material.dart';
import '../storage/settings_storage.dart';
import '../theme/app_theme.dart';

/// ChangeNotifier untuk mengelola mode gelap/terang, preset tema, dan preferensi.
class ThemeState extends ChangeNotifier {
  ThemeState({
    required SettingsStorage storage,
    required bool initialDarkMode,
    required String initialLastCourse,
    AppThemePreset initialPreset = AppThemePreset.pastel,
  })  : _storage = storage, // ignore: prefer_initializing_formals
        _isDarkMode = initialDarkMode,
        _lastCourse = initialLastCourse,
        _themePreset = initialPreset;

  final SettingsStorage _storage;

  bool _isDarkMode;
  String _lastCourse;
  AppThemePreset _themePreset;

  bool get isDarkMode => _isDarkMode;
  String get lastCourse => _lastCourse;
  AppThemePreset get themePreset => _themePreset;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  ThemeData get lightTheme => AppTheme.getLightTheme(_themePreset);
  ThemeData get darkTheme => AppTheme.getDarkTheme(_themePreset);

  Future<void> toggleDarkMode(bool value) async {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
    await _storage.setIsDarkMode(value);
  }

  Future<void> setThemePreset(AppThemePreset preset) async {
    if (_themePreset == preset) return;
    _themePreset = preset;
    notifyListeners();
    await _storage.setThemePreset(preset.storageKey);
  }

  Future<void> setLastCourse(String course) async {
    if (_lastCourse == course) return;
    _lastCourse = course;
    notifyListeners();
    await _storage.setLastCourse(course);
  }

  Future<void> resetPreferences() async {
    await _storage.clearAll();
    _isDarkMode = false;
    _lastCourse = 'Semua';
    _themePreset = AppThemePreset.pastel;
    notifyListeners();
  }
}
