import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../l10n/l10n.dart';
import '../domain/wind_down.dart';

/// Which wind-down steps are ticked today. Saved per day on the phone.
final windDownProvider = NotifierProvider<WindDownController, Set<String>>(
  WindDownController.new,
);

class WindDownController extends Notifier<Set<String>> {
  String get _key => 'wind_down_${dayKey(ref.read(todayProvider))}';

  @override
  Set<String> build() {
    final key = 'wind_down_${dayKey(ref.watch(todayProvider))}';
    return {...?ref.watch(sharedPreferencesProvider).getStringList(key)};
  }

  Future<void> toggle(String step) async {
    final next = state.contains(step)
        ? ({...state}..remove(step))
        : {...state, step};
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setStringList(_key, next.toList());
  }
}

/// The evening wind-down checklist.
class WindDownScreen extends ConsumerWidget {
  const WindDownScreen({super.key});

  String _label(String step, dynamic l10n) => switch (step) {
    'screens' => l10n.windDownScreens,
    'lights' => l10n.windDownLights,
    'wudu' => l10n.windDownWudu,
    'adhkar' => l10n.windDownAdhkar,
    _ => l10n.windDownAlarm,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final done = ref.watch(windDownProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.windDownTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 32),
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(l10n.windDownIntro),
          ),
          for (final step in windDownSteps)
            CheckboxListTile(
              key: Key('wind-down-$step'),
              value: done.contains(step),
              title: Text(_label(step, l10n)),
              onChanged: (_) =>
                  ref.read(windDownProvider.notifier).toggle(step),
            ),
        ],
      ),
    );
  }
}
