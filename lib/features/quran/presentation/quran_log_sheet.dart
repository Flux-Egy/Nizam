import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/quran_index.dart';
import 'quran_providers.dart';

/// Opens the sheet for logging pages read.
Future<void> showQuranLogSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => const QuranLogSheet(),
    );

class QuranLogSheet extends ConsumerStatefulWidget {
  const QuranLogSheet({super.key});

  @override
  ConsumerState<QuranLogSheet> createState() => _QuranLogSheetState();
}

class _QuranLogSheetState extends ConsumerState<QuranLogSheet> {
  late int _from;
  late int _pages;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _from = ref.read(quranProgressProvider).nextPage;
    final goal = ref.read(settingsProvider).quranDailyPages;
    final doneToday = ref.read(quranProgressProvider).pagesToday;
    // Suggest what is left of today's goal, or one page.
    _pages = (goal - doneToday).clamp(1, quranPages);
  }

  int get _to => _from + _pages - 1;

  Future<void> _save() async {
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    await ref.read(quranActionsProvider).log(_from, _to);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final language = context.languageCode;
    final last = _to > quranPages ? _to - quranPages : _to;

    Widget stepper(String label, int value, ValueChanged<int> onChanged,
        {required int min, required int max}) {
      return Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
          IconButton.filledTonal(
            tooltip: l10n.decrease,
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_rounded),
          ),
          SizedBox(
            width: 52,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton.filledTonal(
            tooltip: l10n.increase,
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.quranLogTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          stepper(
            l10n.quranFromPage,
            _from,
            (v) => setState(() => _from = v),
            min: 1,
            max: quranPages,
          ),
          const SizedBox(height: 8),
          stepper(
            l10n.quranPagesRead,
            _pages,
            (v) => setState(() => _pages = v),
            min: 1,
            max: quranPages,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.quranRangeSummary(
              surahOfPage(_from).name(language),
              _from,
              surahOfPage(last).name(language),
              last,
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
