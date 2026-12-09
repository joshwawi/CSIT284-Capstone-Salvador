import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final label = switch (value) {
      1 => 'Needs improvement',
      2 => 'Below expectations',
      3 => 'Satisfactory',
      4 => 'Very good',
      5 => 'Excellent',
      _ => 'Select 1 to 5 stars',
    };

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            final starValue = index + 1;
            final selected = starValue <= value;
            return IconButton(
              key: Key('rating-$starValue'),
              onPressed: () => onChanged(starValue),
              iconSize: 42,
              tooltip: '$starValue stars',
              style: IconButton.styleFrom(
                foregroundColor: selected
                    ? Colors.amber.shade800
                    : colorScheme.outline,
              ),
              icon: Icon(
                selected ? Icons.star_rounded : Icons.star_outline_rounded,
              ),
            );
          }),
        ),
        Text(
          value == 0 ? label : '$value out of 5 · $label',
          key: const Key('selected-rating'),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: value == 0 ? FontWeight.normal : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
