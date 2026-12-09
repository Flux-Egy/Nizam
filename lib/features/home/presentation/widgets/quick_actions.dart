import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/providers.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/nizam_theme.dart';
import '../../../../l10n/l10n.dart';
import '../../../settings/domain/nizam_module.dart';
import '../../../settings/presentation/settings_controller.dart';
import '../../../health/presentation/health_providers.dart';
import '../../../quran/presentation/mushaf/mushaf_providers.dart';
import '../../../study/presentation/study_providers.dart';
import '../../../tasks/presentation/task_editor_sheet.dart';

/// One-tap shortcuts for the things done many times a day.
class QuickActions extends ConsumerWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final actions = <(IconData, String, Color, VoidCallback)>[
      (
        Icons.add_task_rounded,
        l10n.newTask,
        colors.blue,
        () => showTaskEditor(context, initialDueDay: ref.read(todayProvider)),
      ),
      (
        Icons.water_drop_rounded,
        l10n.quickWater,
        colors.blue,
        () async {
          final messenger = ScaffoldMessenger.of(context);
          HapticFeedback.lightImpact();
          // Count before saving: the stored value updates a moment later.
          final glasses = ref.read(todayLogProvider).waterGlasses + 1;
          await ref.read(healthActionsProvider).addWater(1);
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(l10n.waterLogged(glasses)),
                duration: const Duration(seconds: 2),
              ),
            );
        },
      ),
      (
        Icons.timer_rounded,
        l10n.startFocus,
        colors.purple,
        () => context.push(
          ref.read(activeSubjectsProvider).isEmpty
              ? AppRoutes.study
              : AppRoutes.focus,
        ),
      ),
      (
        Icons.auto_stories_rounded,
        l10n.continueReading,
        colors.green,
        () => context.push(
          AppRoutes.mushafPage(ref.read(lastMushafPageProvider)),
        ),
      ),
      (
        Icons.directions_run_rounded,
        l10n.logActivity,
        colors.orange,
        () => context.push(AppRoutes.body),
      ),
      (
        Icons.edit_note_rounded,
        l10n.diaryWrite,
        colors.amber,
        () => context.push(AppRoutes.diary),
      ),
      if (!ref.watch(
        settingsProvider.select(
          (s) => s.hiddenModules.contains(NizamModule.recovery.name),
        ),
      ))
        (
          Icons.shield_rounded,
          l10n.recoveryUrgeNow,
          colors.blue,
          () => context.push(AppRoutes.recoveryUrge),
        ),
    ];

    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        itemCount: actions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (icon, label, color, onTap) = actions[i];
          return Material(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(23),
            child: InkWell(
              borderRadius: BorderRadius.circular(23),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: color),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
