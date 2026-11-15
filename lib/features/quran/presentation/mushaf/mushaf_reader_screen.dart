import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/async_view.dart';
import '../../../../l10n/l10n.dart';
import '../../../settings/presentation/settings_controller.dart';
import '../../data/mushaf.dart';
import '../../data/mushaf_meta.dart';
import '../../domain/quran_index.dart';
import '../quran_providers.dart';
import 'mushaf_index_screen.dart';
import 'mushaf_providers.dart';

/// The family name of the bundled Quran typeface.
const String quranFont = 'Amiri Quran';

/// How the mushaf is shown.
enum MushafMode { arabic, both, english }

/// Reads the Quran page by page, as in the printed Madani mushaf (604
/// pages), with an optional English translation.
class MushafReaderScreen extends ConsumerStatefulWidget {
  const MushafReaderScreen({super.key, required this.initialPage});

  final int initialPage;

  @override
  ConsumerState<MushafReaderScreen> createState() =>
      _MushafReaderScreenState();
}

class _MushafReaderScreenState extends ConsumerState<MushafReaderScreen> {
  late final PageController _controller = PageController(
    initialPage: widget.initialPage.clamp(1, Mushaf.pageCount) - 1,
  );
  late int _page = widget.initialPage.clamp(1, Mushaf.pageCount);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(lastMushafPageProvider.notifier).set(_page),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The in-reader index: jump to any page, juz or surah.
  Future<void> _openIndex() async {
    final page = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => _GoToPageSheet(current: _page),
    );
    if (page == null || !mounted) return;
    final distance = (page - _page).abs();
    if (distance <= 2 && !MediaQuery.disableAnimationsOf(context)) {
      await _controller.animateToPage(
        page - 1,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      _controller.jumpToPage(page - 1);
    }
  }

  Future<void> _logReading() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final next = ref.read(quranProgressProvider).nextPage;
    // Continue the wird from where it stopped up to this page; reading
    // somewhere else logs just this page.
    final from = _page >= next && _page - next < 60 ? next : _page;
    await ref.read(quranActionsProvider).log(from, _page);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.mushafLogged(_page - from + 1))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final mode = MushafMode.values[settings.quranReaderMode.clamp(0, 2)];
    final fontSize = settings.quranFontSize.toDouble();
    final firstOnPage = Mushaf.ayahsOnPage(_page).first;
    final language = context.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(surahName(firstOnPage.surah, language)),
            Text(
              '${l10n.juzNumber(juzOfPage(_page))} · ${l10n.pageShort(_page)}',
              style: theme.textTheme.labelMedium,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.goToPage,
            icon: const Icon(Icons.manage_search_rounded),
            onPressed: _openIndex,
          ),
          IconButton(
            tooltip: l10n.mushafMode,
            icon: Icon(switch (mode) {
              MushafMode.arabic => Icons.translate_rounded,
              MushafMode.both => Icons.subject_rounded,
              MushafMode.english => Icons.menu_book_rounded,
            }),
            onPressed: () => ref
                .read(settingsProvider.notifier)
                .change(
                  (s) => s.copyWith(
                    quranReaderMode: (s.quranReaderMode + 1) % 3,
                  ),
                ),
          ),
          IconButton(
            tooltip: l10n.textSize,
            icon: const Icon(Icons.format_size_rounded),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              useRootNavigator: true,
              builder: (_) => const _FontSizeSheet(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(
            children: [
              // Tapping the page number opens the index too.
              TextButton(
                onPressed: _openIndex,
                child: Text(
                  arabicDigits(_page),
                  style: const TextStyle(fontFamily: quranFont, fontSize: 20),
                ),
              ),
              const Spacer(),
              FilledButton.tonalIcon(
                onPressed: _logReading,
                icon: const Icon(Icons.check_rounded),
                label: Text(l10n.readUpToHere),
              ),
            ],
          ),
        ),
      ),
      body: AsyncView<Mushaf>(
        value: ref.watch(mushafProvider),
        data: (mushaf) => PageView.builder(
          controller: _controller,
          itemCount: Mushaf.pageCount,
          onPageChanged: (index) {
            setState(() => _page = index + 1);
            ref.read(lastMushafPageProvider.notifier).set(index + 1);
          },
          itemBuilder: (context, index) => _MushafPage(
            key: ValueKey(index),
            mushaf: mushaf,
            page: index + 1,
            mode: mode,
            fontSize: fontSize,
          ),
        ),
      ),
    );
  }
}

class _MushafPage extends StatefulWidget {
  const _MushafPage({
    super.key,
    required this.mushaf,
    required this.page,
    required this.mode,
    required this.fontSize,
  });

  final Mushaf mushaf;
  final int page;
  final MushafMode mode;
  final double fontSize;

  @override
  State<_MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends State<_MushafPage> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  TapGestureRecognizer _onTap(AyahRef ref) {
    final r = TapGestureRecognizer()
      ..onTap = () => _showAyah(context, widget.mushaf, ref);
    _recognizers.add(r);
    return r;
  }

  /// The page's ayat, split where a new surah starts.
  List<List<AyahRef>> _segments() {
    final segments = <List<AyahRef>>[];
    for (final ref in Mushaf.ayahsOnPage(widget.page)) {
      if (segments.isEmpty || ref.ayah == 1) segments.add([]);
      segments.last.add(ref);
    }
    return segments;
  }

  @override
  Widget build(BuildContext context) {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final mushaf = widget.mushaf;
    final arabicStyle = TextStyle(
      fontFamily: quranFont,
      fontSize: widget.fontSize,
      height: 2.1,
      color: scheme.onSurface,
    );
    final markerStyle = arabicStyle.copyWith(color: scheme.primary);

    final children = <Widget>[];
    for (final segment in _segments()) {
      final first = segment.first;
      if (first.ayah == 1) {
        children.add(_SurahHeader(surah: first.surah));
        if (first.surah != 1 && first.surah != 9) {
          children.add(
            Text(
              mushaf.basmala,
              textAlign: TextAlign.center,
              style: arabicStyle,
            ),
          );
        }
      }

      if (widget.mode == MushafMode.arabic) {
        children.add(
          Text.rich(
            TextSpan(
              children: [
                for (final ref in segment) ...[
                  TextSpan(
                    text: '${mushaf.arabicForDisplay(ref)} ',
                    recognizer: _onTap(ref),
                  ),
                  TextSpan(
                    text: '۝${arabicDigits(ref.ayah)} ',
                    style: markerStyle,
                  ),
                ],
              ],
            ),
            textAlign: TextAlign.justify,
            textDirection: TextDirection.rtl,
            style: arabicStyle,
          ),
        );
      } else {
        for (final ref in segment) {
          children.add(
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _showAyah(context, mushaf, ref),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.mode == MushafMode.both)
                      Text(
                        '${mushaf.arabicForDisplay(ref)} '
                        '۝${arabicDigits(ref.ayah)}',
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: arabicStyle,
                      ),
                    Text(
                      '${ref.ayah}. ${mushaf.english(ref)}',
                      textAlign: TextAlign.left,
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.6,
                        color: widget.mode == MushafMode.both
                            ? scheme.onSurfaceVariant
                            : scheme.onSurface,
                      ),
                    ),
                    if (widget.mode == MushafMode.both)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Divider(color: scheme.outlineVariant),
                      ),
                  ],
                ),
              ),
            ),
          );
        }
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: scheme.primary.withValues(alpha: 0.25),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

/// The decorated band that opens each surah.
class _SurahHeader extends StatelessWidget {
  const _SurahHeader({required this.surah});

  final int surah;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final info = surahInfo[surah - 1];
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: [
            scheme.primaryContainer.withValues(alpha: 0.4),
            scheme.primaryContainer,
            scheme.primaryContainer.withValues(alpha: 0.4),
          ],
        ),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.5)),
      ),
      child: Text(
        'سُورَةُ ${info.$2}',
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontFamily: quranFont,
          fontSize: 24,
          color: scheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

/// An ayah with its translation, and copy / log actions.
Future<void> _showAyah(BuildContext context, Mushaf mushaf, AyahRef ref) {
  final l10n = context.l10n;
  final info = surahInfo[ref.surah - 1];
  final arabic = mushaf.arabicForDisplay(ref);
  final english = mushaf.english(ref);
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) {
      final theme = Theme.of(context);
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${info.$2} · ${l10n.ayahNumber(ref.ayah)}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              arabic,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                fontFamily: quranFont,
                fontSize: 26,
                height: 2,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              english,
              textDirection: TextDirection.ltr,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 4),
            Text(
              'Saheeh International',
              textDirection: TextDirection.ltr,
              style: theme.textTheme.labelSmall,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.copy_rounded),
              label: Text(l10n.copyAyah),
              onPressed: () async {
                final navigator = Navigator.of(context);
                await Clipboard.setData(
                  ClipboardData(
                    text:
                        '$arabic\n\n$english\n\n'
                        '(${info.$2} ${ref.surah}:${ref.ayah})',
                  ),
                );
                navigator.pop();
              },
            ),
          ],
        ),
      );
    },
  );
}

/// Bigger or smaller Arabic text.
class _FontSizeSheet extends ConsumerWidget {
  const _FontSizeSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final size = ref.watch(settingsProvider.select((s) => s.quranFontSize));
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.textSize),
          Slider(
            value: size.toDouble(),
            min: 18,
            max: 44,
            divisions: 13,
            label: '$size',
            onChanged: (v) => ref
                .read(settingsProvider.notifier)
                .change((s) => s.copyWith(quranFontSize: v.round())),
          ),
          Text(
            'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
            textDirection: TextDirection.rtl,
            style: TextStyle(fontFamily: quranFont, fontSize: size.toDouble()),
          ),
        ],
      ),
    );
  }
}

/// Go to a page: a slider over all 604 pages (showing where you will land),
/// the 30 ajza', and every surah.
class _GoToPageSheet extends StatefulWidget {
  const _GoToPageSheet({required this.current});

  final int current;

  @override
  State<_GoToPageSheet> createState() => _GoToPageSheetState();
}

class _GoToPageSheetState extends State<_GoToPageSheet> {
  late int _page = widget.current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = context.languageCode;
    final first = Mushaf.ayahsOnPage(_page).first;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(
            l10n.goToPage,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              l10n.mushafPageOf(surahName(first.surah, language), _page),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Center(child: Text(l10n.juzNumber(juzOfPage(_page)))),
          Row(
            children: [
              IconButton(
                tooltip: l10n.decrease,
                onPressed: _page > 1 ? () => setState(() => _page--) : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              Expanded(
                child: Slider(
                  value: _page.toDouble(),
                  min: 1,
                  max: Mushaf.pageCount.toDouble(),
                  divisions: Mushaf.pageCount - 1,
                  label: '$_page',
                  onChanged: (v) => setState(() => _page = v.round()),
                ),
              ),
              IconButton(
                tooltip: l10n.increase,
                onPressed: _page < Mushaf.pageCount
                    ? () => setState(() => _page++)
                    : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(_page),
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(l10n.goToPageN(_page)),
          ),
          const SizedBox(height: 20),
          Text(l10n.juzTab, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var j = 1; j <= 30; j++)
                ChoiceChip(
                  label: Text('$j'),
                  selected: juzOfPage(_page) == j,
                  onSelected: (_) =>
                      Navigator.of(context).pop(Mushaf.juzStartPage(j)),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(l10n.surahsTab, style: theme.textTheme.titleSmall),
          for (var s = 1; s <= surahInfo.length; s++)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                radius: 16,
                backgroundColor: scheme.primaryContainer,
                child: Text(
                  '$s',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              title: Text(surahName(s, language)),
              trailing: Text(l10n.pageShort(Mushaf.surahStartPage(s))),
              onTap: () => Navigator.of(context).pop(Mushaf.surahStartPage(s)),
            ),
        ],
      ),
    );
  }
}
