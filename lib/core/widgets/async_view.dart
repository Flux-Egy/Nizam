import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

/// Renders an [AsyncValue]: a spinner while loading, a message on error, and
/// [data] once the value is there.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.data});

  final AsyncValue<T> value;
  final Widget Function(T value) data;

  @override
  Widget build(BuildContext context) {
    return value.when(
      // Keep showing the previous data while a stream re-emits.
      skipLoadingOnReload: true,
      data: data,
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            '${context.l10n.genericError}\n$error',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
