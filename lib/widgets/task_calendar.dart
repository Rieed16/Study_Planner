import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task_model.dart';
import '../theme/app_colors.dart';

/// Kalender bulanan (Senin sebagai hari pertama) dengan penanda tugas.
class TaskCalendar extends StatelessWidget {
  const TaskCalendar({
    super.key,
    required this.month,
    required this.selectedDay,
    required this.tasks,
    required this.onMonthChanged,
    required this.onDaySelected,
  });

  final DateTime month;
  final DateTime? selectedDay;
  final List<TaskModel> tasks;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDaySelected;

  static const _weekdays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  void _shift(int offset) =>
      onMonthChanged(DateTime(month.year, month.month + offset));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = StudyPalette.of(context);
    final leading = DateTime(month.year, month.month).weekday - 1;
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final rows = ((leading + days) / 7).ceil();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(gradient: palette.heroGradient),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: IconTheme(
              data: IconThemeData(color: palette.cardText),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Bulan sebelumnya',
                    onPressed: () => _shift(-1),
                    icon: Icon(
                      Icons.chevron_left_rounded,
                      color: palette.cardText,
                    ),
                  ),
                  Expanded(
                    // Ketuk nama bulan untuk kembali ke bulan ini.
                    child: TextButton(
                      onPressed: () {
                        final now = DateTime.now();
                        onMonthChanged(DateTime(now.year, now.month));
                      },
                      child: Text(
                        DateFormat('MMMM yyyy', 'id_ID').format(month),
                        style: TextStyle(
                          color: palette.cardText,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Bulan berikutnya',
                    onPressed: () => _shift(1),
                    icon: Icon(
                      Icons.chevron_right_rounded,
                      color: palette.cardText,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
            child: Column(
              children: [
                Row(
                  children: [
                    for (final name in _weekdays)
                      Expanded(
                        child: Text(
                          name,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Column(
                    key: ValueKey(month),
                    children: [
                      for (var row = 0; row < rows; row++)
                        Row(
                          children: [
                            for (var col = 0; col < 7; col++)
                              Expanded(
                                child: _buildDay(
                                  context,
                                  row * 7 + col - leading + 1,
                                  days,
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDay(BuildContext context, int day, int daysInMonth) {
    if (day < 1 || day > daysInMonth) return const SizedBox(height: 46);

    final date = DateTime(month.year, month.month, day);
    final dayTasks = [
      for (final task in tasks)
        if (DateUtils.isSameDay(task.deadline, date)) task,
    ];
    final pending = dayTasks.where((t) => !t.isDone).toList();
    final isSelected = DateUtils.isSameDay(date, selectedDay);
    final isToday = DateUtils.isSameDay(date, DateTime.now());
    final palette = StudyPalette.of(context);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    // Merah: mendesak, oranye: masih aktif, hijau: semua selesai.
    final Color? marker = dayTasks.isEmpty
        ? null
        : pending.isEmpty
            ? palette.success
            : pending.any((t) => t.isApproachingDeadline)
                ? palette.danger
                : palette.warning;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$day, ${dayTasks.length} tugas',
      excludeSemantics: true,
      onTap: () => onDaySelected(date),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => onDaySelected(date),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 46,
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            gradient: isSelected ? palette.heroGradient : null,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isToday ? onSurface : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$day',
                style: TextStyle(
                  color: isSelected ? palette.cardText : onSurface,
                  fontWeight:
                      isSelected || isToday ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: marker ?? Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
