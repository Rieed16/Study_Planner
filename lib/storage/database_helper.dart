import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/note_model.dart';
import '../models/schedule_model.dart';
import '../models/task_model.dart';

/// Helper SQLite dengan operasi CRUD terparameterisasi (where & whereArgs).
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _databaseName = 'study_planner.db';
  static const int _databaseVersion = 1;

  static const String tableNotes = 'notes';
  static const String tableSchedules = 'schedules';
  static const String tableTasks = 'tasks';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);
    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableNotes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        course TEXT NOT NULL,
        isImportant INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableSchedules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course TEXT NOT NULL,
        day TEXT NOT NULL,
        time TEXT NOT NULL,
        room TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableTasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        dueDate TEXT NOT NULL,
        isDone INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await _seedInitialData(db);
  }

  Future<void> _seedInitialData(Database db) async {
    final seedSchedules = [
      const ScheduleModel(
        course: 'Pemrograman Mobile',
        day: 'Senin',
        time: '08:00 - 10:30',
        room: 'Lab Komputer 2',
      ),
      const ScheduleModel(
        course: 'Basis Data Lanjut',
        day: 'Selasa',
        time: '10:00 - 12:30',
        room: 'Ruang R.304',
      ),
      const ScheduleModel(
        course: 'Rekayasa Perangkat Lunak',
        day: 'Rabu',
        time: '13:00 - 15:30',
        room: 'Ruang R.201',
      ),
      const ScheduleModel(
        course: 'Kecerdasan Buatan',
        day: 'Kamis',
        time: '08:30 - 11:00',
        room: 'Lab AI Lt. 3',
      ),
      const ScheduleModel(
        course: 'Pemrograman Mobile',
        day: 'Jumat',
        time: '09:00 - 11:30',
        room: 'Lab Mobile 1',
      ),
    ];

    for (final schedule in seedSchedules) {
      await db.insert(tableSchedules, schedule.toMap());
    }

    final seedNotes = [
      const NoteModel(
        title: 'State Management Provider',
        content:
            'Gunakan MultiProvider di atas MaterialApp. Pisahkan UI dari business logic dengan ChangeNotifier, lalu pakai context.watch atau Selector untuk rebuild selektif.',
        course: 'Pemrograman Mobile',
        isImportant: true,
      ),
      const NoteModel(
        title: 'Normalisasi & Indexing SQLite',
        content:
            'Selalu gunakan parameterized query (where dan whereArgs) untuk mencegah SQL injection saat melakukan query atau update di SQLite.',
        course: 'Basis Data Lanjut',
        isImportant: true,
      ),
      const NoteModel(
        title: 'Arsitektur Offline-First',
        content:
            'Repository mengambil data dari REST API terlebih dahulu, lalu menyimpannya ke cache lokal SQLite agar tetap bisa diakses saat offline.',
        course: 'Rekayasa Perangkat Lunak',
        isImportant: false,
      ),
      const NoteModel(
        title: 'Algoritma A* Search',
        content:
            'Heuristik h(n) harus admissible agar A* menjamin solusi optimal pada pencarian jalur terpendek.',
        course: 'Kecerdasan Buatan',
        isImportant: false,
      ),
    ];

    for (final note in seedNotes) {
      await db.insert(tableNotes, note.toMap());
    }
  }

  // ==================== CRUD NOTES ====================

  Future<int> insertNote(NoteModel note) async {
    final db = await database;
    return db.insert(
      tableNotes,
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<NoteModel>> getNotes({String? course}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps;
    if (course != null && course != 'Semua') {
      maps = await db.query(
        tableNotes,
        where: 'course = ?',
        whereArgs: [course],
        orderBy: 'isImportant DESC, id DESC',
      );
    } else {
      maps = await db.query(
        tableNotes,
        orderBy: 'isImportant DESC, id DESC',
      );
    }
    return maps.map(NoteModel.fromMap).toList();
  }

  Future<int> updateNote(NoteModel note) async {
    final db = await database;
    return db.update(
      tableNotes,
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    return db.delete(
      tableNotes,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== CRUD SCHEDULES ====================

  Future<int> insertSchedule(ScheduleModel schedule) async {
    final db = await database;
    return db.insert(
      tableSchedules,
      schedule.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ScheduleModel>> getSchedules({String? day}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps;
    if (day != null && day.isNotEmpty) {
      maps = await db.query(
        tableSchedules,
        where: 'day = ?',
        whereArgs: [day],
        orderBy: 'time ASC',
      );
    } else {
      maps = await db.query(
        tableSchedules,
        orderBy: 'id ASC',
      );
    }
    return maps.map(ScheduleModel.fromMap).toList();
  }

  Future<int> updateSchedule(ScheduleModel schedule) async {
    final db = await database;
    return db.update(
      tableSchedules,
      schedule.toMap(),
      where: 'id = ?',
      whereArgs: [schedule.id],
    );
  }

  Future<int> deleteSchedule(int id) async {
    final db = await database;
    return db.delete(
      tableSchedules,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== CRUD TASKS ====================

  Future<int> insertTask(TaskModel task) async {
    final db = await database;
    return db.insert(
      tableTasks,
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertTasksFromApi(List<TaskModel> tasks) async {
    final db = await database;
    final existing = await getTasks();
    final existingById = {for (final t in existing) if (t.id != null) t.id!: t};

    final batch = db.batch();
    for (final task in tasks) {
      final local = task.id != null ? existingById[task.id!] : null;
      // Pertahankan status isDone lokal jika sudah ditandai pengguna
      final merged = local != null ? task.copyWith(isDone: local.isDone) : task;
      batch.insert(
        tableTasks,
        merged.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<TaskModel>> getTasks() async {
    final db = await database;
    final maps = await db.query(
      tableTasks,
      orderBy: 'isDone ASC, dueDate ASC',
    );
    return maps.map(TaskModel.fromMap).toList();
  }

  Future<int> updateTask(TaskModel task) async {
    final db = await database;
    return db.update(
      tableTasks,
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return db.delete(
      tableTasks,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== CACHE MANAGEMENT ====================

  Future<void> clearTasksCache() async {
    final db = await database;
    await db.delete(tableTasks);
  }

  Future<void> resetAllData() async {
    final db = await database;
    await db.delete(tableTasks);
    await db.delete(tableNotes);
    await db.delete(tableSchedules);
    await _seedInitialData(db);
  }
}
