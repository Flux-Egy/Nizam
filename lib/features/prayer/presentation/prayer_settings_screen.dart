import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/system_location.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/cities.dart';
import '../domain/prayer.dart';
import '../domain/prayer_times.dart';
import 'prayer_labels.dart';
import 'prayer_providers.dart';

/// Where and how prayer times are calculated.
class PrayerSettingsScreen extends ConsumerWidget {
  const PrayerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final location = settings.prayerLocation;
    final times = ref.watch(todayPrayerTimesProvider);

    Future<void> changed() =>
        ref.read(prayerControllerProvider).resyncReminders();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.prayerSettingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _Title(l10n.location),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.location_city_rounded),
                  title: Text(l10n.chooseCity),
                  subtitle: Text(location?.name ?? l10n.noLocationYet),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickCity(context, ref),
                ),
                ListTile(
                  leading: const Icon(Icons.my_location_rounded),
                  title: Text(l10n.useMyLocation),
                  subtitle: Text(l10n.useMyLocationHint),
                  onTap: () => _useMyLocation(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _Title(l10n.calculationMethod),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final method in CalculationMethod.values)
                  ListTile(
                    title: Text(calculationMethodLabel(l10n, method)),
                    selected: method == settings.calculationMethod,
                    trailing: method == settings.calculationMethod
                        ? const Icon(Icons.check_rounded)
                        : null,
                    onTap: () async {
                      await controller.setCalculationMethod(method);
                      await changed();
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _Title(l10n.asrMethod),
          AppCard(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<AsrMethod>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: AsrMethod.standard,
                  label: Text(l10n.asrStandard),
                ),
                ButtonSegment(
                  value: AsrMethod.hanafi,
                  label: Text(l10n.asrHanafi),
                ),
              ],
              selected: {settings.asrMethod},
              onSelectionChanged: (value) async {
                await controller.setAsrMethod(value.first);
                await changed();
              },
            ),
          ),
          if (times != null) ...[
            const SizedBox(height: 16),
            _Title(l10n.todayTimes),
            AppCard(
              child: Column(
                children: [
                  for (final (label, time) in [
                    (prayerName(l10n, Prayer.fajr), times.fajr),
                    (l10n.prayerSunrise, times.sunrise),
                    (prayerName(l10n, Prayer.dhuhr), times.dhuhr),
                    (prayerName(l10n, Prayer.asr), times.asr),
                    (prayerName(l10n, Prayer.maghrib), times.maghrib),
                    (prayerName(l10n, Prayer.isha), times.isha),
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              label,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                          Text(
                            DateFormat.jm(l10n.localeName).format(time),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pickCity(BuildContext context, WidgetRef ref) async {
    final city = await showModalBottomSheet<City>(
      context: context,
      useSafeArea: true,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => const CityPickerSheet(),
    );
    if (city == null || !context.mounted) return;
    await ref
        .read(settingsProvider.notifier)
        .setPrayerLocation(
          city.toLocation(context.languageCode),
          method: city.method,
        );
    await ref.read(prayerControllerProvider).resyncReminders();
  }

  Future<void> _useMyLocation(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(SnackBar(content: Text(l10n.findingLocation)));
    final position = await SystemLocation.current();
    messenger.hideCurrentSnackBar();
    if (position == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.locationFailed)));
      return;
    }
    await ref
        .read(settingsProvider.notifier)
        .setPrayerLocation(
          PrayerLocation(
            name: l10n.myLocation,
            latitude: position.latitude,
            longitude: position.longitude,
          ),
        );
    await ref.read(prayerControllerProvider).resyncReminders();
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

/// A searchable list of the bundled cities. Pops the chosen [City].
class CityPickerSheet extends StatefulWidget {
  const CityPickerSheet({super.key});

  @override
  State<CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends State<CityPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = context.languageCode;
    final query = _query.trim().toLowerCase();
    final cities = [
      for (final city in bundledCities)
        if (query.isEmpty ||
            city.nameAr.contains(query) ||
            city.nameEn.toLowerCase().contains(query))
          city,
    ];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              autofocus: false,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: l10n.searchCity,
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              itemCount: cities.length,
              itemBuilder: (context, index) {
                final city = cities[index];
                return ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(city.name(language)),
                  subtitle: Text(
                    calculationMethodLabel(l10n, city.method),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => Navigator.of(context).pop(city),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
