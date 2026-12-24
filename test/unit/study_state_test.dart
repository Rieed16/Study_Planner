import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/models/task_model.dart';
import 'package:study_planner/state/study_state.dart';

import '../helpers/fakes.dart';

void main() {
  group('StudyState Unit Tests', () {
    test('initialize memuat catatan, jadwal, dan tugas dari repository', () async {
      final repo = FakeStudyRepository();
      final state = StudyState(repository: repo);

      await state.initialize();
      await state.tasksFuture;

      expect(state.allNotes.length, 2);
      expect(state.schedules.length, 1);
      expect(state.tasks.length, 1);
      expect(state.isOfflineMode, false);
    });

    test('setCourseFilter menyaring catatan berdasarkan mata kuliah', () async {
      final repo = FakeStudyRepository();
      final state = StudyState(repository: repo);
      await state.initialize();

      state.setCourseFilter('Basis Data');
      expect(state.notes.length, 1);
      expect(state.notes.first.title, 'Normalisasi 3NF');

      state.setCourseFilter('Semua');
      expect(state.notes.length, 2);
    });

    test('createTask menambah tugas baru dan memperbarui jumlah tugas aktif', () async {
      final repo = FakeStudyRepository();
      final state = StudyState(repository: repo);
      await state.initialize();

      final synced = await state.createTask(
        TaskModel(
          title: 'Buat Unit Test',
          dueDate: DateTime.now().add(const Duration(days: 2)),
        ),
      );

      expect(synced, true);
      expect(state.tasks.length, 2);
      expect(state.pendingTasksCount, 2);
    });

    test('toggleTaskStatus mengubah status selesai dan hitungan tugas', () async {
      final repo = FakeStudyRepository();
      final state = StudyState(repository: repo);
      await state.initialize();

      final firstTask = state.tasks.first;
      expect(state.completedTasksCount, 0);

      await state.toggleTaskStatus(firstTask);
      expect(state.completedTasksCount, 1);
      expect(state.pendingTasksCount, 0);
    });
  });
}
