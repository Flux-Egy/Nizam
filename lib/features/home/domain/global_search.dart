/// Where a search hit leads.
enum SearchKind { task, habit, idea, book, goal, diary }

class SearchHit {
  const SearchHit({required this.kind, required this.title});
  final SearchKind kind;
  final String title;
}

/// Case-insensitive "contains" filter over already-loaded titles.
/// Hits that start with the query come first. Blank query gives no hits.
List<SearchHit> searchHits(String query, Iterable<SearchHit> all) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const [];
  final hits = all.where((h) => h.title.toLowerCase().contains(q)).toList();
  hits.sort((a, b) {
    final sa = a.title.toLowerCase().startsWith(q) ? 0 : 1;
    final sb = b.title.toLowerCase().startsWith(q) ? 0 : 1;
    return sa.compareTo(sb);
  });
  return hits;
}
