import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/flashcard_state.dart';
import '../state/pomodoro_state.dart';
import '../state/study_state.dart';
import '../theme/app_colors.dart';
import '../widgets/flashcard_common.dart';
import 'flashcard_collections_page.dart';
import 'flashcard_study_page.dart';
import 'notes_page.dart';
import 'pomodoro_page.dart';

/// Halaman "Belajar": wadah fitur-fitur belajar. Berisi Catatan, Flashcard, dan Pomodoro.
class StudyHubPage extends StatelessWidget {
  const StudyHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FlashcardState>();
    final theme = Theme.of(context);
    final total = state.totalCards;
    final mastered = state.masteredCards;
    final noteCount = context.select<StudyState, int>((s) => s.allNotes.length);
    final pomodoro = context.select<PomodoroState, String>(
      (p) => p.hasStarted
          ? '${p.phase.label} • ${p.timeLabel}${p.isRunning ? '' : ' (jeda)'}'
          : '${p.todaySessions} sesi fokus hari ini',
    );

    // Koleksi yang masih punya kartu belum hafal.
    final pending = [
      for (final collection in state.collections)
        if (state.cardsOf(collection.id!).any((c) => !c.isMastered)) collection,
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Belajar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          EntranceAnimation(
            index: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.pastelBlue, AppColors.pastelPink],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Progres hafalanmu',
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$mastered / $total kartu',
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AnimatedProgressBar(
                    value: total == 0 ? 0 : mastered / total,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text('Fitur Belajar', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          EntranceAnimation(
            index: 1,
            child: _FeatureCard(
              icon: Icons.auto_stories_rounded,
              title: 'Catatan Kuliah',
              subtitle: '$noteCount catatan',
              color: AppColors.pastelYellow,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const NotesPage()),
              ),
            ),
          ),
          const SizedBox(height: 10),
          EntranceAnimation(
            index: 2,
            child: _FeatureCard(
              icon: Icons.style_rounded,
              title: 'Flashcard',
              subtitle: '${state.collections.length} koleksi • $total kartu',
              color: AppColors.pastelCyan,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FlashcardCollectionsPage(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          EntranceAnimation(
            index: 3,
            child: _FeatureCard(
              icon: Icons.timer_rounded,
              title: 'Pomodoro',
              subtitle: pomodoro,
              color: AppColors.pastelPink,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PomodoroPage(),
                ),
              ),
            ),
          ),
          if (pending.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text('Lanjutkan Belajar', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            for (var i = 0; i < pending.length && i < 3; i++) ...[
              EntranceAnimation(
                index: i + 4,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: flashcardColor(pending[i].colorIndex),
                      foregroundColor: AppColors.textDark,
                      child: const Icon(Icons.play_arrow_rounded),
                    ),
                    title: Text(
                      pending[i].name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${state.cardsOf(pending[i].id!).where((c) => !c.isMastered).length} kartu belum hafal',
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FlashcardStudyPage(
                          title: pending[i].name,
                          cards: state
                              .cardsOf(pending[i].id!)
                              .where((c) => !c.isMastered)
                              .toList(),
                          color: flashcardColor(pending[i].colorIndex),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);
    return Material(
      color: color,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: AppColors.textDark, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.textDark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}