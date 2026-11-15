import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/l10n.dart';
import '../../data/mushaf.dart';
import '../../data/mushaf_meta.dart';
import 'mushaf_providers.dart';

/// The table of contents: every surah and every juz, plus "continue
/// reading" from where the user stopped.
class MushafIndexScreen extends ConsumerStatefulWidget {
  const MushafIndexScreen({super.key});

  @override
  ConsumerState<MushafIndexScreen> createState() => _MushafIndexScreenState();
}

class _MushafIndexScreenState extends ConsumerState<MushafIndexScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = context.languageCode;
    final last = ref.watch(lastMushafPageProvider);
    final q = _query.trim().toLowerCase();

    final surahs = [
      for (var i = 0; i < surahInfo.length; i++)
        if (q.isEmpty ||
            surahInfo[i].$2.contains(q) ||
            surahInfo[i].$3.toLowerCase().contains(q) ||
            surahInfo[i].$4.toLowerCase().contains(q) ||
            '${i + 1}' == q)
          i + 1,
    ];

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.mushafTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.surahsTab),
              Tab(text: l10n.juzTab),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                AppCard(
                  highlighted: true,
                  onTap: () => context.push(AppRoutes.mushafPage(last)),
                  child: Row(
                    children: [
                      Icon(Icons.bookmark_rounded, color: scheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.continueReading,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              l10n.mushafPageOf(
                                surahName(
                                  Mushaf.ayahsOnPage(last).first.surah,
                                  language,
                                ),
                                last,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: l10n.searchSurah,
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: 8),
                for (final s in surahs)
                  _SurahTile(
                    surah: s,
                    onTap: () => context.push(
                      AppRoutes.mushafPage(Mushaf.surahStartPage(s)),
                    ),
                  ),
              ],
            ),
            ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              itemCount: 30,
              itemBuilder: (context, i) {
                final page = Mushaf.juzStartPage(i + 1);
                final first = Mushaf.ayahsOnPage(page).first;
                return ListTile(
                  leading: _NumberBadge(i + 1),
                  title: Text(l10n.juzNumber(i + 1)),
                  subtitle: Text(
                    l10n.mushafPageOf(surahName(first.surah, language), page),
                  ),
                  onTap: () => context.push(AppRoutes.mushafPage(page)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// A surah's name in the app's language.
String surahName(int surah, String languageCode) {
  final info = surahInfo[surah - 1];
  return languageCode == 'ar' ? info.$2 : info.$3;
}

class _SurahTile extends StatelessWidget {
  const _SurahTile({required this.surah, required this.onTap});

  final int surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final info = surahInfo[surah - 1];
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: _NumberBadge(surah),
      title: Text(
        context.languageCode == 'ar' ? info.$2 : '${info.$3} · ${info.$4}',
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        '${info.$5 ? l10n.meccan : l10n.medinan} · '
        '${l10n.ayahCount(info.$1)} · '
        '${l10n.pageShort(Mushaf.surahStartPage(surah))}',
      ),
      trailing: Text(
        info.$2,
        style: const TextStyle(fontFamily: 'Amiri Quran', fontSize: 20),
      ),
      onTap: onTap,
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge(this.number);

  final int number;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$number',
        style: TextStyle(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
