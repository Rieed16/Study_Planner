import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan preferensi pengguna menggunakan SharedPreferencesAsync.
class SettingsStorage {
  SettingsStorage({SharedPreferencesAsync? prefs}) : _injectedPrefs = prefs;

  final SharedPreferencesAsync? _injectedPrefs;
  late final SharedPreferencesAsync _prefs =
      _injectedPrefs ?? SharedPreferencesAsync();

  static const String _keyIsDarkMode = 'isDarkMode';
  static const String _keyLastCourse = 'lastCourse';
  static const String _keyLastEmail = 'lastEmail';
  static const String _keyThemePreset = 'themePreset';

  Future<bool> getIsDarkMode() async {
    return (await _prefs.getBool(_keyIsDarkMode)) ?? false;
  }

  Future<void> setIsDarkMode(bool value) async {
    await _prefs.setBool(_keyIsDarkMode, value);
  }

  Future<String> getLastCourse() async {
    return (await _prefs.getString(_keyLastCourse)) ?? 'Semua';
  }

  Future<void> setLastCourse(String course) async {
    await _prefs.setString(_keyLastCourse, course);
  }

  Future<String?> getLastEmail() async {
    return _prefs.getString(_keyLastEmail);
  }

  Future<void> setLastEmail(String email) async {
    await _prefs.setString(_keyLastEmail, email);
  }

  Future<String> getThemePreset() async {
    return (await _prefs.getString(_keyThemePreset)) ?? 'pastel';
  }

  Future<void> setThemePreset(String preset) async {
    await _prefs.setString(_keyThemePreset, preset);
  }

  Future<void> clearAll() async {
    await _prefs.clear(
      allowList: {
        _keyIsDarkMode,
        _keyLastCourse,
        _keyLastEmail,
        _keyThemePreset,
      },
    );
  }
}
