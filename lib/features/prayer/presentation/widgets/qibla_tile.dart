import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/l10n.dart';
import '../../../settings/presentation/settings_controller.dart';
import '../../domain/qibla.dart';

/// A shortcut to the Qibla compass, with the bearing already worked out.
class QiblaTile extends ConsumerWidget {
  const QiblaTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final location = ref.watch(
      settingsProvider.select((s) => s.prayerLocation),
    );
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      onTap: () => context.push(AppRoutes.qibla),
      child: ListTile(
        leading: Icon(
          Icons.explore_rounded,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(l10n.qiblaTitle),
        subtitle: Text(
          location == null
              ? l10n.qiblaNeedsLocation
              : l10n.qiblaBearing(
                  qiblaBearing(location.latitude, location.longitude).round(),
                ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
