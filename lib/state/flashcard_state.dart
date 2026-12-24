import 'package:flutter/foundation.dart';

import '../models/flashcard_model.dart';
import '../storage/database_helper.dart';

/// ChangeNotifier untuk koleksi dan kartu flashcard.
class FlashcardState extends ChangeNotifier {
  FlashcardState({DatabaseHelper? databaseHelper})
      : _db = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _db;

  List<FlashcardCollection> _collections = [];
  List<Flashcard> _cards = [];
  bool _isLoading = true;

  List<FlashcardCollection> get collections => _collections;
  bool get isLoading => _isLoading;
  int get totalCards => _cards.length;
  int get masteredCards => _cards.where((c) => c.isMastered).length;

  FlashcardCollection? collectionById(int id) {
    for (final collection in _collections) {
      if (collection.id == id) return collection;
    }
    return null;
  }

  List<Flashcard> cardsOf(int collectionId) =>
      _cards.where((c) => c.collectionId == collectionId).toList();

  Future<void> load() async {
    _collections = await _db.getCollections();
    _cards = await _db.getFlashcards();
    _isLoading = false;
    notifyListeners();
  }

  /// Menambah koleksi baru, atau memperbarui jika sudah memiliki id.
  Future<void> saveCollection(FlashcardCollection collection) async {
    if (collection.id == null) {
      await _db.insertCollection(collection);
    } else {
      await _db.updateCollection(collection);
    }
    await load();
  }

  Future<void> deleteCollection(int id) async {
    await _db.deleteCollection(id);
    await load();
  }

  /// Menambah kartu baru, atau memperbarui jika sudah memiliki id.
  Future<void> saveCard(Flashcard card) async {
    if (card.id == null) {
      await _db.insertFlashcard(card);
    } else {
      await _db.updateFlashcard(card);
    }
    await load();
  }

  Future<void> deleteCard(int id) async {
    await _db.deleteFlashcard(id);
    await load();
  }

  /// Diperbarui di memori lebih dulu agar UI sesi belajar langsung merespons.
  Future<void> setMastered(Flashcard card, bool value) async {
    final index = _cards.indexWhere((c) => c.id == card.id);
    if (index == -1) return;
    final updated = _cards[index].copyWith(isMastered: value);
    _cards[index] = updated;
    notifyListeners();
    await _db.updateFlashcard(updated);
  }

  Future<void> resetMastery(int collectionId) async {
    await _db.resetMastery(collectionId);
    await load();
  }
}
