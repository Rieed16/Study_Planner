/// Model data untuk Catatan Kuliah.
class NoteModel {
  final int? id;
  final String title;
  final String content;
  final String course;
  final bool isImportant;

  const NoteModel({
    this.id,
    required this.title,
    required this.content,
    required this.course,
    this.isImportant = false,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] as int?,
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      course: json['course'] as String? ?? 'Umum',
      isImportant: json['isImportant'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'content': content,
      'course': course,
      'isImportant': isImportant,
    };
  }

  factory NoteModel.fromMap(Map<String, dynamic> map) {
    return NoteModel(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      course: map['course'] as String? ?? 'Umum',
      isImportant: (map['isImportant'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'content': content,
      'course': course,
      'isImportant': isImportant ? 1 : 0,
    };
  }

  NoteModel copyWith({
    int? id,
    String? title,
    String? content,
    String? course,
    bool? isImportant,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      course: course ?? this.course,
      isImportant: isImportant ?? this.isImportant,
    );
  }
}
