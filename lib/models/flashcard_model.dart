/// Model data untuk koleksi flashcard.
class FlashcardCollection {
  final int? id;
  final String name;
  final String description;

  /// Indeks warna pada palet pastel (lihat `flashcardColors`).
  final int colorIndex;

  const FlashcardCollection({
    this.id,
    required this.name,
    this.description = '',
    this.colorIndex = 0,
  });

  factory FlashcardCollection.fromMap(Map<String, dynamic> map) {
    return FlashcardCollection(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      colorIndex: map['colorIndex'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'colorIndex': colorIndex,
    };
  }

  FlashcardCollection copyWith({
    int? id,
    String? name,
    String? description,
    int? colorIndex,
  }) {
    return FlashcardCollection(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      colorIndex: colorIndex ?? this.colorIndex,
    );
  }
}

/// Model data untuk satu kartu tanya-jawab.
class Flashcard {
  final int? id;
  final int collectionId;
  final String question;
  final String answer;
  final bool isMastered;

  const Flashcard({
    this.id,
    required this.collectionId,
    required this.question,
    required this.answer,
    this.isMastered = false,
  });

  factory Flashcard.fromMap(Map<String, dynamic> map) {
    return Flashcard(
      id: map['id'] as int?,
      collectionId: map['collectionId'] as int? ?? 0,
      question: map['question'] as String? ?? '',
      answer: map['answer'] as String? ?? '',
      isMastered: (map['isMastered'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'collectionId': collectionId,
      'question': question,
      'answer': answer,
      'isMastered': isMastered ? 1 : 0,
    };
  }

  Flashcard copyWith({
    int? id,
    int? collectionId,
    String? question,
    String? answer,
    bool? isMastered,
  }) {
    return Flashcard(
      id: id ?? this.id,
      collectionId: collectionId ?? this.collectionId,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      isMastered: isMastered ?? this.isMastered,
    );
  }
}
