import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/daily_quote.dart';
import '../home_providers.dart';

/// The ayah / hadith / saying of the day. Tap the refresh icon for another.
class QuoteCard extends ConsumerWidget {
  const QuoteCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final quote = ref.watch(dailyQuoteProvider);

    final (icon, label) = switch (quote.kind) {
      QuoteKind.ayah => (Icons.auto_stories_rounded, l10n.quoteAyah),
      QuoteKind.hadith => (Icons.format_quote_rounded, l10n.quoteHadith),
      QuoteKind.wisdom => (Icons.lightbulb_rounded, l10n.quoteWisdom),
    };
    // Ayat are set between the traditional ornate brackets.
    final text = quote.kind == QuoteKind.ayah
        ? '﴿ ${quote.text} ﴾'
        : quote.text;

    return AppCard(
      color: scheme.secondaryContainer.withValues(alpha: 0.55),
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: scheme.secondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.secondary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.quoteAnother,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                onPressed: () => ref.read(quoteOffsetProvider.notifier).next(),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Column(
                key: ValueKey(quote.text),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Quotes are always Arabic, whatever the app language.
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      text,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        height: 1.9,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                  if (quote.source.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      quote.source,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
