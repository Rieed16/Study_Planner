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

  /// Mengonversi JSON dari REST API (mendukung format JSONPlaceholder /todos).
  factory TaskModel.fromJson(Map<String, dynamic> json) {
    final parsedId = json['id'] as int?;
    final rawDueDate = json['dueDate'];
    final DateTime dueDate;
    if (rawDueDate != null && rawDueDate.toString().isNotEmpty) {
      dueDate = DateTime.tryParse(rawDueDate.toString()) ??
          DateTime.now().add(const Duration(days: 2));
    } else {
      // Simulasi tenggat waktu untuk data JSONPlaceholder /todos
      final offsetDays = ((parsedId ?? 1) % 5) + 1;
      dueDate = DateTime.now().add(Duration(days: offsetDays));
    }

    return TaskModel(
      id: parsedId,
      title: json['title'] as String? ?? '',
      dueDate: dueDate,
      isDone: (json['isDone'] ?? json['completed'] ?? false) as bool,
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
