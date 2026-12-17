import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/schedule_model.dart';
import '../state/study_state.dart';
import '../theme/app_colors.dart';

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

  @override
  Widget build(BuildContext context) {
    final schedules = context.watch<StudyState>().schedules;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Kuliah'),
      ),
      body: schedules.isEmpty
          ? Center(
              child: Text(
                'Belum ada jadwal kuliah tersimpan.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: schedules.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = schedules[index];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.pastelCyan,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 68,
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.lightSurface.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          item.day,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.course,
                              style: const TextStyle(
                                color: AppColors.textDark,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${item.time} • ${item.room}',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (item.id != null)
                        IconButton(
                          tooltip: 'Hapus Jadwal',
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.textDark,
                          ),
                          onPressed: () => context
                              .read<StudyState>()
                              .deleteSchedule(item.id!),
                        ),
                    ],
                  ),
                );
              },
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
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Jam wajib diisi'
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
                            time: timeController.text.trim(),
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
