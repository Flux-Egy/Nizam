import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../domain/best_study_time.dart';
import 'study_providers.dart';

/// "Your best study time", worked out from when past sessions happened.
class BestStudyTimeCard extends ConsumerWidget {
  const BestStudyTimeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sessions = ref.watch(studySessionsProvider).value ?? const [];
    final best = BestStudyTime.from(sessions);
    String hour(int h) =>
        TimeOfDay(hour: h, minute: 0).format(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.bestStudyTimeTitle,
            icon: Icons.schedule_rounded,
          ),
          Text(
            key: const Key('best-study-time'),
            best == null
                ? l10n.bestStudyTimeEmpty
                : l10n.bestStudyTimeBody(
                    hour(best.startHour),
                    hour(best.endHour),
                    (best.share * 100).round(),
                  ),
          ),
        ],
      ),
    );
  }
}
