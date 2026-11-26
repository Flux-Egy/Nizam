import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/home/domain/global_search.dart';

void main() {
  const all = [
    SearchHit(kind: SearchKind.task, title: 'Buy milk'),
    SearchHit(kind: SearchKind.idea, title: 'App for milk delivery'),
    SearchHit(kind: SearchKind.book, title: 'Milkman'),
    SearchHit(kind: SearchKind.goal, title: 'Run'),
  ];

  test('blank query finds nothing', () {
    expect(searchHits('  ', all), isEmpty);
  });

  test('matches case-insensitively and ranks prefix matches first', () {
    final hits = searchHits('MILK', all);
    expect(hits.length, 3);
    expect(hits.first.title, 'Milkman');
  });
}
