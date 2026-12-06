import 'package:material_ui/material_ui.dart';

import 'tokens.g.dart';

/// The member app's light and dark themes, built only from the generated
/// tokens in `tokens.g.dart` (source: `packages/design_tokens/tokens.json`).
abstract final class SpotterTheme {
  static ThemeData light() =>
      _build(SpotterColors.light, SpotterStatusColors.light);

  static ThemeData dark() =>
      _build(SpotterColors.dark, SpotterStatusColors.dark);

  static ThemeData _build(ColorScheme scheme, SpotterStatusColors status) {
    final textTheme = SpotterType.textTheme.apply(
      fontFamily: SpotterType.fontFamily,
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
    const buttonPadding = EdgeInsets.symmetric(horizontal: SpotterSpace.xl);

    return ThemeData(
      colorScheme: scheme,
      fontFamily: SpotterType.fontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: scheme.surface,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      focusColor: scheme.onSurface.withValues(alpha: SpotterOpacity.focus),
      hoverColor: scheme.onSurface.withValues(alpha: SpotterOpacity.hover),
      extensions: <ThemeExtension<dynamic>>[status],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        titleTextStyle: textTheme.titleLarge,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonMinimumSize,
          padding: buttonPadding,
          shape: controlShape,
          textStyle: textTheme.labelLarge,
          iconSize: SpotterSize.iconSmall,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonMinimumSize,
          padding: buttonPadding,
          shape: controlShape,
          textStyle: textTheme.labelLarge,
          iconSize: SpotterSize.iconSmall,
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
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(SpotterSize.tapTarget),
          iconSize: SpotterSize.icon,
        ),
      ),
      iconTheme: IconThemeData(
        color: scheme.onSurfaceVariant,
        size: SpotterSize.icon,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SpotterRadius.lg),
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
