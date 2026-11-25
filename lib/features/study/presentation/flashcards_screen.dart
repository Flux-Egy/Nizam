import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/utils/ids.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/l10n.dart';
import '../domain/flashcard.dart';
import 'flashcard_providers.dart';
import 'study_providers.dart';

/// Flashcards with spaced repetition: review today's due cards, or manage
/// the deck.
class FlashcardsScreen extends ConsumerStatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  ConsumerState<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends ConsumerState<FlashcardsScreen> {
  bool _managing = false;
  bool _showAnswer = false;
  var _reviewed = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final due = ref.watch(dueFlashcardsProvider);
    final all = ref.watch(flashcardsProvider).value ?? const <Flashcard>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.flashcardsTitle),
        actions: [
          if (due.isNotEmpty || _managing)
            IconButton(
              tooltip: _managing
                  ? l10n.flashcardsReview
                  : l10n.flashcardsManage,
              icon: Icon(
                _managing ? Icons.style_rounded : Icons.library_books_rounded,
              ),
              onPressed: () => setState(() {
                _managing = !_managing;
                _showAnswer = false;
              }),
            ),
        ],
      ),
      floatingActionButton: _managing || due.isEmpty
          ? FloatingActionButton.extended(
              onPressed: () => showFlashcardEditor(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.flashcardsAdd),
            )
          : null,
      body: _managing || due.isEmpty
          ? _ManageList(cards: all, onChanged: () => setState(() {}))
          : _ReviewSession(
              card: due.first,
              remaining: due.length,
              reviewed: _reviewed,
              showAnswer: _showAnswer,
              onFlip: () => setState(() => _showAnswer = !_showAnswer),
              onAnswer: (known) async {
                await ref
                    .read(flashcardRepositoryProvider)
                    .saveCard(
                      due.first.reviewedOn(
                        ref.read(todayProvider),
                        known: known,
                      ),
                    );
                setState(() {
                  _showAnswer = false;
                  _reviewed++;
                });
              },
            ),
    );
  }
}

class _ReviewSession extends StatelessWidget {
  const _ReviewSession({
    required this.card,
    required this.remaining,
    required this.reviewed,
    required this.showAnswer,
    required this.onFlip,
    required this.onAnswer,
  });

  final Flashcard card;
  final int remaining;
  final int reviewed;
  final bool showAnswer;
  final VoidCallback onFlip;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.flashcardsRemaining(remaining, reviewed),
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: AppCard(
              onTap: onFlip,
              padding: const EdgeInsets.all(24),
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        card.question,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (showAnswer) ...[
                        const SizedBox(height: 16),
                        Divider(color: theme.colorScheme.outlineVariant),
                        const SizedBox(height: 16),
                        Text(
                          card.answer,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                      ] else ...[
                        const SizedBox(height: 16),
                        Text(
                          l10n.flashcardsTapToReveal,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (showAnswer)
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => onAnswer(false),
                    icon: Icon(Icons.close_rounded, color: colors.red),
                    label: Text(l10n.flashcardsForgot),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => onAnswer(true),
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l10n.flashcardsKnown),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ManageList extends ConsumerWidget {
  const _ManageList({required this.cards, required this.onChanged});

  final List<Flashcard> cards;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final subjects = {
      for (final s in ref.watch(activeSubjectsProvider)) s.id: s.name,
    };
    if (cards.isEmpty) {
      return EmptyState(
        icon: Icons.style_outlined,
        title: l10n.flashcardsEmpty,
        message: l10n.flashcardsEmptyHint,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: cards.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final card = cards[index];
        return AppCard(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.question,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      [
                        if (card.subjectId != null)
                          subjects[card.subjectId] ?? '',
                        card.isLearnt
                            ? l10n.flashcardsLearnt
                            : l10n.flashcardsStage(card.stage),
                      ].where((s) => s.isNotEmpty).join(' · '),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.edit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => showFlashcardEditor(context, card: card),
              ),
              IconButton(
                tooltip: l10n.delete,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: context.colors.red,
                ),
                onPressed: () =>
                    ref.read(flashcardRepositoryProvider).deleteCard(card.id),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Opens the sheet for creating or editing a flashcard.
Future<void> showFlashcardEditor(BuildContext context, {Flashcard? card}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => FlashcardEditorSheet(card: card),
  );
}

class FlashcardEditorSheet extends ConsumerStatefulWidget {
  const FlashcardEditorSheet({super.key, this.card});

  final Flashcard? card;

  @override
  ConsumerState<FlashcardEditorSheet> createState() =>
      _FlashcardEditorSheetState();
}

class _FlashcardEditorSheetState extends ConsumerState<FlashcardEditorSheet> {
  late final TextEditingController _question;
  late final TextEditingController _answer;
  String? _subjectId;

  @override
  void initState() {
    super.initState();
    _question = TextEditingController(text: widget.card?.question ?? '');
    _answer = TextEditingController(text: widget.card?.answer ?? '');
    _subjectId = widget.card?.subjectId;
  }

  @override
  void dispose() {
    _question.dispose();
    _answer.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final question = _question.text.trim();
    final answer = _answer.text.trim();
    if (question.isEmpty || answer.isEmpty) return;
    final existing = widget.card;
    await ref
        .read(flashcardRepositoryProvider)
        .saveCard(
          existing == null
              ? Flashcard(
                  id: newId(),
                  subjectId: _subjectId,
                  question: question,
                  answer: answer,
                  createdAt: ref.read(clockProvider)(),
                  nextReview: Flashcard.firstReview(ref.read(todayProvider)),
                )
              : existing.copyWith(
                  question: question,
                  answer: answer,
                  subjectId: _subjectId,
                ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subjects = ref.watch(activeSubjectsProvider);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.card == null ? l10n.flashcardsAdd : l10n.edit,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _question,
            autofocus: widget.card == null,
            decoration: InputDecoration(
              labelText: l10n.flashcardsQuestion,
              prefixIcon: const Icon(Icons.help_outline_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _answer,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: l10n.flashcardsAnswer,
              prefixIcon: const Icon(Icons.lightbulb_outline_rounded),
            ),
          ),
          if (subjects.isNotEmpty) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: _subjectId,
              decoration: InputDecoration(labelText: l10n.flashcardsSubject),
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text(l10n.flashcardsNoSubject),
                ),
                for (final s in subjects)
                  DropdownMenuItem(value: s.id, child: Text(s.name)),
              ],
              onChanged: (v) => setState(() => _subjectId = v),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
