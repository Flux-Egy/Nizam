import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

/// A label with − value + buttons.
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.step = 1,
    this.min = 0,
    this.max = 100000,
    this.format,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final int step;
  final int min;
  final int max;

  /// How the value is shown; plain digits by default.
  final String Function(int value)? format;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
        IconButton.filledTonal(
          tooltip: l10n.decrease,
          onPressed: value - step >= min
              ? () => onChanged(value - step)
              : null,
          icon: const Icon(Icons.remove_rounded),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 64),
          child: Text(
            format?.call(value) ?? '$value',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        IconButton.filledTonal(
          tooltip: l10n.increase,
          onPressed: value + step <= max
              ? () => onChanged(value + step)
              : null,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}
