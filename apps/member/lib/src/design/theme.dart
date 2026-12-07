import 'package:material_ui/material_ui.dart';

import 'tokens.g.dart';

/// The member app's light and dark themes, built only from the generated
/// tokens in `tokens.g.dart` (source: `packages/design_tokens/tokens.json`).
abstract final class SpotterTheme {
  static ThemeData light() =>
      _build(SpotterColors.light, SpotterStatusColors.light);

  static ThemeData dark() =>
      _build(SpotterColors.dark, SpotterStatusColors.dark);

  static WidgetStateProperty<Color?> stateLayer(Color foreground) =>
      WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return null;
        if (states.contains(WidgetState.pressed)) {
          return foreground.withValues(alpha: SpotterOpacity.pressed);
        }
        if (states.contains(WidgetState.focused)) {
          return foreground.withValues(alpha: SpotterOpacity.focus);
        }
        if (states.contains(WidgetState.hovered)) {
          return foreground.withValues(alpha: SpotterOpacity.hover);
        }
        return null;
      });

  static ThemeData _build(ColorScheme scheme, SpotterStatusColors status) {
    final textTheme = SpotterType.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SpotterRadius.md),
    );
    const buttonMinimumSize = Size(
      SpotterSize.tapTarget,
      SpotterSize.buttonHeight,
    );
    const buttonPadding = EdgeInsets.symmetric(
      horizontal: SpotterSpace.lg,
      vertical: SpotterSpace.sm,
    );

    return ThemeData(
      colorScheme: scheme,
      fontFamily: SpotterType.fontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: scheme.surface,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: NoSplash.splashFactory,
      focusColor: scheme.onSurface.withValues(alpha: SpotterOpacity.focus),
      hoverColor: scheme.onSurface.withValues(alpha: SpotterOpacity.hover),
      extensions: <ThemeExtension<dynamic>>[status],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: scheme.surface,
        scrolledUnderElevation: SpotterSize.elevationFlat,
        titleTextStyle: textTheme.headlineSmall,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          side: scheme.brightness == Brightness.light
              ? BorderSide(color: scheme.primary, width: SpotterSize.borderThin)
              : BorderSide.none,
          minimumSize: buttonMinimumSize,
          padding: buttonPadding,
          shape: controlShape,
          textStyle: textTheme.labelLarge,
          iconSize: SpotterSize.iconSmall,
          animationDuration: Duration.zero,
          enableFeedback: false,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonMinimumSize,
          padding: buttonPadding,
          shape: controlShape,
          textStyle: textTheme.labelLarge,
          iconSize: SpotterSize.iconSmall,
          animationDuration: Duration.zero,
          enableFeedback: false,
          side: BorderSide(
            color: scheme.outline,
            width: SpotterSize.borderThin,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size.square(SpotterSize.tapTarget),
          padding: const EdgeInsets.symmetric(horizontal: SpotterSpace.md),
          shape: controlShape,
          textStyle: textTheme.labelLarge,
          iconSize: SpotterSize.iconSmall,
          animationDuration: Duration.zero,
          enableFeedback: false,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(SpotterSize.tapTarget),
          iconSize: SpotterSize.icon,
          shape: controlShape,
          animationDuration: Duration.zero,
          enableFeedback: false,
        ),
      ),
      iconTheme: IconThemeData(
        color: scheme.onSurfaceVariant,
        size: SpotterSize.icon,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerHigh,
        elevation: SpotterSize.elevationFlat,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SpotterRadius.lg),
          side: BorderSide(
            color: scheme.outline,
            width: SpotterSize.borderThin,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: SpotterSize.borderThin,
        space: SpotterSpace.lg,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: SpotterSpace.lg),
        minVerticalPadding: SpotterSpace.sm,
        iconColor: scheme.onSurfaceVariant,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SpotterRadius.sm),
        ),
      ),
    );
  }
}

/// Shortcuts to the theme from a [BuildContext].
extension SpotterThemeContext on BuildContext {
  /// The status colours (success, warning) of the current theme.
  SpotterStatusColors get statusColors =>
      Theme.of(this).extension<SpotterStatusColors>()!;
}
