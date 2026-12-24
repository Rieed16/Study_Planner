import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/models/schedule_model.dart';
import 'package:study_planner/models/task_model.dart';

void main() {
  test('Countdown menampilkan hari dan jam', () {
    final task = TaskModel(title: 'T', dueDate: DateTime(2026, 1, 3, 15));
    expect(task.countdownLabel(DateTime(2026, 1, 1, 10)), '2 hari 5 jam lagi');
    expect(
      task.countdownLabel(DateTime(2026, 1, 4, 17)),
      'Terlambat 1 hari 2 jam',
    );
  });

  test('Tenggat tanpa jam berakhir pukul 23:59', () {
    final task = TaskModel(title: 'T', dueDate: DateTime(2026, 1, 3));
    expect(task.deadline, DateTime(2026, 1, 3, 23, 59));
  });

  test('Jam mulai jadwal terbaca untuk pengurutan', () {
    const early = ScheduleModel(
      course: 'A',
      day: 'Senin',
      time: '8.00 - 10.00',
      room: 'R',
    );
    expect(early.startMinutes, 480);
    expect(early.copyWith(time: '13:30 - 15:00').startMinutes, 810);
  });
}
