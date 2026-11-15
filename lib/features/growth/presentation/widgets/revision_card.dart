import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/nizam_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/l10n.dart';
import '../../../study/presentation/study_providers.dart';
import '../../domain/revision.dart';
import '../growth_providers.dart';

/// Spaced revision on the study screen: what is due today, and upcoming
/// reviews. Each review pushes the next one further out (1, 3, 7, 21 and
/// 60 days), which is how things move into long-term memory.
class RevisionCard extends ConsumerWidget {
  const RevisionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = ref.watch(todayProvider);
    final topics =
        ref.watch(revisionTopicsProvider).value ?? const <RevisionTopic>[];
    final due = [for (final t in topics) if (t.isDueOn(today)) t];
    final upcoming = [
      for (final t in topics)
        if (!t.isLearnt && !t.isDueOn(today)) t,
    ];
    final learnt = topics.where((t) => t.isLearnt).length;
    final subjects = {
      for (final s in ref.watch(activeSubjectsProvider)) s.id: s.name,
    };

    Widget row(RevisionTopic t, {required bool isDue}) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        isDue ? Icons.replay_circle_filled_rounded : Icons.schedule_rounded,
        color: isDue ? context.colors.orange : scheme.outline,
      ),
      title: Text(t.title),
      subtitle: Text(
        [
          if (t.subjectId != null && subjects[t.subjectId] != null)
            subjects[t.subjectId]!,
          l10n.revisionStage(t.stage + 1, RevisionTopic.intervals.length),
          if (!isDue && t.nextReview != null)
            DateFormat.MMMd(l10n.localeName).format(t.nextReview!),
        ].join(' · '),
      ),
      trailing: isDue
          ? FilledButton.tonal(
              onPressed: () =>
                  ref.read(revisionActionsProvider).reviewed(t),
              child: Text(l10n.reviewedAction),
            )
          : IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.close_rounded),
              onPressed: () => ref.read(revisionActionsProvider).delete(t.id),
            ),
    );

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.revisionTitle,
            icon: Icons.psychology_rounded,
            actionLabel: l10n.add,
            onAction: () => _add(context, ref),
          ),
          Text(
            topics.isEmpty
                ? l10n.revisionEmpty
                : l10n.revisionSummary(due.length, learnt),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          for (final t in due) row(t, isDue: true),
          for (final t in upcoming.take(5)) row(t, isDue: false),
        ],
      ),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final subjects = ref.read(activeSubjectsProvider);
    String? subjectId = subjects.isEmpty ? null : subjects.first.id;
    final title = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l10n.revisionAdd),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(hintText: l10n.revisionTopicHint),
              ),
              if (subjects.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final s in subjects)
                      ChoiceChip(
                        label: Text(s.name),
                        selected: subjectId == s.id,
                        onSelected: (_) => setState(() => subjectId = s.id),
                      ),
                  ],
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (title == null || title.trim().isEmpty) return;
    await ref
        .read(revisionActionsProvider)
        .add(title: title.trim(), subjectId: subjectId);
  }
}
