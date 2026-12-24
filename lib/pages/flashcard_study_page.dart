import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/flashcard_model.dart';
import '../state/flashcard_state.dart';
import '../theme/app_colors.dart';
import '../widgets/flashcard_common.dart';
import '../widgets/flip_card.dart';
import '../widgets/swipe_deck.dart';

/// Sesi belajar: ketuk untuk membalik, geser untuk berpindah kartu.
class FlashcardStudyPage extends StatefulWidget {
  const FlashcardStudyPage({
    super.key,
    required this.title,
    required this.cards,
    required this.color,
  });

  final String title;
  final List<Flashcard> cards;
  final Color color;

  @override
  State<FlashcardStudyPage> createState() => _FlashcardStudyPageState();
}

class _FlashcardStudyPageState extends State<FlashcardStudyPage> {
  final _deckController = SwipeDeckController();

  late List<Flashcard> _deck = List.of(widget.cards);
  int _index = 0;
  bool _isFlipped = false;
  bool _isFinished = false;

  /// Menaikkan nilai ini membuat tumpukan dibangun dari awal.
  int _round = 0;

  void _restart(List<Flashcard> cards, {bool shuffle = false}) {
    setState(() {
      _deck = List.of(cards);
      if (shuffle) _deck.shuffle();
      _index = 0;
      _isFlipped = false;
      _isFinished = false;
      _round++;
    });
  }

  void _flip() => setState(() => _isFlipped = !_isFlipped);

  Future<void> _mark(bool mastered) async {
    final card = _deck[_index];
    setState(() => _deck[_index] = card.copyWith(isMastered: mastered));
    context.read<FlashcardState>().setMastered(card, mastered);
    await _deckController.next();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Acak kartu',
            onPressed: () => _restart(_deck, shuffle: true),
            icon: const Icon(Icons.shuffle_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: _isFinished ? _buildSummary() : _buildSession(),
        ),
      ),
    );
  }

  Widget _buildSession() {
    final theme = Theme.of(context);
    final palette = StudyPalette.of(context);
    return Padding(
      key: const ValueKey('session'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: AnimatedProgressBar(
                  value: (_index + 1) / _deck.length,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${_index + 1}/${_deck.length}',
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Padding(
              // Ruang untuk tepi kartu yang mengintip di bawah tumpukan.
              padding: const EdgeInsets.only(bottom: 20),
              child: SwipeDeck(
                key: ValueKey(_round),
                controller: _deckController,
                index: _index,
                itemCount: _deck.length,
                itemKey: (i) => ValueKey(_deck[i].id),
                onTap: _flip,
                onIndexChanged: (i) => setState(() {
                  _index = i;
                  _isFlipped = false;
                }),
                onFinished: () => setState(() => _isFinished = true),
                itemBuilder: (context, i, isTop) => FlipCard(
                  isFlipped: i == _index && _isFlipped,
                  front: _CardFace(
                    label: 'PERTANYAAN',
                    text: _deck[i].question,
                    hint: 'Ketuk untuk melihat jawaban',
                    color: widget.color,
                    textColor: palette.cardText,
                    borderColor: palette.cardBorder,
                    isMastered: _deck[i].isMastered,
                  ),
                  back: _CardFace(
                    label: 'JAWABAN',
                    text: _deck[i].answer,
                    hint: 'Ketuk untuk kembali',
                    color: palette.elevatedSurface,
                    textColor: theme.colorScheme.onSurface,
                    borderColor: widget.color,
                    isMastered: _deck[i].isMastered,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Geser kiri untuk lanjut, kanan untuk kembali',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton.outlined(
                tooltip: 'Kartu sebelumnya',
                onPressed: _index == 0 ? null : _deckController.previous,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              const Spacer(),
              FilledButton.tonalIcon(
                onPressed: _flip,
                icon: const Icon(Icons.flip_rounded),
                label: const Text('Balik'),
              ),
              const Spacer(),
              IconButton.outlined(
                tooltip: 'Kartu berikutnya',
                onPressed: _deckController.next,
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.urgentCard,
                    foregroundColor: palette.cardText,
                    side: BorderSide(color: palette.cardBorder),
                  ),
                  onPressed: () => _mark(false),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Belum hafal'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.scheduleCard,
                    foregroundColor: palette.cardText,
                    side: BorderSide(color: palette.cardBorder),
                  ),
                  onPressed: () => _mark(true),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Hafal'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    final theme = Theme.of(context);
    final palette = StudyPalette.of(context);
    final remaining = _deck.where((c) => !c.isMastered).toList();
    final mastered = _deck.length - remaining.length;
    final ratio = mastered / _deck.length;

    return Center(
      key: const ValueKey('summary'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: ratio),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => SizedBox.square(
                  dimension: 160,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: value,
                        strokeWidth: 14,
                        strokeCap: StrokeCap.round,
                        color: palette.success,
                        backgroundColor: widget.color.withValues(alpha: 0.35),
                      ),
                      Center(
                        child: Text(
                          '${(value * 100).round()}%',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              remaining.isEmpty ? 'Semua kartu sudah hafal!' : 'Sesi selesai',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              '$mastered dari ${_deck.length} kartu ditandai hafal.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 28),
            if (remaining.isNotEmpty) ...[
              FilledButton.icon(
                onPressed: () => _restart(remaining),
                icon: const Icon(Icons.replay_rounded),
                label: Text('Ulangi yang belum hafal (${remaining.length})'),
              ),
              const SizedBox(height: 10),
            ],
            OutlinedButton.icon(
              onPressed: () => _restart(widget.cards.map(_latest).toList()),
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('Ulangi semua'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Selesai'),
            ),
          ],
        ),
      ),
    );
  }

  /// Versi terbaru kartu (termasuk status hafal) dari state.
  Flashcard _latest(Flashcard card) {
    return context
        .read<FlashcardState>()
        .cardsOf(card.collectionId)
        .firstWhere((c) => c.id == card.id, orElse: () => card);
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({
    required this.label,
    required this.text,
    required this.hint,
    required this.color,
    required this.textColor,
    required this.isMastered,
    this.borderColor,
  });

  final String label;
  final String text;
  final String hint;
  final Color color;
  final Color textColor;
  final Color? borderColor;
  final bool isMastered;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: borderColor ?? Colors.white.withValues(alpha: 0.6),
          width: borderColor == null ? 1.5 : 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.75),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.6,
                ),
              ),
              const Spacer(),
              if (isMastered)
                Icon(
                  Icons.verified_rounded,
                  color: StudyPalette.of(context).success,
                  semanticLabel: 'Sudah hafal',
                ),
            ],
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textColor,
                    fontSize: text.length > 120 ? 18 : 23,
                    fontWeight: FontWeight.w700,
                    height: 1.45,
                  ),
                ),
              ),
            ),
          ),
          Text(
            hint,
            style: TextStyle(
              color: textColor.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
