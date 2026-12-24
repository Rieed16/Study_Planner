import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/state/pomodoro_state.dart';
import 'package:study_planner/storage/pomodoro_storage.dart';

class _MemoryStorage implements PomodoroStorage {
  @override
  Future<List<int>?> getDurations() async => null;

  @override
  Future<void> setDurations(List<int> minutes) async {}

  @override
  Future<List<String>?> getToday() async => null;

  @override
  Future<void> setToday(List<String> value) async {}

  @override
  Future<void> clear() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Sesi fokus yang selesai dicatat lalu pindah ke istirahat', () {
    var now = DateTime(2026, 1, 1, 8);
    final state = PomodoroState(storage: _MemoryStorage(), clock: () => now);
    addTearDown(state.dispose);

    state.start();
    now = now.add(const Duration(minutes: 10));
    state.tick();
    expect(state.timeLabel, '15:00');

    now = now.add(const Duration(minutes: 15));
    state.tick();
    expect(state.phase, PomodoroPhase.shortBreak);
    expect(state.isRunning, false);
    expect(state.todaySessions, 1);
    expect(state.todayMinutes, 25);
  });
}
