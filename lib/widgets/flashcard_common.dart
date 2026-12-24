import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Warna pastel yang bisa dipilih untuk sebuah koleksi.
const List<Color> flashcardColors = [
  AppColors.pastelBlue,
  AppColors.pastelPink,
  AppColors.pastelCyan,
  AppColors.pastelYellow,
  AppColors.pastelCoral,
];

Color flashcardColor(int index) =>
    flashcardColors[index % flashcardColors.length];

/// Progress bar membulat yang bergerak halus saat nilainya berubah.
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    super.key,
    required this.value,
    this.color,
    this.trackColor,
  });

  final double value;
  final Color? color;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color ?? StudyPalette.of(context).cardText;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) => ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: animated,
          minHeight: 8,
          color: resolvedColor,
          backgroundColor: trackColor ?? resolvedColor.withValues(alpha: 0.14),
        ),
      ),
    );
  }
}

/// Animasi muncul bertahap (fade + geser naik) untuk item daftar.
class EntranceAnimation extends StatelessWidget {
  const EntranceAnimation({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final delay = index.clamp(0, 6) * 60;
    final total = 320 + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Tampilan saat belum ada data.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = StudyPalette.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: palette.taskCard,
                shape: BoxShape.circle,
                border: Border.all(color: palette.cardBorder),
              ),
              child: Icon(icon, size: 44, color: palette.cardText),
            ),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: StudyPalette.of(dialogContext).urgentCard,
            foregroundColor: StudyPalette.of(dialogContext).danger,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
