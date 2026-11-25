import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/number_stepper.dart';
import '../../../l10n/l10n.dart';
import '../domain/life.dart';
import 'life_providers.dart';

/// The reading list: want, reading and done, with page progress.
class BooksScreen extends ConsumerWidget {
  const BooksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final books = ref.watch(booksProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.booksTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editBook(context, ref, null),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.booksAdd),
      ),
      body: books.isEmpty
          ? EmptyState(
              icon: Icons.menu_book_outlined,
              title: l10n.booksEmpty,
              message: l10n.booksEmptyHint,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: books.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final book = books[index];
                return AppCard(
                  onTap: () => _editBook(context, ref, book),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              book.title,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            switch (book.status) {
                              BookStatus.want => l10n.bookStatusWant,
                              BookStatus.reading => l10n.bookStatusReading,
                              BookStatus.done => l10n.bookStatusDone,
                            },
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                      if (book.author.isNotEmpty)
                        Text(
                          book.author,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      if (book.status == BookStatus.reading &&
                          book.totalPages > 0) ...[
                        const SizedBox(height: 8),
                        LinearProgressIndicator(value: book.progress),
                        const SizedBox(height: 4),
                        Text(
                          l10n.bookProgress(book.currentPage, book.totalPages),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
    );
  }

  Future<void> _editBook(
    BuildContext context,
    WidgetRef ref,
    Book? existing,
  ) async {
    final l10n = context.l10n;
    final titleController = TextEditingController(text: existing?.title ?? '');
    final authorController = TextEditingController(
      text: existing?.author ?? '',
    );
    var totalPages = existing?.totalPages ?? 0;
    var currentPage = existing?.currentPage ?? 0;
    var status = existing?.status ?? BookStatus.want;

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
                  existing == null ? l10n.booksAdd : l10n.booksEdit,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleController,
                  autofocus: existing == null,
                  decoration: InputDecoration(labelText: l10n.bookTitle),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: authorController,
                  decoration: InputDecoration(labelText: l10n.bookAuthor),
                ),
                const SizedBox(height: 16),
                SegmentedButton<BookStatus>(
                  segments: [
                    ButtonSegment(
                      value: BookStatus.want,
                      label: Text(l10n.bookStatusWant),
                    ),
                    ButtonSegment(
                      value: BookStatus.reading,
                      label: Text(l10n.bookStatusReading),
                    ),
                    ButtonSegment(
                      value: BookStatus.done,
                      label: Text(l10n.bookStatusDone),
                    ),
                  ],
                  selected: {status},
                  onSelectionChanged: (v) => setState(() => status = v.first),
                ),
                const SizedBox(height: 16),
                NumberStepper(
                  label: l10n.bookTotalPages,
                  value: totalPages,
                  max: 10000,
                  step: 10,
                  onChanged: (v) => setState(() => totalPages = v),
                ),
                if (status == BookStatus.reading && totalPages > 0)
                  NumberStepper(
                    label: l10n.bookCurrentPage,
                    value: currentPage,
                    max: totalPages,
                    step: 10,
                    onChanged: (v) => setState(() => currentPage = v),
                  ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    if (existing != null)
                      TextButton(
                        onPressed: () async {
                          await ref
                              .read(lifeRepositoryProvider)
                              .deleteBook(existing.id);
                          if (context.mounted) Navigator.pop(context);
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
                        await ref
                            .read(lifeRepositoryProvider)
                            .saveBook(
                              Book(
                                id: existing?.id ?? '',
                                title: title,
                                author: authorController.text.trim(),
                                totalPages: totalPages,
                                currentPage: currentPage,
                                status: status,
                                createdAt:
                                    existing?.createdAt ?? DateTime.now(),
                              ),
                            );
                        if (context.mounted) Navigator.pop(context);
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
    authorController.dispose();
  }
}
