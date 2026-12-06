import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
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
    final scheme = theme.colorScheme;
    final canDecrease = value > min;
    final canIncrease = value < max;
    void decrease() => onChanged(value - 1);
    void increase() => onChanged(value + 1);
    final valueStyle = SpotterType.numericMedium.copyWith(
      color: scheme.onSurface,
      fontFamily: SpotterType.fontFamily,
    );
    final controlStyle =
        IconButton.styleFrom(
          foregroundColor: scheme.onSurface,
          backgroundColor: scheme.surfaceContainerLowest,
          disabledForegroundColor: scheme.onSurfaceVariant,
          disabledBackgroundColor: scheme.surfaceContainerHighest,
        ).copyWith(
          overlayColor: SpotterTheme.stateLayer(scheme.onSurface),
          side: WidgetStateProperty.resolveWith((states) {
            final focused = states.contains(WidgetState.focused);
            return BorderSide(
              color: focused ? scheme.primary : scheme.outline,
              width: focused ? SpotterSize.focusRing : SpotterSize.borderThin,
            );
          }),
        );

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: SpotterSpace.sm,
      runSpacing: SpotterSpace.xs,
      children: [
        Text(label, style: theme.textTheme.titleMedium),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: SpotterSize.tapTarget,
              child: IconButton.outlined(
                onPressed: canDecrease ? decrease : null,
                tooltip: 'Decrease $label',
                style: controlStyle,
                icon: const Icon(Icons.remove),
              ),
            ),
            const SizedBox(width: SpotterSpace.xs),
            Flexible(
              child: SizedBox(
                width: _valueWidth(context, valueStyle),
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
                    style: valueStyle,
                  ),
                ),
              ),
            ),
            const SizedBox(width: SpotterSpace.xs),
            SizedBox.square(
              dimension: SpotterSize.tapTarget,
              child: IconButton.outlined(
                onPressed: canIncrease ? increase : null,
                tooltip: 'Increase $label',
                style: controlStyle,
                icon: const Icon(Icons.add),
              ),
            ),
          ],
        ),
      ],
    );
  }

  double _valueWidth(BuildContext context, TextStyle style) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    var width = SpotterSize.tapTarget;
    // The bounds cover the longest tabular value of each sign.
    for (final bound in [min, max]) {
      painter
        ..text = TextSpan(text: '$bound', style: style)
        ..layout();
      width = math.max(width, painter.width.ceilToDouble());
    }
    painter.dispose();
    return width;
  }
}
