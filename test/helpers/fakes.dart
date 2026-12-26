import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:study_planner/messaging/messaging_service.dart';
import 'package:study_planner/models/note_model.dart';
import 'package:study_planner/models/schedule_model.dart';
import 'package:study_planner/models/task_model.dart';
import 'package:study_planner/services/auth_service.dart';
import 'package:study_planner/services/profile_service.dart';
import 'package:study_planner/services/study_repository.dart';
import 'package:study_planner/storage/settings_storage.dart';

class FakeUser implements User {
  FakeUser({
    required this.uid,
    this.email,
    this.displayName,
  });

  @override
  final String uid;

  @override
  final String? email;

  @override
  String? displayName;

  @override
  Future<void> updateDisplayName(String? value) async {
    displayName = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeUserCredential implements UserCredential {
  FakeUserCredential(this.user);

  @override
  final User? user;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuthService extends AuthService {
  FakeAuthService({User? initialUser}) : _currentUser = initialUser;

  final _controller = StreamController<User?>.broadcast();
  User? _currentUser;
  String? failWithCode;
  int signInCount = 0;
  int registerCount = 0;
  int signOutCount = 0;
  int resetCount = 0;

  @override
  User? get currentUser => _currentUser;

  @override
  Stream<User?> authStateChanges() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    signInCount++;
    if (failWithCode != null) {
      throw FirebaseAuthException(code: failWithCode!);
    }
    _currentUser = FakeUser(uid: 'uid-123', email: email, displayName: 'Budi');
    _controller.add(_currentUser);
    return FakeUserCredential(_currentUser);
  }

  @override
  Future<UserCredential> register({
    required String email,
    required String password,
  }) async {
    registerCount++;
    if (failWithCode != null) {
      throw FirebaseAuthException(code: failWithCode!);
    }
    _currentUser = FakeUser(uid: 'uid-new', email: email);
    _controller.add(_currentUser);
    return FakeUserCredential(_currentUser);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    resetCount++;
    if (failWithCode != null) {
      throw FirebaseAuthException(code: failWithCode!);
    }
  }

  @override
  Future<void> signOut() async {
    signOutCount++;
    _currentUser = null;
    _controller.add(null);
  }

  void dispose() {
    _controller.close();
  }
}

class FakeProfileService extends ProfileService {
  final Map<String, Map<String, dynamic>> store = {};

  @override
  Future<void> saveProfile({
    required String uid,
    required String email,
    String? displayName,
    String? fcmToken,
  }) async {
    final existing = store[uid] ?? {};
    store[uid] = {
      ...existing,
      'uid': uid,
      'email': email,
      'displayName': ?displayName,
      'fcmToken': ?fcmToken,
    };
  }

  @override
  Future<Map<String, dynamic>?> getProfile(String uid) async {
    return store[uid];
  }

  @override
  Future<void> updateFcmToken(String uid, String token) async {
    final existing = store[uid] ?? {};
    store[uid] = {...existing, 'fcmToken': token};
  }
}

class FakeMessagingService extends MessagingService {
  FakeMessagingService({this.token = 'fake-fcm-token'});

  final String? token;

  @override
  Future<String?> getToken() async => token;
}

class FakeSettingsStorage extends SettingsStorage {
  bool darkMode = false;
  String lastCourse = 'Semua';
  String themePreset = 'pastel';

  @override
  Future<bool> getIsDarkMode() async => darkMode;

  @override
  Future<void> setIsDarkMode(bool value) async {
    darkMode = value;
  }

  @override
  Future<String> getLastCourse() async => lastCourse;

  @override
  Future<void> setLastCourse(String course) async {
    lastCourse = course;
  }

  @override
  Future<String> getThemePreset() async => themePreset;

  @override
  Future<void> setThemePreset(String preset) async {
    themePreset = preset;
  }

  @override
  Future<void> clearAll() async {
    darkMode = false;
    lastCourse = 'Semua';
    themePreset = 'pastel';
  }
}

class FakeStudyRepository extends StudyRepository {
  FakeStudyRepository({
    List<NoteModel>? initialNotes,
    List<ScheduleModel>? initialSchedules,
    List<TaskModel>? initialTasks,
    this.isOffline = false,
  })  : _notes = initialNotes ??
            [
              const NoteModel(
                id: 1,
                title: 'Provider Dasar',
                content: 'MultiProvider & ChangeNotifier',
                course: 'Pemrograman Mobile',
                isImportant: true,
              ),
              const NoteModel(
                id: 2,
                title: 'Normalisasi 3NF',
                content: 'Hindari dependensi transitif',
                course: 'Basis Data',
                isImportant: false,
              ),
            ],
        _schedules = initialSchedules ??
            [
              const ScheduleModel(
                id: 1,
                course: 'Pemrograman Mobile',
                day: 'Senin',
                time: '08:00 - 10:00',
                room: 'Lab 2',
              ),
            ],
        _tasks = initialTasks ??
            [
              TaskModel(
                id: 1,
                title: 'Tugas API',
                dueDate: DateTime.now().add(const Duration(days: 1)),
                isDone: false,
              ),
            ];

  final List<NoteModel> _notes;
  final List<ScheduleModel> _schedules;
  final List<TaskModel> _tasks;
  bool isOffline;
  int _nextId = 100;

  @override
  Future<TaskFetchResult> fetchTasksOfflineFirst() async {
    return TaskFetchResult(
      tasks: List<TaskModel>.from(_tasks),
      isOffline: isOffline,
      message: isOffline ? 'Mode Offline' : null,
    );
  }

  @override
  Future<List<TaskModel>> getLocalTasks() async {
    return List<TaskModel>.from(_tasks);
  }

  @override
  Future<({TaskModel task, bool syncedToServer})> createTask(
    TaskModel task,
  ) async {
    final created = task.copyWith(id: _nextId++);
    _tasks.add(created);
    return (task: created, syncedToServer: !isOffline);
  }

  @override
  Future<void> toggleTaskStatus(TaskModel task) async {
    final idx = _tasks.indexWhere((t) => t.id == task.id);
    if (idx != -1) {
      _tasks[idx] = task.copyWith(isDone: !task.isDone);
    }
  }

  @override
  Future<void> deleteTask(int id) async {
    _tasks.removeWhere((t) => t.id == id);
  }

  @override
  Future<List<NoteModel>> getNotes({String? course}) async {
    if (course != null && course != 'Semua') {
      return _notes.where((n) => n.course == course).toList();
    }
    return List<NoteModel>.from(_notes);
  }

  @override
  Future<NoteModel> addNote(NoteModel note) async {
    final created = note.copyWith(id: _nextId++);
    _notes.add(created);
    return created;
  }

  @override
  Future<void> updateNote(NoteModel note) async {
    final idx = _notes.indexWhere((n) => n.id == note.id);
    if (idx != -1) _notes[idx] = note;
  }

  @override
  Future<void> deleteNote(int id) async {
    _notes.removeWhere((n) => n.id == id);
  }

  @override
  Future<List<ScheduleModel>> getSchedules({String? day}) async {
    return List<ScheduleModel>.from(_schedules);
  }

  @override
  Future<ScheduleModel> addSchedule(ScheduleModel schedule) async {
    final created = schedule.copyWith(id: _nextId++);
    _schedules.add(created);
    return created;
  }

  @override
  Future<void> deleteSchedule(int id) async {
    _schedules.removeWhere((s) => s.id == id);
  }

  @override
  Future<void> resetAllLocalData() async {
    _notes.clear();
    _schedules.clear();
    _tasks.clear();
  }
}
