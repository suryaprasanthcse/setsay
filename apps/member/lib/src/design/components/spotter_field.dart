import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.g.dart';

/// How sure the parser is about a field (COMPILER_PIPELINE.md §8).
enum SpotterConfidence { high, low }

/// One field of a logged set, such as load or reps, as the confirm card
/// shows it (COMPILER_PIPELINE.md §10).
///
/// A low-confidence value gets a dashed underline and a Check label with an
/// icon. An AI-filled value gets an [SpotterAiBadge]. Screen readers hear the
/// label, value, unit and any marks together.
class SpotterField extends StatelessWidget {
  const SpotterField({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.confidence = SpotterConfidence.high,
    this.aiFilled = false,
    this.onTap,
  });

  final String label;
  final String value;
  final String? unit;
  final SpotterConfidence confidence;
  final bool aiFilled;

  /// Opens the editor for this field.
  final VoidCallback? onTap;

  bool get _low => confidence == SpotterConfidence.low;

  String get semanticsLabel => [
    '$label: $value${unit == null ? '' : ' $unit'}',
    if (_low) 'low confidence, please check',
    if (aiFilled) 'filled by AI',
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = context.statusColors;
    final warning = status.warning;
    final foreground = _low ? status.onWarningContainer : scheme.onSurface;
    final supporting = _low
        ? status.onWarningContainer
        : scheme.onSurfaceVariant;
    final shape = BorderRadius.circular(SpotterRadius.md);

    final valueStyle = SpotterType.numericMedium.copyWith(
      color: foreground,
      decoration: _low ? TextDecoration.underline : null,
      decorationStyle: _low ? TextDecorationStyle.dashed : null,
      decorationColor: _low ? warning : null,
      decorationThickness: _low ? SpotterSize.borderThick : null,
    );

    final content = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: SpotterSize.tapTarget,
        minWidth: SpotterSize.tapTarget,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: SpotterSpace.md,
          vertical: SpotterSpace.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: SpotterSpace.xs,
                    runSpacing: SpotterSpace.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: supporting,
                        ),
                      ),
                      if (aiFilled) const SpotterAiBadge(),
                      if (_low)
                        DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(color: warning),
                            borderRadius: BorderRadius.circular(
                              SpotterRadius.full,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: SpotterSpace.sm,
                              vertical: SpotterSpace.xxs,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.help_outline,
                                  color: warning,
                                  size: SpotterSize.iconSmall,
                                ),
                                const SizedBox(width: SpotterSpace.xs),
                                Flexible(
                                  child: Text(
                                    'Check',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(color: supporting),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: SpotterSpace.xs),
                  Icon(
                    Icons.edit_outlined,
                    color: supporting,
                    size: SpotterSize.iconSmall,
                  ),
                ],
              ],
            ),
            const SizedBox(height: SpotterSpace.xxs),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: value, style: valueStyle),
                  if (unit != null)
                    TextSpan(
                      text: ' $unit',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: supporting,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticsLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: _low ? status.warningContainer : scheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: shape,
          side: BorderSide(
            color: _low ? warning : scheme.outline,
            width: SpotterSize.borderThin,
          ),
        ),
        child: onTap == null
            ? content
            : InkWell(
                onTap: onTap,
                enableFeedback: false,
                borderRadius: shape,
                overlayColor: SpotterTheme.stateLayer(foreground),
                child: content,
              ),
      ),
    );
  }
}

/// Marks a value the AI fallback filled in (COMPILER_PIPELINE.md §10.2).
class SpotterAiBadge extends StatelessWidget {
  const SpotterAiBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      label: 'filled by AI',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.tertiaryContainer,
          borderRadius: BorderRadius.circular(SpotterRadius.full),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SpotterSpace.sm,
            vertical: SpotterSpace.xxs,
          ),
          child: Text(
            'AI',
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onTertiaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}
