import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/flashcard_model.dart';
import '../state/flashcard_state.dart';
import '../theme/app_colors.dart';
import '../widgets/flashcard_common.dart';
import '../widgets/flashcard_forms.dart';
import 'flashcard_detail_page.dart';

/// Daftar koleksi flashcard.
class FlashcardCollectionsPage extends StatelessWidget {
  const FlashcardCollectionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FlashcardState>();
    final collections = state.collections;

    return Scaffold(
      appBar: AppBar(title: const Text('Koleksi Flashcard')),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : collections.isEmpty
              ? const EmptyState(
                  icon: Icons.collections_bookmark_rounded,
                  title: 'Belum ada koleksi',
                  message: 'Buat koleksi untuk mengelompokkan flashcard-mu.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: collections.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final collection = collections[index];
                    return EntranceAnimation(
                      key: ValueKey(collection.id),
                      index: index,
                      child: _CollectionTile(collection: collection),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-add-collection',
        onPressed: () => showCollectionForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Koleksi'),
      ),
    );
  }
}

/// Kartu koleksi dengan efek tumpukan kertas di belakangnya.
class _CollectionTile extends StatelessWidget {
  const _CollectionTile({required this.collection});

  final FlashcardCollection collection;

  @override
  Widget build(BuildContext context) {
    final palette = StudyPalette.of(context);
    final cards = context.watch<FlashcardState>().cardsOf(collection.id!);
    final mastered = cards.where((c) => c.isMastered).length;
    final color = palette.collectionColor(collection.colorIndex);
    final radius = BorderRadius.circular(20);

    return Stack(
      children: [
        Positioned(
          left: 14,
          right: 14,
          top: 10,
          bottom: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.55),
              borderRadius: radius,
              border: Border.all(color: palette.cardBorder),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: color,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: palette.cardBorder),
            ),
            child: InkWell(
              borderRadius: radius,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      FlashcardDetailPage(collectionId: collection.id!),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            collection.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.cardText,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: palette.cardText,
                        ),
                      ],
                    ),
                    if (collection.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        collection.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.cardMutedText,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    AnimatedProgressBar(
                      value: cards.isEmpty ? 0 : mastered / cards.length,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${cards.length} kartu • $mastered hafal',
                      style: TextStyle(
                        color: palette.cardText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
