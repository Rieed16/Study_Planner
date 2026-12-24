/// Model data untuk Jadwal Kuliah.
class ScheduleModel {
  final int? id;
  final String course;
  final String day;
  final String time;
  final String room;

  const ScheduleModel({
    this.id,
    required this.course,
    required this.day,
    required this.time,
    required this.room,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['id'] as int?,
      course: json['course'] as String? ?? '',
      day: json['day'] as String? ?? '',
      time: json['time'] as String? ?? '',
      room: json['room'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'course': course,
      'day': day,
      'time': time,
      'room': room,
    };
  }

  factory ScheduleModel.fromMap(Map<String, dynamic> map) {
    return ScheduleModel(
      id: map['id'] as int?,
      course: map['course'] as String? ?? '',
      day: map['day'] as String? ?? '',
      time: map['time'] as String? ?? '',
      room: map['room'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'course': course,
      'day': day,
      'time': time,
      'room': room,
    };
  }

  /// Jam mulai dalam menit sejak 00:00, untuk mengurutkan jadwal.
  /// Jam yang tidak terbaca ditaruh paling akhir.
  int get startMinutes {
    final match = RegExp(r'(\d{1,2})[:.](\d{2})').firstMatch(time);
    if (match == null) return 24 * 60;
    return int.parse(match.group(1)!) * 60 + int.parse(match.group(2)!);
  }

  ScheduleModel copyWith({
    int? id,
    String? course,
    String? day,
    String? time,
    String? room,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      course: course ?? this.course,
      day: day ?? this.day,
      time: time ?? this.time,
      room: room ?? this.room,
    );
  }
}
