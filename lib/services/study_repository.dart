import '../models/note_model.dart';
import '../models/schedule_model.dart';
import '../models/task_model.dart';
import '../storage/database_helper.dart';
import 'api_service.dart';

/// Hasil pengambilan data tugas beserta status koneksi (online/offline).
class TaskFetchResult {
  final List<TaskModel> tasks;
  final bool isOffline;
  final String? message;

  const TaskFetchResult({
    required this.tasks,
    required this.isOffline,
    this.message,
  });
}

/// Repository pola offline-first: menggabungkan REST API dan SQLite.
/// Siap diperluas dengan sinkronisasi Firebase Firestore & FCM pada Minggu 2.
class StudyRepository {
  StudyRepository({
    ApiService? apiService,
    DatabaseHelper? databaseHelper,
  })  : _apiService = apiService ?? ApiService(),
        _db = databaseHelper ?? DatabaseHelper.instance;

  final ApiService _apiService;
  final DatabaseHelper _db;

  // ==================== TASKS (OFFLINE-FIRST) ====================

  Future<TaskFetchResult> fetchTasksOfflineFirst() async {
    try {
      final remoteTasks = await _apiService.fetchTasks();
      await _db.upsertTasksFromApi(remoteTasks);
      final localTasks = await _db.getTasks();
      return TaskFetchResult(
        tasks: localTasks,
        isOffline: false,
      );
    } catch (e) {
      final cachedTasks = await _db.getTasks();
      return TaskFetchResult(
        tasks: cachedTasks,
        isOffline: true,
        message: e.toString(),
      );
    }
  }

  Future<List<TaskModel>> getLocalTasks() => _db.getTasks();

  Future<({TaskModel task, bool syncedToServer})> createTask(
    TaskModel task,
  ) async {
    try {
      final createdRemote = await _apiService.createTask(task);
      // JSONPlaceholder selalu mengembalikan id 201 untuk POST baru;
      // simpan tanpa memaksa id=201 agar beberapa tugas baru tidak saling menimpa di SQLite.
      final localId = await _db.insertTask(
        createdRemote.copyWith(id: null),
      );
      return (
        task: createdRemote.copyWith(id: localId),
        syncedToServer: true,
      );
    } catch (_) {
      final localId = await _db.insertTask(task);
      return (
        task: task.copyWith(id: localId),
        syncedToServer: false,
      );
    }
  }

  Future<void> toggleTaskStatus(TaskModel task) async {
    await _db.updateTask(task.copyWith(isDone: !task.isDone));
  }

  Future<void> deleteTask(int id) async {
    await _db.deleteTask(id);
  }

  // ==================== NOTES (SQLITE + SIAP FIRESTORE) ====================

  Future<List<NoteModel>> getNotes({String? course}) {
    return _db.getNotes(course: course);
  }

  Future<NoteModel> addNote(NoteModel note) async {
    final id = await _db.insertNote(note);
    return note.copyWith(id: id);
  }

  Future<void> updateNote(NoteModel note) async {
    await _db.updateNote(note);
  }

  Future<void> deleteNote(int id) async {
    await _db.deleteNote(id);
  }

  // ==================== SCHEDULES (SQLITE + SIAP FIRESTORE) ====================

  Future<List<ScheduleModel>> getSchedules({String? day}) {
    return _db.getSchedules(day: day);
  }

  Future<ScheduleModel> addSchedule(ScheduleModel schedule) async {
    final id = await _db.insertSchedule(schedule);
    return schedule.copyWith(id: id);
  }

  Future<void> deleteSchedule(int id) async {
    await _db.deleteSchedule(id);
  }

  // ==================== CACHE ====================

  Future<void> clearTasksCache() => _db.clearTasksCache();

  Future<void> resetAllLocalData() => _db.resetAllData();
}
