import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/l10n.dart';
import '../domain/timetable.dart';
import 'study_providers.dart';

/// The lesson bank: quick notes per subject with instant search.
class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final notes = ref.watch(subjectNotesProvider).value ?? const [];
    final subjects = {
      for (final s in ref.watch(activeSubjectsProvider)) s.id: s.name,
    };
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? notes
        : notes
              .where(
                (n) =>
                    n.title.toLowerCase().contains(q) ||
                    n.body.toLowerCase().contains(q),
              )
              .toList();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.notesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editNote(context, null),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.notesAdd),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.notesSearchHint,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    icon: Icons.sticky_note_2_outlined,
                    title: q.isEmpty ? l10n.notesEmpty : l10n.notesNoResults,
                    message: l10n.notesEmptyHint,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final note = filtered[index];
                      return AppCard(
                        onTap: () => _editNote(context, note),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    note.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                                if (note.subjectId != null &&
                                    subjects.containsKey(note.subjectId))
                                  Text(
                                    subjects[note.subjectId]!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                  ),
                              ],
                            ),
                            if (note.body.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                note.body,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _editNote(BuildContext context, SubjectNote? existing) async {
    final l10n = context.l10n;
    final titleController = TextEditingController(text: existing?.title ?? '');
    final bodyController = TextEditingController(text: existing?.body ?? '');
    String? subjectId = existing?.subjectId;
    final subjects = ref.read(activeSubjectsProvider);

    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 4,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existing == null ? l10n.notesAdd : l10n.notesEdit,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleController,
                  autofocus: existing == null,
                  decoration: InputDecoration(
                    labelText: l10n.notesNoteTitle,
                    hintText: l10n.notesNoteTitleHint,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bodyController,
                  minLines: 4,
                  maxLines: 10,
                  decoration: InputDecoration(
                    labelText: l10n.notesBody,
                    alignLabelWithHint: true,
                  ),
                ),
                if (subjects.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String?>(
                    initialValue: subjectId,
                    decoration: InputDecoration(
                      labelText: l10n.flashcardsSubject,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(l10n.flashcardsNoSubject),
                      ),
                      for (final s in subjects)
                        DropdownMenuItem(value: s.id, child: Text(s.name)),
                    ],
                    onChanged: (value) => setState(() => subjectId = value),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    if (existing != null)
                      TextButton(
                        onPressed: () async {
                          await ref
                              .read(notesRepositoryProvider)
                              .deleteNote(existing.id);
                          if (context.mounted) Navigator.pop(context, true);
                        },
                        child: Text(
                          l10n.delete,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    const Spacer(),
                    FilledButton(
                      onPressed: () async {
                        final title = titleController.text.trim();
                        if (title.isEmpty) return;
                        final repo = ref.read(notesRepositoryProvider);
                        if (existing == null) {
                          await repo.createNote(
                            title: title,
                            body: bodyController.text.trim(),
                            subjectId: subjectId,
                          );
                        } else {
                          await repo.upsertNote(
                            existing.copyWith(
                              title: title,
                              body: bodyController.text.trim(),
                              subjectId: subjectId,
                            ),
                          );
                        }
                        if (context.mounted) Navigator.pop(context, true);
                      },
                      child: Text(l10n.save),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    titleController.dispose();
    bodyController.dispose();
  }
}
