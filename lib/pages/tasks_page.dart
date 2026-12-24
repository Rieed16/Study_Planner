import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../state/study_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_drawer.dart';
import '../widgets/task_calendar.dart';
import 'create_task_page.dart';

/// Halaman daftar tugas dari REST API / SQLite dengan FutureBuilder.
class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = StudyPalette.of(context);
    final studyState = context.watch<StudyState>();

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Daftar Tugas'),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang dari Server',
            onPressed: () => context.read<StudyState>().refreshTasks(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          if (studyState.isOfflineMode)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: palette.taskCard,
              child: Row(
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    color: palette.cardText,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Mode Offline — Menampilkan data tersimpan dari SQLite.',
                      style: TextStyle(
                        color: palette.cardText,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: FutureBuilder<List<TaskModel>>(
              future: studyState.tasksFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    studyState.tasks.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Mengambil daftar tugas...'),
                      ],
                    ),
                  );
                }

                if (snapshot.hasError && studyState.tasks.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 48,
                            color: palette.danger,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Gagal memuat tugas.\n${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () =>
                                context.read<StudyState>().refreshTasks(),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final tasks = studyState.tasks.isNotEmpty
                    ? studyState.tasks
                    : (snapshot.data ?? []);

                return _TaskBoard(tasks: tasks);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreateTaskPage()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Tugas Baru'),
      ),
    );
  }
}

/// Kalender, pilihan Aktif/Selesai, dan daftar tugas.
class _TaskBoard extends StatefulWidget {
  const _TaskBoard({required this.tasks});

  final List<TaskModel> tasks;

  @override
  State<_TaskBoard> createState() => _TaskBoardState();
}

class _TaskBoardState extends State<_TaskBoard> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? _selectedDay;
  bool _showDone = false;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    // Perbarui countdown secara berkala.
    _timer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = _selectedDay;
    final inRange = [
      for (final task in widget.tasks)
        if (selected == null || DateUtils.isSameDay(task.deadline, selected))
          task,
    ];
    final active = inRange.where((t) => !t.isDone).toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
    final done = inRange.where((t) => t.isDone).toList()
      ..sort((a, b) => b.deadline.compareTo(a.deadline));
    final visible = _showDone ? done : active;

    return RefreshIndicator(
      onRefresh: () => context.read<StudyState>().refreshTasks(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          TaskCalendar(
            month: _month,
            selectedDay: selected,
            tasks: widget.tasks,
            onMonthChanged: (month) => setState(() => _month = month),
            // Ketuk tanggal yang sama untuk menampilkan semua tugas lagi.
            onDaySelected: (day) => setState(() {
              _selectedDay = DateUtils.isSameDay(day, selected) ? null : day;
            }),
          ),
          const SizedBox(height: 16),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: false,
                icon: const Icon(Icons.pending_actions_rounded),
                label: Text('Aktif (${active.length})'),
              ),
              ButtonSegment(
                value: true,
                icon: const Icon(Icons.task_alt_rounded),
                label: Text('Selesai (${done.length})'),
              ),
            ],
            selected: {_showDone},
            onSelectionChanged: (value) =>
                setState(() => _showDone = value.first),
          ),
          const SizedBox(height: 12),
          if (selected != null)
            Align(
              alignment: Alignment.centerLeft,
              child: InputChip(
                label: Text(
                  DateFormat('EEEE, d MMMM', 'id_ID').format(selected),
                ),
                onDeleted: () => setState(() => _selectedDay = null),
              ),
            ),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                _showDone
                    ? 'Belum ada tugas yang selesai.'
                    : 'Tidak ada tugas aktif.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            )
          else
            for (final task in visible)
              _TaskTile(key: ValueKey(task.id), task: task),
        ],
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({super.key, required this.task});

  final TaskModel task;

  Future<void> _toggle(BuildContext context) async {
    final state = context.read<StudyState>();
    final messenger = ScaffoldMessenger.of(context);
    final updated = task.copyWith(isDone: !task.isDone);
    await state.toggleTaskStatus(task);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text(
            updated.isDone
                ? 'Tugas dipindahkan ke Selesai.'
                : 'Tugas dikembalikan ke Aktif.',
          ),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () => state.toggleTaskStatus(updated),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final palette = StudyPalette.of(context);
    final isUrgent = task.isApproachingDeadline;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
      decoration: BoxDecoration(
        gradient: task.isDone
            ? palette.doneGradient
            : (isUrgent ? palette.urgentGradient : palette.taskGradient),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.cardBorder),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: task.isDone ? 'Tandai belum selesai' : 'Tandai selesai',
            onPressed: () => _toggle(context),
            icon: Icon(
              task.isDone
                  ? Icons.verified_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: task.isDone ? palette.success : palette.cardText,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    color: palette.cardText,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    decoration: task.isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('d MMM yyyy, HH:mm', 'id_ID')
                      .format(task.deadline),
                  style: TextStyle(
                    color: palette.cardMutedText,
                    fontSize: 12,
                  ),
                ),
                if (!task.isDone) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: palette.chipSurface.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.hourglass_bottom_rounded,
                          size: 14,
                          color: isUrgent ? palette.danger : palette.cardText,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            task.countdownLabel(DateTime.now()),
                            style: TextStyle(
                              color: palette.cardText,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (task.id != null)
            IconButton(
              tooltip: 'Hapus Tugas',
              icon: Icon(
                Icons.delete_outline_rounded,
                color: palette.cardText,
              ),
              onPressed: () =>
                  context.read<StudyState>().deleteTask(task.id!),
            ),
        ],
      ),
    );
  }
}
