import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../domain/nizam_module.dart';
import 'settings_controller.dart';

String moduleLabel(AppLocalizations l10n, NizamModule module) =>
    switch (module) {
      NizamModule.planner => l10n.plannerTitle,
      NizamModule.study => l10n.studyTitle,
      NizamModule.gym => l10n.gymTitle,
      NizamModule.stats => l10n.statsTitle,
      NizamModule.achievements => l10n.achievementsTitle,
      NizamModule.report => l10n.reportTitle,
      NizamModule.diary => l10n.diaryTitle,
      NizamModule.life => l10n.lifeTitle,
      NizamModule.recovery => l10n.recoveryTitle,
    };

/// One switch per module, so the app only shows what the user wants.
class SectionsScreen extends ConsumerWidget {
  const SectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sectionsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
            child: Text(l10n.sectionsHint),
          ),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.account_balance_wallet_outlined),
                  title: Text(l10n.moneyTitle),
                  value: settings.moneyEnabled,
                  onChanged: (v) =>
                      controller.change((s) => s.copyWith(moneyEnabled: v)),
                ),
                ListTile(
                  contentPadding: const EdgeInsetsDirectional.only(
                    start: 72,
                    end: 16,
                  ),
                  title: Text(l10n.financeSettingsTitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(AppRoutes.financeSettings),
                ),
                for (final module in NizamModule.values)
                  SwitchListTile(
                    title: Text(moduleLabel(l10n, module)),
                    value: !settings.hiddenModules.contains(module.name),
                    onChanged: (v) => controller.setModuleVisible(module.name, v),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
