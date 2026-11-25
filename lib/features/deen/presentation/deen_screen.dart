import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../l10n/l10n.dart';
import '../../adhkar/presentation/widgets/adhkar_card.dart';
import '../../prayer/presentation/widgets/next_prayer_card.dart';
import '../../prayer/presentation/widgets/prayer_week_card.dart';
import '../../prayer/presentation/widgets/qibla_tile.dart';
import '../../prayer/presentation/widgets/today_prayers_card.dart';
import '../../quran/presentation/widgets/quran_card.dart';
import '../../settings/presentation/settings_controller.dart';
import 'hijri_card.dart';
import 'tasbeeh_tile.dart';

/// The worship tab: prayers, adhkar, the Quran wird and the Qibla.
class DeenScreen extends ConsumerWidget {
  const DeenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final hasLocation = ref.watch(
      settingsProvider.select((s) => s.prayerLocation != null),
    );

    final cards = <Widget>[
      if (hasLocation) ...const [
        NextPrayerCard(),
        TodayPrayersCard(),
      ] else
        const _SetupCard(),
      const QuranCard(),
      const AdhkarCard(),
      const HijriCard(),
      const TasbeehTile(),
      if (hasLocation) const PrayerWeekCard(),
      const QiblaTile(),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.deenTitle)),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, index) =>
            FadeSlideIn(index: index, child: cards[index]),
      ),
    );
  }
}

/// Asks for a city before prayer times can be shown.
class _SetupCard extends StatelessWidget {
  const _SetupCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.mosque_rounded, size: 36, color: scheme.primary),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.prayerSetupTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.prayerSetupMessage,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => context.push(AppRoutes.prayerSettings),
            icon: const Icon(Icons.place_outlined),
            label: Text(l10n.chooseCity),
          ),
        ],
      ),
    );
  }
}
