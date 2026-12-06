import 'package:material_ui/material_ui.dart';

import '../tokens.g.dart';

/// Edits a whole-number count, such as sets or reps, with minus and plus
/// buttons (COMPILER_PIPELINE.md §10.3). Screen readers can also adjust it
/// with the increase and decrease actions.
class SpotterCountStepper extends StatelessWidget {
  const SpotterCountStepper({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 99,
  }) : assert(min <= value && value <= max);

  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canDecrease = value > min;
    final canIncrease = value < max;
    void decrease() => onChanged(value - 1);
    void increase() => onChanged(value + 1);

    return Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.titleMedium)),
        IconButton.filledTonal(
          onPressed: canDecrease ? decrease : null,
          tooltip: 'Decrease $label',
          icon: const Icon(Icons.remove),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: SpotterSize.tapTarget),
          child: Semantics(
            label: label,
            value: '$value',
            increasedValue: canIncrease ? '${value + 1}' : null,
            decreasedValue: canDecrease ? '${value - 1}' : null,
            onIncrease: canIncrease ? increase : null,
            onDecrease: canDecrease ? decrease : null,
            excludeSemantics: true,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: SpotterType.numericMedium.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
        IconButton.filledTonal(
          onPressed: canIncrease ? increase : null,
          tooltip: 'Increase $label',
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
