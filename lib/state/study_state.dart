import 'package:flutter/foundation.dart';

import '../models/note_model.dart';
import '../models/schedule_model.dart';
import '../models/task_model.dart';
import '../services/study_repository.dart';

/// ChangeNotifier untuk mengelola state Catatan, Jadwal, Tugas, dan Filter Mata Kuliah.
class StudyState extends ChangeNotifier {
  StudyState({
    StudyRepository? repository,
    String initialCourse = 'Semua',
  })  : _repository = repository ?? StudyRepository(),
        _selectedCourse = initialCourse;

  final StudyRepository _repository;

  List<NoteModel> _allNotes = [];
  List<NoteModel> _filteredNotes = [];
  List<ScheduleModel> _schedules = [];
  List<TaskModel> _tasks = [];

  String _selectedCourse;
  bool _isOfflineMode = false;
  String? _offlineMessage;
  bool _isLoadingLocal = false;

  Future<List<TaskModel>>? _tasksFuture;

  // ==================== GETTERS ====================

  List<NoteModel> get notes => _filteredNotes;
  List<NoteModel> get allNotes => _allNotes;
  List<ScheduleModel> get schedules => _schedules;
  List<TaskModel> get tasks => _tasks;
  String get selectedCourse => _selectedCourse;
  bool get isOfflineMode => _isOfflineMode;
  String? get offlineMessage => _offlineMessage;
  bool get isLoadingLocal => _isLoadingLocal;

  Future<List<TaskModel>> get tasksFuture {
    _tasksFuture ??= _loadTasksInternal();
    return _tasksFuture!;
  }

  /// Daftar mata kuliah unik untuk chip filter.
  List<String> get availableCourses {
    final courses = <String>{'Semua'};
    for (final note in _allNotes) {
      if (note.course.trim().isNotEmpty) {
        courses.add(note.course.trim());
      }
    }
    for (final schedule in _schedules) {
      if (schedule.course.trim().isNotEmpty) {
        courses.add(schedule.course.trim());
      }
    }
    return courses.toList();
  }

  /// Jadwal kuliah untuk hari ini.
  List<ScheduleModel> get todaySchedules {
    final todayName = _indonesianDayName(DateTime.now().weekday);
    return _schedules
        .where((s) => s.day.toLowerCase() == todayName.toLowerCase())
        .toList()
      ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
  }

  String get todayDayName => _indonesianDayName(DateTime.now().weekday);

  /// Tugas yang belum selesai dan mendekati tenggat (<= 2 hari).
  List<TaskModel> get approachingDeadlineTasks {
    return _tasks.where((t) => t.isApproachingDeadline).toList();
  }

  int get pendingTasksCount => _tasks.where((t) => !t.isDone).length;
  int get completedTasksCount => _tasks.where((t) => t.isDone).length;

  // ==================== INITIALIZATION ====================

  Future<void> initialize() async {
    _isLoadingLocal = true;
    notifyListeners();

    _allNotes = await _repository.getNotes();
    _schedules = await _repository.getSchedules();
    _applyCourseFilter();

    // Muat cache tugas lokal terlebih dahulu agar Dashboard langsung terisi,
    // lalu sinkronkan dengan API.
    _tasks = await _repository.getLocalTasks();
    _isLoadingLocal = false;
    notifyListeners();

    _tasksFuture = _loadTasksInternal();
  }

  // ==================== NOTES ====================

  void setCourseFilter(String course) {
    _selectedCourse = course;
    _applyCourseFilter();
    notifyListeners();
  }

  void _applyCourseFilter() {
    if (_selectedCourse == 'Semua') {
      _filteredNotes = List<NoteModel>.from(_allNotes);
    } else {
      _filteredNotes = _allNotes
          .where((n) => n.course.toLowerCase() == _selectedCourse.toLowerCase())
          .toList();
    }
  }

  Future<void> addNote(NoteModel note) async {
    await _repository.addNote(note);
    _allNotes = await _repository.getNotes();
    _applyCourseFilter();
    notifyListeners();
  }

  Future<void> updateNote(NoteModel note) async {
    await _repository.updateNote(note);
    _allNotes = await _repository.getNotes();
    _applyCourseFilter();
    notifyListeners();
  }

  Future<void> toggleNoteImportant(NoteModel note) async {
    await updateNote(note.copyWith(isImportant: !note.isImportant));
  }

  Future<void> deleteNote(int id) async {
    await _repository.deleteNote(id);
    _allNotes = await _repository.getNotes();
    _applyCourseFilter();
    notifyListeners();
  }

  // ==================== SCHEDULES ====================

  Future<void> addSchedule(ScheduleModel schedule) async {
    await _repository.addSchedule(schedule);
    _schedules = await _repository.getSchedules();
    notifyListeners();
  }

  Future<void> deleteSchedule(int id) async {
    await _repository.deleteSchedule(id);
    _schedules = await _repository.getSchedules();
    notifyListeners();
  }

  // ==================== TASKS (OFFLINE-FIRST) ====================

  Future<List<TaskModel>> _loadTasksInternal() async {
    final result = await _repository.fetchTasksOfflineFirst();
    _tasks = result.tasks;
    _isOfflineMode = result.isOffline;
    _offlineMessage = result.message;
    notifyListeners();
    return _tasks;
  }

  Future<void> refreshTasks() async {
    _tasksFuture = _loadTasksInternal();
    notifyListeners();
    await _tasksFuture;
  }

  Future<bool> createTask(TaskModel task) async {
    final result = await _repository.createTask(task);
    _tasks = await _repository.getLocalTasks();
    _tasksFuture = Future.value(_tasks);
    notifyListeners();
    return result.syncedToServer;
  }

  Future<void> toggleTaskStatus(TaskModel task) async {
    await _repository.toggleTaskStatus(task);
    _tasks = await _repository.getLocalTasks();
    _tasksFuture = Future.value(_tasks);
    notifyListeners();
  }

  Future<void> deleteTask(int id) async {
    await _repository.deleteTask(id);
    _tasks = await _repository.getLocalTasks();
    _tasksFuture = Future.value(_tasks);
    notifyListeners();
  }

  // ==================== CACHE ====================

  Future<void> resetLocalCache() async {
    await _repository.resetAllLocalData();
    _selectedCourse = 'Semua';
    await initialize();
  }

  String _indonesianDayName(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Senin';
      case DateTime.tuesday:
        return 'Selasa';
      case DateTime.wednesday:
        return 'Rabu';
      case DateTime.thursday:
        return 'Kamis';
      case DateTime.friday:
        return 'Jumat';
      case DateTime.saturday:
        return 'Sabtu';
      case DateTime.sunday:
      default:
        return 'Minggu';
    }
  }
}
