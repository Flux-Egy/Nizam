import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../data/mushaf.dart';

/// The bundled Quran text and translation, loaded once.
final mushafProvider = FutureProvider<Mushaf>(
  (ref) => Mushaf.load(rootBundle),
);

/// The mushaf page the user last had open ("continue reading").
final lastMushafPageProvider = NotifierProvider<LastMushafPage, int>(
  LastMushafPage.new,
);

class LastMushafPage extends Notifier<int> {
  static const String _key = 'mushaf_last_page';

  @override
  int build() =>
      (ref.watch(sharedPreferencesProvider).getInt(_key) ?? 1).clamp(
        1,
        Mushaf.pageCount,
      );

  Future<void> set(int page) async {
    if (page == state) return;
    state = page;
    await ref.read(sharedPreferencesProvider).setInt(_key, page);
  }
}
