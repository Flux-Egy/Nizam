import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/l10n.dart';
import '../../diary/presentation/diary_providers.dart';
import '../../habits/presentation/habit_providers.dart';
import '../../life/presentation/life_providers.dart';
import '../../tasks/presentation/task_providers.dart';
import '../domain/global_search.dart';

/// Search across tasks, ideas, books and yearly goals.
/// The diary is left out on purpose: it can be PIN locked.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final all = <SearchHit>[
      for (final t in ref.watch(openTasksProvider).value ?? const [])
        SearchHit(kind: SearchKind.task, title: t.title),
      for (final h in ref.watch(habitsProvider).value ?? const [])
        SearchHit(kind: SearchKind.habit, title: h.name),
      for (final entry in ref.watch(diaryEntriesProvider).value ?? const [])
        if (entry.title.isNotEmpty || entry.body.isNotEmpty)
          SearchHit(
            kind: SearchKind.diary,
            title: entry.title.isNotEmpty
                ? entry.title
                : entry.body.split('\n').first,
          ),
      for (final i in ref.watch(ideasProvider).value ?? const [])
        SearchHit(kind: SearchKind.idea, title: i.text),
      for (final b in ref.watch(booksProvider).value ?? const [])
        SearchHit(kind: SearchKind.book, title: b.title),
      for (final g in ref.watch(yearlyGoalsProvider).value ?? const [])
        SearchHit(kind: SearchKind.goal, title: g.title),
    ];
    final hits = searchHits(_query, all);
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          key: const Key('global-search-field'),
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            border: InputBorder.none,
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
      ),
      body: _query.trim().isEmpty
          ? const SizedBox.shrink()
          : hits.isEmpty
          ? Center(child: Text(l10n.searchNoResults))
          : ListView.builder(
              itemCount: hits.length,
              itemBuilder: (context, index) {
                final hit = hits[index];
                final (icon, route) = switch (hit.kind) {
                  SearchKind.task => (
                    Icons.check_circle_outline,
                    AppRoutes.tasks,
                  ),
                  SearchKind.habit => (
                    Icons.repeat_rounded,
                    AppRoutes.habits,
                  ),
                  SearchKind.diary => (
                    Icons.auto_stories_rounded,
                    AppRoutes.diary,
                  ),
                  SearchKind.idea => (Icons.lightbulb_outline, AppRoutes.ideas),
                  SearchKind.book => (
                    Icons.menu_book_outlined,
                    AppRoutes.books,
                  ),
                  SearchKind.goal => (
                    Icons.flag_outlined,
                    AppRoutes.yearlyGoals,
                  ),
                };
                return ListTile(
                  leading: Icon(icon),
                  title: Text(
                    hit.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => context.push(route),
                );
              },
            ),
    );
  }
}
