import 'package:material_ui/material_ui.dart';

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
    final text = Text(label);
    final iconWidget = icon == null ? null : Icon(icon);

    final Widget button = switch (variant) {
      SpotterButtonVariant.primary =>
        iconWidget == null
            ? FilledButton(onPressed: onPressed, child: text)
            : FilledButton.icon(
                onPressed: onPressed,
                icon: iconWidget,
                label: text,
              ),
      SpotterButtonVariant.secondary =>
        iconWidget == null
            ? FilledButton.tonal(onPressed: onPressed, child: text)
            : FilledButton.tonalIcon(
                onPressed: onPressed,
                icon: iconWidget,
                label: text,
              ),
      SpotterButtonVariant.destructive => _destructive(
        scheme,
        text,
        iconWidget,
      ),
      SpotterButtonVariant.quiet =>
        iconWidget == null
            ? TextButton(onPressed: onPressed, child: text)
            : TextButton.icon(
                onPressed: onPressed,
                icon: iconWidget,
                label: text,
              ),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }

  Widget _destructive(ColorScheme scheme, Widget text, Widget? iconWidget) {
    final style = FilledButton.styleFrom(
      backgroundColor: scheme.error,
      foregroundColor: scheme.onError,
    );
    return iconWidget == null
        ? FilledButton(onPressed: onPressed, style: style, child: text)
        : FilledButton.icon(
            onPressed: onPressed,
            style: style,
            icon: iconWidget,
            label: text,
          );
  }
}
