import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/models/note_model.dart';
import 'package:study_planner/models/schedule_model.dart';
import 'package:study_planner/models/task_model.dart';

void main() {
  group('Models Unit Tests', () {
    test('NoteModel fromJson/toJson dan fromMap/toMap bekerja akurat', () {
      const note = NoteModel(
        id: 1,
        title: 'State Management',
        content: 'Gunakan MultiProvider',
        course: 'Pemrograman Mobile',
        isImportant: true,
      );

      final fromJson = NoteModel.fromJson(note.toJson());
      expect(fromJson.id, 1);
      expect(fromJson.title, 'State Management');
      expect(fromJson.isImportant, true);

      final map = note.toMap();
      expect(map['isImportant'], 1);
      final fromMap = NoteModel.fromMap(map);
      expect(fromMap.course, 'Pemrograman Mobile');
      expect(fromMap.isImportant, true);
    });

    test('ScheduleModel fromJson/toJson dan fromMap/toMap bekerja akurat', () {
      const schedule = ScheduleModel(
        id: 2,
        course: 'Basis Data',
        day: 'Selasa',
        time: '10:00 - 12:00',
        room: 'R.304',
      );

      final fromJson = ScheduleModel.fromJson(schedule.toJson());
      expect(fromJson.course, 'Basis Data');
      expect(fromJson.day, 'Selasa');
      expect(fromJson.room, 'R.304');

      final fromMap = ScheduleModel.fromMap(schedule.toMap());
      expect(fromMap.time, '10:00 - 12:00');
    });

    test('TaskModel fromJson mendukung format JSONPlaceholder /todos', () {
      final task = TaskModel.fromJson({
        'id': 3,
        'title': 'Kumpulkan Laporan Praktikum',
        'completed': false,
      });

      expect(task.id, 3);
      expect(task.title, 'Kumpulkan Laporan Praktikum');
      expect(task.isDone, false);

      final json = task.toJson();
      expect(json['completed'], false);
      expect(json['isDone'], false);

      final fromMap = TaskModel.fromMap(task.toMap());
      expect(fromMap.title, task.title);
      expect(fromMap.isDone, false);
    });

    test('TaskModel.isApproachingDeadline mendeteksi tenggat <= 2 hari', () {
      final urgent = TaskModel(
        id: 1,
        title: 'Tugas Mendesak',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        isDone: false,
      );
      final completed = urgent.copyWith(isDone: true);
      final farAway = TaskModel(
        id: 2,
        title: 'Tugas Lama',
        dueDate: DateTime.now().add(const Duration(days: 7)),
        isDone: false,
      );

      expect(urgent.isApproachingDeadline, true);
      expect(completed.isApproachingDeadline, false);
      expect(farAway.isApproachingDeadline, false);
    });
  });
}
