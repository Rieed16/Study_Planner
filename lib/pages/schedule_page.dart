import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/schedule_model.dart';
import '../state/study_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_drawer.dart';

/// Halaman daftar jadwal kuliah offline-first dengan fitur tambah jadwal.
class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

  static const List<String> _daysOfWeek = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
  ];

  /// Mengelompokkan per hari (Senin lebih dulu), kelas terpagi di atas.
  static Map<String, List<ScheduleModel>> _groupByDay(
    List<ScheduleModel> schedules,
  ) {
    int dayOrder(String day) {
      final index = _daysOfWeek.indexOf(day);
      return index == -1 ? _daysOfWeek.length : index;
    }

    final sorted = List<ScheduleModel>.of(schedules)
      ..sort((a, b) {
        final byDay = dayOrder(a.day).compareTo(dayOrder(b.day));
        return byDay != 0 ? byDay : a.startMinutes.compareTo(b.startMinutes);
      });

    final groups = <String, List<ScheduleModel>>{};
    for (final item in sorted) {
      groups.putIfAbsent(item.day, () => []).add(item);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final studyState = context.watch<StudyState>();
    final groups = _groupByDay(studyState.schedules);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Jadwal Kuliah'),
      ),
      body: groups.isEmpty
          ? Center(
              child: Text(
                'Belum ada jadwal kuliah tersimpan.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              children: [
                for (final entry in groups.entries) ...[
                  _DayHeader(
                    day: entry.key,
                    count: entry.value.length,
                    isToday: entry.key == studyState.todayDayName,
                  ),
                  for (final item in entry.value) _ScheduleTile(item: item),
                  const SizedBox(height: 12),
                ],
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddScheduleDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Jadwal'),
      ),
    );
  }

  Future<void> _showAddScheduleDialog(BuildContext context) async {
    final courseController = TextEditingController();
    final timeController = TextEditingController(text: '08:00 - 10:00');
    final roomController = TextEditingController();
    String selectedDay = _daysOfWeek.first;
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Tambah Jadwal Kuliah',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: courseController,
                        decoration: const InputDecoration(
                          labelText: 'Mata Kuliah',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Mata kuliah wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedDay,
                        decoration: const InputDecoration(labelText: 'Hari'),
                        items: _daysOfWeek
                            .map(
                              (day) => DropdownMenuItem(
                                value: day,
                                child: Text(day),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setModalState(() => selectedDay = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: timeController,
                        decoration: const InputDecoration(
                          labelText: 'Jam (contoh: 08:00 - 10:00)',
                        ),
                        validator: (v) => _normalizeTime(v ?? '') == null
                            ? 'Gunakan format 08:00 - 10:00'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: roomController,
                        decoration: const InputDecoration(
                          labelText: 'Ruang / Lab',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Ruang wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final schedule = ScheduleModel(
                            course: courseController.text.trim(),
                            day: selectedDay,
                            time: _normalizeTime(timeController.text)!,
                            room: roomController.text.trim(),
                          );
                          await context
                              .read<StudyState>()
                              .addSchedule(schedule);
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                        },
                        child: const Text('Simpan Jadwal'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Merapikan "8.00-10.00" menjadi "08:00 - 10:00".
/// Mengembalikan null jika formatnya salah atau jam selesai tidak setelah mulai.
String? _normalizeTime(String input) {
  final match = RegExp(
    r'^\s*(\d{1,2})[:.](\d{2})\s*[-–]\s*(\d{1,2})[:.](\d{2})\s*$',
  ).firstMatch(input);
  if (match == null) return null;

  final v = [for (var i = 1; i <= 4; i++) int.parse(match.group(i)!)];
  if (v[0] > 23 || v[2] > 23 || v[1] > 59 || v[3] > 59) return null;
  if (v[2] * 60 + v[3] <= v[0] * 60 + v[1]) return null;

  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(v[0])}:${two(v[1])} - ${two(v[2])}:${two(v[3])}';
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.day,
    required this.count,
    required this.isToday,
  });

  final String day;
  final int count;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = StudyPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(day, style: theme.textTheme.titleLarge),
          if (isToday) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                gradient: palette.heroGradient,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: palette.cardBorder),
              ),
              child: Text(
                'Hari ini',
                style: TextStyle(
                  color: palette.cardText,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          const Spacer(),
          Text('$count kelas', style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _ScheduleTile extends StatelessWidget {
  const _ScheduleTile({required this.item});

  final ScheduleModel item;

  @override
  Widget build(BuildContext context) {
    final palette = StudyPalette.of(context);
    final parts = item.time.split(RegExp(r'\s*[-–]\s*'));
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: palette.scheduleGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 68,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(
              color: palette.chipSurface.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  parts.first,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.cardText,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                if (parts.length > 1)
                  Text(
                    parts[1],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: palette.cardMutedText,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.course,
                  style: TextStyle(
                    color: palette.cardText,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.room,
                  style: TextStyle(
                    color: palette.cardMutedText,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (item.id != null)
            IconButton(
              tooltip: 'Hapus Jadwal',
              icon: Icon(
                Icons.delete_outline_rounded,
                color: palette.cardText,
              ),
              onPressed: () =>
                  context.read<StudyState>().deleteSchedule(item.id!),
            ),
        ],
      ),
    );
  }
}
