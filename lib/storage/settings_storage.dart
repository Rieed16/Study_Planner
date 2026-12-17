import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan preferensi pengguna menggunakan SharedPreferencesAsync.
class SettingsStorage {
  SettingsStorage({SharedPreferencesAsync? prefs})
      : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  static const String _keyIsDarkMode = 'isDarkMode';
  static const String _keyLastCourse = 'lastCourse';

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

  Future<void> clearAll() async {
    await _prefs.clear(allowList: {_keyIsDarkMode, _keyLastCourse});
  }
}
