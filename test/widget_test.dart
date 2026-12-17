import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/models/note_model.dart';
import 'package:study_planner/models/schedule_model.dart';
import 'package:study_planner/models/task_model.dart';

void main() {
  test('NoteModel serialization roundtrip', () {
    const note = NoteModel(
      id: 1,
      title: 'Provider',
      content: 'MultiProvider & ChangeNotifier',
      course: 'Pemrograman Mobile',
      isImportant: true,
    );
    final fromMap = NoteModel.fromMap(note.toMap());
    expect(fromMap.title, note.title);
    expect(fromMap.isImportant, true);
  });

  test('ScheduleModel serialization roundtrip', () {
    const schedule = ScheduleModel(
      id: 1,
      course: 'Basis Data',
      day: 'Senin',
      time: '08:00 - 10:00',
      room: 'R.304',
    );
    final fromJson = ScheduleModel.fromJson(schedule.toJson());
    expect(fromJson.course, 'Basis Data');
    expect(fromJson.day, 'Senin');
  });

  test('TaskModel approaching deadline detection', () {
    final urgentTask = TaskModel(
      id: 1,
      title: 'Kumpul Laporan',
      dueDate: DateTime.now().add(const Duration(days: 1)),
      isDone: false,
    );
    expect(urgentTask.isApproachingDeadline, true);
    expect(urgentTask.copyWith(isDone: true).isApproachingDeadline, false);
  });
}
