import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/flashcard_repository.dart';
import '../domain/flashcard.dart';

final flashcardRepositoryProvider = Provider<FlashcardRepository>(
  (ref) => FlashcardRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final flashcardsProvider = StreamProvider<List<Flashcard>>(
  (ref) => ref.watch(flashcardRepositoryProvider).watchCards(),
);

/// Cards to review today, least-reviewed first.
final dueFlashcardsProvider = Provider<List<Flashcard>>((ref) {
  final today = ref.watch(todayProvider);
  final due = [
    for (final card
        in ref.watch(flashcardsProvider).value ?? const <Flashcard>[])
      if (card.isDueOn(today)) card,
  ];
  due.sort((a, b) => a.stage.compareTo(b.stage));
  return due;
});
