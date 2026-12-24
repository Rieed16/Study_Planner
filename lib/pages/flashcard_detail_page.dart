import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/flashcard_model.dart';
import '../state/flashcard_state.dart';
import '../theme/app_colors.dart';
import '../widgets/flashcard_common.dart';
import '../widgets/flashcard_forms.dart';
import 'flashcard_study_page.dart';

enum _CollectionAction { edit, resetProgress, delete }

/// Isi satu koleksi: progres, daftar kartu, dan tombol mulai belajar.
class FlashcardDetailPage extends StatelessWidget {
  const FlashcardDetailPage({super.key, required this.collectionId});

  final int collectionId;

  @override
  Widget build(BuildContext context) {
    final palette = StudyPalette.of(context);
    final state = context.watch<FlashcardState>();
    final collection = state.collectionById(collectionId);

    // Terjadi sesaat setelah koleksi dihapus.
    if (collection == null) return const Scaffold();

    final cards = state.cardsOf(collectionId);
    final mastered = cards.where((c) => c.isMastered).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(collection.name, overflow: TextOverflow.ellipsis),
        actions: [
          PopupMenuButton<_CollectionAction>(
            onSelected: (action) => _onAction(context, action, collection),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _CollectionAction.edit,
                child: Text('Ubah koleksi'),
              ),
              PopupMenuItem(
                value: _CollectionAction.resetProgress,
                child: Text('Reset progres hafalan'),
              ),
              PopupMenuItem(
                value: _CollectionAction.delete,
                child: Text('Hapus koleksi'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.collectionColor(collection.colorIndex),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (collection.description.isNotEmpty) ...[
                  Text(
                    collection.description,
                    style: TextStyle(color: palette.cardText),
                  ),
                  const SizedBox(height: 10),
                ],
                Text(
                  '$mastered dari ${cards.length} kartu hafal',
                  style: TextStyle(
                    color: palette.cardText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedProgressBar(
                  value: cards.isEmpty ? 0 : mastered / cards.length,
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  // Mode gelap: tombol navy seperti tampilan sebelumnya.
                  style: Theme.of(context).brightness == Brightness.dark
                      ? FilledButton.styleFrom(
                          backgroundColor:
                              Theme.of(context).colorScheme.surface,
                          foregroundColor:
                              Theme.of(context).colorScheme.onSurface,
                        )
                      : null,
                  onPressed: cards.isEmpty
                      ? null
                      : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => FlashcardStudyPage(
                                title: collection.name,
                                cards: cards,
                                color: palette
                                    .collectionColor(collection.colorIndex),
                              ),
                            ),
                          ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Mulai Belajar'),
                ),
              ],
            ),
          ),
          Expanded(
            child: cards.isEmpty
                ? const EmptyState(
                    icon: Icons.style_rounded,
                    title: 'Belum ada kartu',
                    message: 'Tambahkan pertanyaan pertama untuk koleksi ini.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: cards.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) => EntranceAnimation(
                      key: ValueKey(cards[index].id),
                      index: index,
                      child: _CardTile(card: cards[index]),
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-add-card',
        onPressed: () => showCardForm(context, collectionId: collectionId),
        icon: const Icon(Icons.add),
        label: const Text('Kartu'),
      ),
    );
  }

  Future<void> _onAction(
    BuildContext context,
    _CollectionAction action,
    FlashcardCollection collection,
  ) async {
    final state = context.read<FlashcardState>();
    switch (action) {
      case _CollectionAction.edit:
        await showCollectionForm(context, collection: collection);
      case _CollectionAction.resetProgress:
        await state.resetMastery(collectionId);
      case _CollectionAction.delete:
        final confirmed = await confirmDelete(
          context,
          title: 'Hapus koleksi?',
          message:
              '"${collection.name}" beserta semua kartunya akan dihapus permanen.',
        );
        if (!confirmed || !context.mounted) return;
        Navigator.of(context).pop();
        await state.deleteCollection(collectionId);
    }
  }
}

class _CardTile extends StatelessWidget {
  const _CardTile({required this.card});

  final Flashcard card;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = StudyPalette.of(context);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
        onTap: () => showCardForm(
          context,
          collectionId: card.collectionId,
          card: card,
        ),
        leading: IconButton(
          tooltip: card.isMastered ? 'Tandai belum hafal' : 'Tandai hafal',
          onPressed: () => context
              .read<FlashcardState>()
              .setMastered(card, !card.isMastered),
          icon: Icon(
            card.isMastered
                ? Icons.verified_rounded
                : Icons.radio_button_unchecked_rounded,
            color: card.isMastered ? palette.success : null,
          ),
        ),
        title: Text(
          card.question,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(fontSize: 14),
        ),
        subtitle: Text(
          card.answer,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          tooltip: 'Hapus kartu',
          icon: const Icon(Icons.delete_outline_rounded),
          onPressed: () async {
            final state = context.read<FlashcardState>();
            final confirmed = await confirmDelete(
              context,
              title: 'Hapus kartu?',
              message: card.question,
            );
            if (confirmed) await state.deleteCard(card.id!);
          },
        ),
      ),
    );
  }
}
