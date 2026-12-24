import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/pomodoro_state.dart';
import '../theme/app_colors.dart';

/// Halaman timer Pomodoro.
class PomodoroPage extends StatelessWidget {
  const PomodoroPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PomodoroState>();
    final theme = Theme.of(context);
    final palette = StudyPalette.of(context);
    final isFocus = state.phase == PomodoroPhase.focus;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pomodoro'),
        actions: [
          IconButton(
            tooltip: 'Atur durasi',
            onPressed: () => _showSettings(context),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            SegmentedButton<PomodoroPhase>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: PomodoroPhase.focus,
                  label: Text('Fokus'),
                ),
                ButtonSegment(
                  value: PomodoroPhase.shortBreak,
                  label: Text('Pendek'),
                ),
                ButtonSegment(
                  value: PomodoroPhase.longBreak,
                  label: Text('Panjang'),
                ),
              ],
              selected: {state.phase},
              onSelectionChanged: (value) =>
                  _changePhase(context, value.first),
            ),
            const SizedBox(height: 32),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: state.progress),
                    duration: const Duration(milliseconds: 400),
                    builder: (context, progress, child) => CustomPaint(
                      painter: _RingPainter(
                        progress: progress,
                        // Tema Pastel: gradasi biru -> pink seperti kartu di aplikasi.
                        colors: palette.heroGradient.colors.first ==
                                AppColors.pastelBlue
                            ? const [
                                AppColors.pastelBlue,
                                AppColors.pastelPink,
                                AppColors.pastelBlue,
                              ]
                            : isFocus
                                ? [
                                    theme.colorScheme.primary,
                                    palette.warning,
                                    palette.danger,
                                    theme.colorScheme.primary,
                                  ]
                                : [
                                    palette.success,
                                    theme.colorScheme.primary,
                                    palette.success,
                                  ],
                        trackColor:
                            theme.colorScheme.onSurface.withValues(alpha: 0.08),
                      ),
                      child: child,
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(36),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isFocus
                                    ? Icons.psychology_rounded
                                    : Icons.local_cafe_rounded,
                                size: 36,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                state.timeLabel,
                                style: theme.textTheme.displayLarge?.copyWith(
                                  color: theme.colorScheme.onSurface,
                                  fontWeight: FontWeight.w800,
                                  // Lebar angka tetap agar tidak goyang.
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              Text(
                                state.phase.label,
                                style: theme.textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Semantics(
              label: '${state.cycleProgress} dari '
                  '${PomodoroState.sessionsPerCycle} sesi fokus',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < PomodoroState.sessionsPerCycle; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i < state.cycleProgress ? 28 : 12,
                      height: 12,
                      decoration: BoxDecoration(
                        gradient: i < state.cycleProgress
                            ? palette.heroGradient
                            : null,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.outlined(
                  tooltip: 'Ulangi',
                  iconSize: 28,
                  onPressed: state.hasStarted ? state.reset : null,
                  icon: const Icon(Icons.restart_alt_rounded),
                ),
                const SizedBox(width: 24),
                _PlayButton(
                  isRunning: state.isRunning,
                  onPressed: state.isRunning ? state.pause : state.start,
                ),
                const SizedBox(width: 24),
                IconButton.outlined(
                  tooltip: 'Lewati',
                  iconSize: 28,
                  onPressed: state.skip,
                  icon: const Icon(Icons.skip_next_rounded),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: palette.heroGradient,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: palette.cardBorder),
              ),
              child: Row(
                children: [
                  _TodayStat(
                    value: '${state.todaySessions}',
                    label: 'Sesi hari ini',
                  ),
                  _TodayStat(
                    value: '${state.todayMinutes}',
                    label: 'Menit fokus',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Meminta konfirmasi jika ada timer yang akan hilang.
  Future<void> _changePhase(BuildContext context, PomodoroPhase phase) async {
    final state = context.read<PomodoroState>();
    if (state.hasStarted) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Ganti mode?'),
          content: const Text('Timer yang sedang berjalan akan diulang.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Ganti'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    state.selectPhase(phase);
  }

  Future<void> _showSettings(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => const _DurationSheet(),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.isRunning, required this.onPressed});

  final bool isRunning;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = StudyPalette.of(context);
    return Tooltip(
      message: isRunning ? 'Jeda' : 'Mulai',
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        elevation: 2,
        child: Ink(
          width: 80,
          height: 80,
          decoration: BoxDecoration(gradient: palette.heroGradient),
          child: InkWell(
            onTap: onPressed,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                key: ValueKey(isRunning),
                size: 44,
                color: palette.cardText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TodayStat extends StatelessWidget {
  const _TodayStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = StudyPalette.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: palette.cardText,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(label, style: TextStyle(color: palette.cardMutedText)),
        ],
      ),
    );
  }
}

class _DurationSheet extends StatelessWidget {
  const _DurationSheet();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PomodoroState>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Atur Durasi', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final phase in PomodoroPhase.values)
            Row(
              children: [
                Expanded(child: Text(phase.label)),
                IconButton(
                  tooltip: 'Kurangi ${phase.label}',
                  onPressed: state.minutesOf(phase) <= 1
                      ? null
                      : () => _change(state, phase, -1),
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                ),
                SizedBox(
                  width: 72,
                  child: Text(
                    '${state.minutesOf(phase)} mnt',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Tambah ${phase.label}',
                  onPressed: state.minutesOf(phase) >= 90
                      ? null
                      : () => _change(state, phase, 1),
                  icon: const Icon(Icons.add_circle_outline_rounded),
                ),
              ],
            ),
          const SizedBox(height: 8),
          Text(
            'Perubahan berlaku pada timer yang belum dimulai.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  void _change(PomodoroState state, PomodoroPhase phase, int delta) {
    state.setDurations({phase: state.minutesOf(phase) + delta});
  }
}

/// Cincin progres bergradasi.
class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.colors,
    required this.trackColor,
  });

  final double progress;
  final List<Color> colors;
  final Color trackColor;

  static const double _stroke = 20;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - _stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..color = trackColor;

    canvas.drawCircle(center, radius, paint);
    if (progress <= 0) return;

    paint
      ..color = Colors.black
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: colors,
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.trackColor != trackColor ||
      !identical(old.colors, colors);
}
