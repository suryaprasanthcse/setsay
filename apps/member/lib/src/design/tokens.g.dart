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
  static const double lg = 20;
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
  static const double iconTile = 64;
  static const double metricTileMinWidth = 144;
  static const double borderThin = 1;
  static const double borderThick = 2;
  static const double focusRing = 3;
  static const double contentMaxWidth = 640;
  static const double elevationFlat = 0;
}

/// Opacities for disabled content and state layers.
abstract final class SpotterOpacity {
  static const double disabled = 0.38;
  static const double disabledFill = 0.06;
  static const double disabledLabel = 0.55;
  static const double hover = 0.08;
  static const double focus = 0.1;
  static const double pressed = 0.1;
}

/// Durations and easing curves.
abstract final class SpotterMotion {
  static const Duration short = Duration(milliseconds: 160);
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
      fontSize: 24,
      height: 30 / 24,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.35,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      height: 22 / 16,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    titleSmall: TextStyle(
      fontSize: 16,
      height: 22 / 16,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      height: 22 / 14,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.1,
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
      fontSize: 16,
      height: 20 / 16,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.25,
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
    fontSize: 32,
    height: 38 / 32,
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
    primary: Color(0xFF006253),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFCAF5E8),
    onPrimaryContainer: Color(0xFF05392F),
    secondary: Color(0xFF3F586D),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFDFEAF4),
    onSecondaryContainer: Color(0xFF233E53),
    tertiary: Color(0xFF614598),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFEDE3FF),
    onTertiaryContainer: Color(0xFF493175),
    error: Color(0xFFA92E32),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFE5E1),
    onErrorContainer: Color(0xFF782125),
    surface: Color(0xFFF2F5F8),
    onSurface: Color(0xFF111D29),
    onSurfaceVariant: Color(0xFF43576B),
    surfaceDim: Color(0xFFD7E0E9),
    surfaceBright: Color(0xFFFAFCFE),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFCFDFF),
    surfaceContainer: Color(0xFFEEF2F6),
    surfaceContainerHigh: Color(0xFFE7EDF3),
    surfaceContainerHighest: Color(0xFFDEE6EE),
    outline: Color(0xFF6A7D90),
    outlineVariant: Color(0xFFCDD8E3),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF243140),
    onInverseSurface: Color(0xFFEFF4F8),
    inversePrimary: Color(0xFF77E9C6),
    surfaceTint: Color(0xFF006253),
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF77E9C6),
    onPrimary: Color(0xFF0A2D26),
    primaryContainer: Color(0xFF1C4940),
    onPrimaryContainer: Color(0xFFB8F8E4),
    secondary: Color(0xFFAFCBE4),
    onSecondary: Color(0xFF213B50),
    secondaryContainer: Color(0xFF253847),
    onSecondaryContainer: Color(0xFFE0EEFA),
    tertiary: Color(0xFFD4B9FF),
    onTertiary: Color(0xFF362151),
    tertiaryContainer: Color(0xFF493264),
    onTertiaryContainer: Color(0xFFF2E5FF),
    error: Color(0xFFFFA8A2),
    onError: Color(0xFF521C23),
    errorContainer: Color(0xFF54292E),
    onErrorContainer: Color(0xFFFFE4E0),
    surface: Color(0xFF10171F),
    onSurface: Color(0xFFF0F5FA),
    onSurfaceVariant: Color(0xFFB7C7D6),
    surfaceDim: Color(0xFF10171F),
    surfaceBright: Color(0xFF34414F),
    surfaceContainerLowest: Color(0xFF0B1219),
    surfaceContainerLow: Color(0xFF18222D),
    surfaceContainer: Color(0xFF1D2935),
    surfaceContainerHigh: Color(0xFF243240),
    surfaceContainerHighest: Color(0xFF2B3948),
    outline: Color(0xFF8399AE),
    outlineVariant: Color(0xFF384B5E),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE4EDF5),
    onInverseSurface: Color(0xFF23303E),
    inversePrimary: Color(0xFF006253),
    surfaceTint: Color(0xFF77E9C6),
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
    success: Color(0xFF23643F),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFE4F5E9),
    onSuccessContainer: Color(0xFF204D33),
    warning: Color(0xFF8A4308),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFFF0DA),
    onWarningContainer: Color(0xFF753507),
  );

  static const SpotterStatusColors dark = SpotterStatusColors(
    success: Color(0xFF8BE1AA),
    onSuccess: Color(0xFF173924),
    successContainer: Color(0xFF193C2B),
    onSuccessContainer: Color(0xFFDBF7E3),
    warning: Color(0xFFFFBD75),
    onWarning: Color(0xFF46250D),
    warningContainer: Color(0xFF512E1D),
    onWarningContainer: Color(0xFFFFF0DB),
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
