import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.g.dart';

/// What a [SpotterButton] is for, which sets its emphasis.
enum SpotterButtonVariant {
  /// The one main action on a screen, such as Save.
  primary,

  /// A supporting action, such as Re-record.
  secondary,

  /// An action that throws work away, such as Discard.
  destructive,

  /// A low-emphasis action, such as Undo in a bar.
  quiet,
}

/// A labelled button at least the tap-target size. Pass a null [onPressed]
/// to show it disabled.
class SpotterButton extends StatelessWidget {
  const SpotterButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = SpotterButtonVariant.primary,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final SpotterButtonVariant variant;

  /// Whether the button fills the available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (foreground, background, outline) = switch (variant) {
      SpotterButtonVariant.primary => (
        scheme.onPrimaryContainer,
        scheme.primaryContainer,
        scheme.brightness == Brightness.light ? scheme.primary : null,
      ),
      SpotterButtonVariant.secondary => (
        scheme.onSurface,
        scheme.surfaceContainerHigh,
        scheme.outline,
      ),
      SpotterButtonVariant.destructive => (scheme.error, null, scheme.error),
      SpotterButtonVariant.quiet => (scheme.primary, null, null),
    };
    final disabledFill = background == null
        ? null
        : Color.alphaBlend(
            scheme.onSurface.withValues(alpha: SpotterOpacity.disabledFill),
            scheme.surface,
          );
    final disabledLabel = Color.alphaBlend(
      scheme.onSurface.withValues(alpha: SpotterOpacity.disabledLabel),
      disabledFill ?? scheme.surface,
    );
    final style = ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) ? disabledLabel : foreground,
      ),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) ? disabledFill : background,
      ),
      overlayColor: SpotterTheme.stateLayer(foreground),
      side: WidgetStateProperty.resolveWith((states) {
        final disabled = states.contains(WidgetState.disabled);
        if (!disabled && states.contains(WidgetState.focused)) {
          return BorderSide(color: foreground, width: SpotterSize.focusRing);
        }
        final border = disabled && (outline != null || background != null)
            ? scheme.outline
            : outline;
        return border == null
            ? BorderSide.none
            : BorderSide(color: border, width: SpotterSize.borderThin);
      }),
    );
    final text = Text(label, textAlign: TextAlign.center);
    final child = icon == null
        ? text
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon),
              const SizedBox(width: SpotterSpace.sm),
              Flexible(child: text),
            ],
          );

    final Widget button = switch (variant) {
      SpotterButtonVariant.primary => FilledButton(
        onPressed: onPressed,
        style: style,
        child: child,
      ),
      SpotterButtonVariant.secondary || SpotterButtonVariant.destructive =>
        OutlinedButton(onPressed: onPressed, style: style, child: child),
      SpotterButtonVariant.quiet => TextButton(
        onPressed: onPressed,
        style: style,
        child: child,
      ),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
