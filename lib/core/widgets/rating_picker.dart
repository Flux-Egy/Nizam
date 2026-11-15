import 'package:material_ui/material_ui.dart';

/// Picks a 1–5 rating with five faces, from awful to great. Tapping the
/// selected face again clears it.
class RatingPicker extends StatelessWidget {
  const RatingPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int? value;
  final ValueChanged<int?> onChanged;

  static const List<IconData> faces = [
    Icons.sentiment_very_dissatisfied_rounded,
    Icons.sentiment_dissatisfied_rounded,
    Icons.sentiment_neutral_rounded,
    Icons.sentiment_satisfied_rounded,
    Icons.sentiment_very_satisfied_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            tooltip: '$i/5',
            isSelected: value == i,
            iconSize: 32,
            color: value == i ? scheme.primary : scheme.outline,
            onPressed: () => onChanged(value == i ? null : i),
            icon: Icon(faces[i - 1]),
          ),
      ],
    );
  }
}
