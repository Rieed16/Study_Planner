import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/models/flashcard_model.dart';
import 'package:study_planner/widgets/flip_card.dart';

void main() {
  test('Flashcard serialization roundtrip', () {
    const card = Flashcard(
      id: 1,
      collectionId: 2,
      question: 'Q',
      answer: 'A',
      isMastered: true,
    );
    final fromMap = Flashcard.fromMap(card.toMap());
    expect(fromMap.collectionId, 2);
    expect(fromMap.answer, 'A');
    expect(fromMap.isMastered, true);
  });

  testWidgets('FlipCard menampilkan sisi belakang setelah dibalik',
      (tester) async {
    Widget build(bool flipped) => MaterialApp(
          home: FlipCard(
            isFlipped: flipped,
            front: const Text('depan'),
            back: const Text('belakang'),
          ),
        );

    await tester.pumpWidget(build(false));
    expect(find.text('depan'), findsOneWidget);

    await tester.pumpWidget(build(true));
    await tester.pumpAndSettle();
    expect(find.text('belakang'), findsOneWidget);
    expect(find.text('depan'), findsNothing);
  });
}
