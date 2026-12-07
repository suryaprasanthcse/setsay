import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.g.dart';

/// A thumb-sized keypad. The caller owns the active value and decides when a
/// decimal point or deletion is available.
class SpotterNumericKeypad extends StatelessWidget {
  const SpotterNumericKeypad({
    super.key,
    required this.onDigit,
    this.onDecimal,
    this.onBackspace,
  });

  final ValueChanged<int> onDigit;
  final VoidCallback? onDecimal;
  final VoidCallback? onBackspace;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final buttonStyle =
        OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          backgroundColor: scheme.surfaceContainerHigh,
          disabledForegroundColor: scheme.onSurfaceVariant,
          disabledBackgroundColor: scheme.surfaceContainerLow,
          minimumSize: const Size(
            SpotterSize.tapTarget,
            SpotterSize.keypadKeyHeight,
          ),
          padding: const EdgeInsets.all(SpotterSpace.xs),
          textStyle: SpotterType.numericMedium,
          visualDensity: VisualDensity.standard,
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

    Widget key(Widget label, VoidCallback? onPressed) => Expanded(
      child: OutlinedButton(
        onPressed: onPressed,
        style: buttonStyle,
        child: label,
      ),
    );

    Widget digit(int value) => key(Text('$value'), () => onDigit(value));

    const gap = SizedBox(width: SpotterSpace.sm);
    const rowGap = SizedBox(height: SpotterSpace.sm);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final first in [1, 4, 7]) ...[
          Row(
            children: [
              digit(first),
              gap,
              digit(first + 1),
              gap,
              digit(first + 2),
            ],
          ),
          rowGap,
        ],
        Row(
          children: [
            key(const Text('.', semanticsLabel: 'Decimal point'), onDecimal),
            gap,
            digit(0),
            gap,
            key(
              const Icon(
                Icons.backspace_outlined,
                semanticLabel: 'Delete digit',
              ),
              onBackspace,
            ),
          ],
        ),
      ],
    );
  }
}
