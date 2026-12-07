import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.g.dart';

/// Selects the value the numeric keypad edits, for example Sets, Reps or Load.
class SpotterValueTile extends StatelessWidget {
  const SpotterValueTile({
    super.key,
    required this.label,
    required this.value,
    required this.selected,
    required this.onPressed,
    this.unit,
  });

  final String label;
  final String value;
  final String? unit;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labelColor = selected ? scheme.primary : scheme.onSurfaceVariant;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: onPressed,
        style:
            OutlinedButton.styleFrom(
              alignment: AlignmentDirectional.centerStart,
              foregroundColor: scheme.onSurface,
              backgroundColor: selected
                  ? scheme.surfaceContainerHighest
                  : scheme.surface,
              minimumSize: const Size(
                SpotterSize.tapTarget,
                SpotterSize.entryTileHeight,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: SpotterSpace.sm,
                vertical: SpotterSpace.xs,
              ),
              visualDensity: VisualDensity.standard,
            ).copyWith(
              overlayColor: SpotterTheme.stateLayer(scheme.onSurface),
              side: WidgetStateProperty.resolveWith((states) {
                final focused = states.contains(WidgetState.focused);
                return BorderSide(
                  color: selected || focused ? scheme.primary : scheme.outline,
                  width: focused
                      ? SpotterSize.focusRing
                      : selected
                      ? SpotterSize.borderThick
                      : SpotterSize.borderThin,
                );
              }),
            ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(color: labelColor),
            ),
            const SizedBox(height: SpotterSpace.xs),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: value, style: SpotterType.numericTile),
                  if (unit != null)
                    TextSpan(
                      text: ' $unit',
                      style: theme.textTheme.labelMedium,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
