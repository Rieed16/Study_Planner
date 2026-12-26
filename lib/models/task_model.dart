/// Model data untuk Tugas Kuliah.
class TaskModel {
  final int? id;
  final String title;
  final DateTime dueDate;
  final bool isDone;

  const TaskModel({
    this.id,
    required this.title,
    required this.dueDate,
    this.isDone = false,
  });

  /// Mengonversi JSON dari REST API (mendukung id int maupun String dari MockAPI).
  factory TaskModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final int? parsedId = rawId is int
        ? rawId
        : (rawId != null ? int.tryParse(rawId.toString()) : null);

    final rawDueDate = json['dueDate'];
    final DateTime dueDate;
    if (rawDueDate != null && rawDueDate.toString().isNotEmpty) {
      dueDate = DateTime.tryParse(rawDueDate.toString()) ??
          DateTime.now().add(const Duration(days: 2));
    } else {
      final offsetDays = ((parsedId ?? 1) % 5) + 1;
      dueDate = DateTime.now().add(Duration(days: offsetDays));
    }

    final rawDone = json['isDone'] ?? json['completed'] ?? false;
    final bool isDone = rawDone is bool
        ? rawDone
        : rawDone.toString().toLowerCase() == 'true' || rawDone == 1;

    return TaskModel(
      id: parsedId,
      title: json['title']?.toString() ?? '',
      dueDate: dueDate,
      isDone: isDone,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'dueDate': dueDate.toIso8601String(),
      'isDone': isDone,
      'completed': isDone,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      dueDate: DateTime.tryParse(map['dueDate'] as String? ?? '') ??
          DateTime.now().add(const Duration(days: 1)),
      isDone: (map['isDone'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'dueDate': dueDate.toIso8601String(),
      'isDone': isDone ? 1 : 0,
    };
  }

  /// Menandai tugas yang belum selesai dan tenggatnya <= 2 hari lagi.
  bool get isApproachingDeadline {
    if (isDone) return false;
    final now = DateTime.now();
    final diff = dueDate.difference(DateTime(now.year, now.month, now.day));
    return diff.inDays <= 2;
  }

  /// Tenggat efektif. Tugas yang hanya punya tanggal (jam 00:00) dianggap
  /// berakhir pukul 23:59 di hari tersebut.
  DateTime get deadline => dueDate.hour == 0 && dueDate.minute == 0
      ? DateTime(dueDate.year, dueDate.month, dueDate.day, 23, 59)
      : dueDate;

  /// Hitung mundur dalam hari dan jam.
  String countdownLabel(DateTime now) {
    final diff = deadline.difference(now);
    final late = diff.isNegative;
    final totalHours = diff.abs().inHours;
    if (totalHours == 0) {
      return late ? 'Baru saja lewat' : 'Kurang dari 1 jam lagi';
    }
    final time = '${totalHours ~/ 24} hari ${totalHours % 24} jam';
    return late ? 'Terlambat $time' : '$time lagi';
  }

  TaskModel copyWith({
    int? id,
    String? title,
    DateTime? dueDate,
    bool? isDone,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      isDone: isDone ?? this.isDone,
    );
  }
}
