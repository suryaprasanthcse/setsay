// GENERATED CODE. Do not edit by hand.
// Source: packages/design_tokens/tokens.json (SPOTTER design tokens, version 1).
// Regenerate with tool/tokens or tool/tokens.ps1. CI job tokens-check
// fails when this file is out of date.

import 'package:material_ui/material_ui.dart';

/// Spacing scale, in logical pixels.
abstract final class SpotterSpace {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

/// Corner radii, in logical pixels.
abstract final class SpotterRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 28;
  static const double full = 999;
}

/// Fixed sizes, in logical pixels.
abstract final class SpotterSize {
  static const double tapTarget = 48;
  static const double buttonHeight = 56;
  static const double iconSmall = 20;
  static const double icon = 24;
  static const double iconLarge = 32;
  static const double iconHero = 48;
  static const double borderThin = 1;
  static const double borderThick = 2;
  static const double focusRing = 3;
  static const double contentMaxWidth = 640;
}

/// Opacities for disabled content and state layers.
abstract final class SpotterOpacity {
  static const double disabled = 0.38;
  static const double hover = 0.08;
  static const double focus = 0.1;
  static const double pressed = 0.1;
}

/// Durations and easing curves.
abstract final class SpotterMotion {
  static const Duration short = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration long = Duration(milliseconds: 400);
  static const Cubic standard = Cubic(0.2, 0, 0, 1);
  static const Cubic emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1);
}

/// Typography: the font family, the Material 3 type scale and
/// the custom styles. Colours come from the theme.
abstract final class SpotterType {
  static const String fontFamily = 'Roboto';

  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(
      fontSize: 57,
      height: 64 / 57,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.25,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    displayMedium: TextStyle(
      fontSize: 45,
      height: 52 / 45,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    displaySmall: TextStyle(
      fontSize: 36,
      height: 44 / 36,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    headlineLarge: TextStyle(
      fontSize: 32,
      height: 40 / 32,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      height: 36 / 28,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      height: 32 / 24,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      height: 28 / 22,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.15,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.5,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.25,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.4,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      height: 16 / 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      leadingDistribution: TextLeadingDistribution.even,
    ),
  );

  static const TextStyle numericLarge = TextStyle(
    fontSize: 40,
    height: 48 / 40,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: <FontFeature>[FontFeature.enable('tnum')],
  );

  static const TextStyle numericMedium = TextStyle(
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: <FontFeature>[FontFeature.enable('tnum')],
  );
}

/// Material 3 colour schemes, one per theme.
abstract final class SpotterColors {
  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF006A60),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF9EF2E4),
    onPrimaryContainer: Color(0xFF00201C),
    secondary: Color(0xFF4A635F),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFCCE8E2),
    onSecondaryContainer: Color(0xFF051F1C),
    tertiary: Color(0xFF8B5000),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFFDCBE),
    onTertiaryContainer: Color(0xFF2D1600),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFF5FBF8),
    onSurface: Color(0xFF171D1C),
    onSurfaceVariant: Color(0xFF3F4947),
    surfaceDim: Color(0xFFD5DBD9),
    surfaceBright: Color(0xFFF5FBF8),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFEFF5F2),
    surfaceContainer: Color(0xFFE9EFEC),
    surfaceContainerHigh: Color(0xFFE3EAE7),
    surfaceContainerHighest: Color(0xFFDEE4E1),
    outline: Color(0xFF6F7977),
    outlineVariant: Color(0xFFBEC9C6),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF2B3230),
    onInverseSurface: Color(0xFFECF2EF),
    inversePrimary: Color(0xFF82D5C8),
    surfaceTint: Color(0xFF006A60),
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF82D5C8),
    onPrimary: Color(0xFF003731),
    primaryContainer: Color(0xFF005048),
    onPrimaryContainer: Color(0xFF9EF2E4),
    secondary: Color(0xFFB1CCC6),
    onSecondary: Color(0xFF1C3531),
    secondaryContainer: Color(0xFF334B47),
    onSecondaryContainer: Color(0xFFCCE8E2),
    tertiary: Color(0xFFFFB870),
    onTertiary: Color(0xFF4A2800),
    tertiaryContainer: Color(0xFF693C00),
    onTertiaryContainer: Color(0xFFFFDCBE),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF0E1513),
    onSurface: Color(0xFFDEE4E1),
    onSurfaceVariant: Color(0xFFBEC9C6),
    surfaceDim: Color(0xFF0E1513),
    surfaceBright: Color(0xFF343B39),
    surfaceContainerLowest: Color(0xFF090F0E),
    surfaceContainerLow: Color(0xFF171D1C),
    surfaceContainer: Color(0xFF1B2120),
    surfaceContainerHigh: Color(0xFF252B2A),
    surfaceContainerHighest: Color(0xFF303635),
    outline: Color(0xFF899390),
    outlineVariant: Color(0xFF3F4947),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFDEE4E1),
    onInverseSurface: Color(0xFF2B3230),
    inversePrimary: Color(0xFF006A60),
    surfaceTint: Color(0xFF82D5C8),
  );
}

/// Status colours that [ColorScheme] has no role for. Read them
/// with `Theme.of(context).extension<SpotterStatusColors>()`.
@immutable
class SpotterStatusColors extends ThemeExtension<SpotterStatusColors> {
  const SpotterStatusColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  static const SpotterStatusColors light = SpotterStatusColors(
    success: Color(0xFF1B6D2F),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFA3F5A8),
    onSuccessContainer: Color(0xFF002107),
    warning: Color(0xFF785900),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFFDF9E),
    onWarningContainer: Color(0xFF261A00),
  );

  static const SpotterStatusColors dark = SpotterStatusColors(
    success: Color(0xFF88D98E),
    onSuccess: Color(0xFF00390F),
    successContainer: Color(0xFF005320),
    onSuccessContainer: Color(0xFFA3F5A8),
    warning: Color(0xFFF0C048),
    onWarning: Color(0xFF3F2E00),
    warningContainer: Color(0xFF5B4300),
    onWarningContainer: Color(0xFFFFDF9E),
  );

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  @override
  SpotterStatusColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
  }) {
    return SpotterStatusColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    );
  }

  @override
  SpotterStatusColors lerp(SpotterStatusColors? other, double t) {
    if (other == null) return this;
    return SpotterStatusColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
    );
  }
}
