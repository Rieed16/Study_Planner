import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../storage/pomodoro_storage.dart';

enum PomodoroPhase {
  focus('Fokus', 25),
  shortBreak('Istirahat Pendek', 5),
  longBreak('Istirahat Panjang', 15);

  const PomodoroPhase(this.label, this.defaultMinutes);

  final String label;
  final int defaultMinutes;
}

/// State timer Pomodoro. Sisa waktu dihitung dari jam selesai, sehingga tetap
/// akurat walaupun aplikasi sempat berada di latar belakang.
class PomodoroState extends ChangeNotifier {
  PomodoroState({PomodoroStorage? storage, DateTime Function()? clock})
      : _storage = storage ?? PomodoroStorage(),
        _now = clock ?? DateTime.now;

  final PomodoroStorage _storage;
  final DateTime Function() _now;

  /// Setelah sekian sesi fokus, giliran istirahat panjang.
  static const int sessionsPerCycle = 4;

  final Map<PomodoroPhase, int> _minutes = {
    for (final phase in PomodoroPhase.values) phase: phase.defaultMinutes,
  };

  PomodoroPhase _phase = PomodoroPhase.focus;
  late Duration _remaining = _full(_phase);
  DateTime? _endAt;
  Timer? _ticker;
  int _cycleCount = 0;

  String _day = '';
  int _sessions = 0;
  int _focusMinutes = 0;

  PomodoroPhase get phase => _phase;
  bool get isRunning => _endAt != null;
  Duration get remaining => _remaining;
  bool get hasStarted => isRunning || _remaining < _full(_phase);
  int minutesOf(PomodoroPhase phase) => _minutes[phase]!;

  /// Sesi fokus yang sudah terisi pada siklus saat ini (0-4).
  int get cycleProgress => _cycleCount;

  int get todaySessions => _day == _dayKey(_now()) ? _sessions : 0;
  int get todayMinutes => _day == _dayKey(_now()) ? _focusMinutes : 0;

  /// Bagian waktu yang sudah berjalan, 0 sampai 1.
  double get progress =>
      1 - _remaining.inMilliseconds / _full(_phase).inMilliseconds;

  /// Sisa waktu dalam format mm:ss.
  String get timeLabel {
    final seconds = (_remaining.inMilliseconds / 1000).ceil();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(seconds ~/ 60)}:${two(seconds % 60)}';
  }

  Future<void> load() async {
    final durations = await _storage.getDurations();
    final today = await _storage.getToday();
    final untouched = !hasStarted;

    if (durations != null) {
      for (final phase in PomodoroPhase.values) {
        _minutes[phase] = durations[phase.index];
      }
    }
    if (today != null && today.length == 3) {
      _day = today[0];
      _sessions = int.tryParse(today[1]) ?? 0;
      _focusMinutes = int.tryParse(today[2]) ?? 0;
    }
    if (untouched) _remaining = _full(_phase);
    notifyListeners();
  }

  void start() {
    if (isRunning) return;
    _endAt = _now().add(_remaining);
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => tick());
    notifyListeners();
  }

  void pause() {
    if (!isRunning) return;
    final left = _endAt!.difference(_now());
    if (left <= Duration.zero) {
      tick();
      return;
    }
    _remaining = left;
    _stop();
    notifyListeners();
  }

  /// Memperbarui sisa waktu; menutup fase jika waktunya habis.
  void tick() {
    final endAt = _endAt;
    if (endAt == null) return;
    final left = endAt.difference(_now());
    if (left <= Duration.zero) {
      _complete(endAt);
      return;
    }
    final previous = timeLabel;
    _remaining = left;
    // Hanya bangun ulang UI ketika angka detiknya berubah.
    if (timeLabel != previous) notifyListeners();
  }

  /// Mengulang fase yang sedang aktif.
  void reset() => selectPhase(_phase);

  void selectPhase(PomodoroPhase phase) {
    _stop();
    _phase = phase;
    _remaining = _full(phase);
    notifyListeners();
  }

  /// Lompat ke fase berikutnya tanpa mencatat sesi.
  void skip() {
    if (_phase == PomodoroPhase.focus) {
      selectPhase(PomodoroPhase.shortBreak);
    } else {
      if (_phase == PomodoroPhase.longBreak) _cycleCount = 0;
      selectPhase(PomodoroPhase.focus);
    }
  }

  Future<void> setDurations(Map<PomodoroPhase, int> minutes) async {
    final untouched = !hasStarted;
    _minutes.addAll(minutes);
    // Sesi yang sedang berjalan tidak diubah di tengah jalan.
    if (untouched) _remaining = _full(_phase);
    notifyListeners();
    await _storage.setDurations(
      [for (final phase in PomodoroPhase.values) _minutes[phase]!],
    );
  }

  /// Mengembalikan semua ke awal (dipakai oleh Reset Cache Lokal).
  Future<void> clearAll() async {
    for (final phase in PomodoroPhase.values) {
      _minutes[phase] = phase.defaultMinutes;
    }
    _cycleCount = 0;
    _day = '';
    _sessions = 0;
    _focusMinutes = 0;
    selectPhase(PomodoroPhase.focus);
    await _storage.clear();
  }

  void _complete(DateTime finishedAt) {
    _stop();
    HapticFeedback.vibrate();

    if (_phase == PomodoroPhase.focus) {
      final key = _dayKey(finishedAt);
      if (_day != key) {
        _day = key;
        _sessions = 0;
        _focusMinutes = 0;
      }
      _sessions++;
      _focusMinutes += _minutes[PomodoroPhase.focus]!;
      _cycleCount++;
      _storage.setToday([_day, '$_sessions', '$_focusMinutes']);
      _phase = _cycleCount >= sessionsPerCycle
          ? PomodoroPhase.longBreak
          : PomodoroPhase.shortBreak;
    } else {
      if (_phase == PomodoroPhase.longBreak) _cycleCount = 0;
      _phase = PomodoroPhase.focus;
    }

    _remaining = _full(_phase);
    notifyListeners();
  }

  void _stop() {
    _ticker?.cancel();
    _ticker = null;
    _endAt = null;
  }

  Duration _full(PomodoroPhase phase) => Duration(minutes: _minutes[phase]!);

  String _dayKey(DateTime date) => '${date.year}-${date.month}-${date.day}';

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}
