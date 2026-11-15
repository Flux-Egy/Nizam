import 'package:material_ui/material_ui.dart';

/// A tiny bar chart: one bar per value, with an optional label under each.
class MiniBars extends StatelessWidget {
  const MiniBars({
    super.key,
    required this.values,
    required this.color,
    this.labels,
    this.height = 64,
    this.maxValue,
  });

  final List<num> values;
  final List<String>? labels;
  final Color color;
  final double height;

  /// The value of a full-height bar; the largest value by default.
  final num? maxValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final top = maxValue ??
        values.fold<num>(0, (m, v) => v > m ? v : m);
    // Follows the reading direction: in Arabic the oldest day is on the
    // right, like every other list in the app.
    return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: top <= 0
                          ? 3
                          : (values[i] / top * height).clamp(3, height).toDouble(),
                      decoration: BoxDecoration(
                        color: values[i] > 0
                            ? color
                            : theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    if (labels != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        labels![i],
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      );
  }
}
