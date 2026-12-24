import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan durasi Pomodoro dan jumlah sesi fokus hari ini.
class PomodoroStorage {
  PomodoroStorage({SharedPreferencesAsync? prefs})
      : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  static const String _keyDurations = 'pomodoroDurations';
  static const String _keyToday = 'pomodoroToday';

  /// Menit [fokus, istirahat pendek, istirahat panjang].
  Future<List<int>?> getDurations() async {
    final raw = await _prefs.getStringList(_keyDurations);
    if (raw == null || raw.length != 3) return null;
    return raw.map(int.parse).toList();
  }

  Future<void> setDurations(List<int> minutes) => _prefs.setStringList(
        _keyDurations,
        minutes.map((m) => '$m').toList(),
      );

  /// Format: [tanggal, jumlah sesi, total menit].
  Future<List<String>?> getToday() => _prefs.getStringList(_keyToday);

  Future<void> setToday(List<String> value) =>
      _prefs.setStringList(_keyToday, value);

  Future<void> clear() =>
      _prefs.clear(allowList: {_keyDurations, _keyToday});
}
