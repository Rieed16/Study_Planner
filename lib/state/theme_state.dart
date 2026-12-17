import 'package:flutter/material.dart';
import '../storage/settings_storage.dart';

/// ChangeNotifier untuk mengelola tema (gelap/terang) dan preferensi pengguna.
class ThemeState extends ChangeNotifier {
  ThemeState({
    required SettingsStorage storage,
    required bool initialDarkMode,
    required String initialLastCourse,
  })  : _storage = storage,
        _isDarkMode = initialDarkMode,
        _lastCourse = initialLastCourse;

  final SettingsStorage _storage;

  bool _isDarkMode;
  String _lastCourse;

  bool get isDarkMode => _isDarkMode;
  String get lastCourse => _lastCourse;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> toggleDarkMode(bool value) async {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
    await _storage.setIsDarkMode(value);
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
    notifyListeners();
  }
}
