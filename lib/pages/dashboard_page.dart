import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../state/account_state.dart';
import '../state/study_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_drawer.dart';

/// Halaman Dashboard: ringkasan jadwal hari ini & tugas mendekati tenggat.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = StudyPalette.of(context);
    final studyState = context.watch<StudyState>();
    final displayName =
        context.select<AccountState, String?>((s) => s.displayName)?.trim();
    final greetingName =
        (displayName != null && displayName.isNotEmpty) ? displayName : 'Mahasiswa';
    final todaySchedules = studyState.todaySchedules;
    final approachingTasks = studyState.approachingDeadlineTasks;
    final dateFormatted =
        DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now());

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('StudyPlanner'),
        actions: [
          IconButton(
            tooltip: 'Sinkronkan Tugas',
            onPressed: () => context.read<StudyState>().refreshTasks(),
            icon: const Icon(Icons.sync_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<StudyState>().refreshTasks(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Banner Sapaan
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: palette.heroGradient,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: palette.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, $greetingName!',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.cardText,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateFormatted,
                    style: TextStyle(
                      color: palette.cardMutedText,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Ringkasan Statistik
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Catatan',
                    value: '${studyState.allNotes.length}',
                    gradient: palette.noteGradient,
                    icon: Icons.auto_stories_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    label: 'Jadwal Hari Ini',
                    value: '${todaySchedules.length}',
                    gradient: palette.scheduleGradient,
                    icon: Icons.event_note_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    label: 'Tugas Aktif',
                    value: '${studyState.pendingTasksCount}',
                    gradient: palette.taskGradient,
                    icon: Icons.rocket_launch_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Seksi Jadwal Hari Ini
            Text(
              'Jadwal Kuliah Hari Ini (${studyState.todayDayName})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            if (todaySchedules.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: palette.scheduleGradient,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.cardBorder),
                ),
                child: Row(
                  children: [
                    Icon(Icons.weekend_rounded, color: palette.cardText),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Tidak ada jadwal kuliah hari ini. Gunakan waktu untuk mengulas catatan!',
                        style: TextStyle(color: palette.cardText),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...todaySchedules.map(
                (schedule) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: palette.scheduleGradient,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: palette.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.menu_book_rounded,
                        color: palette.cardText,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              schedule.course,
                              style: TextStyle(
                                color: palette.cardText,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${schedule.time} • ${schedule.room}',
                              style: TextStyle(
                                color: palette.cardMutedText,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 22),

            // Seksi Tugas Mendekati Tenggat
            Text(
              'Tugas Mendekati Tenggat',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            if (approachingTasks.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: palette.taskGradient,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.cardBorder),
                ),
                child: Row(
                  children: [
                    Icon(Icons.celebration_rounded, color: palette.cardText),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Belum ada tugas mendesak dalam 2 hari ke depan.',
                        style: TextStyle(color: palette.cardText),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...approachingTasks.take(5).map(
                    (task) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: palette.urgentGradient,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: palette.cardBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.local_fire_department_rounded,
                            color: palette.danger,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  task.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: palette.cardText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Tenggat: ${DateFormat('d MMM yyyy', 'id_ID').format(task.dueDate)}',
                                  style: TextStyle(
                                    color: palette.cardMutedText,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Checkbox(
                            value: task.isDone,
                            activeColor: Theme.of(context).colorScheme.primary,
                            shape: const CircleBorder(),
                            onChanged: (_) => context
                                .read<StudyState>()
                                .toggleTaskStatus(task),
                          ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.gradient,
    required this.icon,
  });

  final String label;
  final String value;
  final Gradient gradient;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final palette = StudyPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: palette.cardText, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: palette.cardText,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: palette.cardMutedText,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
