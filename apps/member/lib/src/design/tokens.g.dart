// GENERATED CODE. Do not edit by hand.
// Source: packages/design_tokens/tokens.json (SPOTTER Voltage design tokens, version 1).
// Regenerate with tool/tokens or tool/tokens.ps1. CI job tokens-check
// fails when this file is out of date.

import 'package:material_ui/material_ui.dart';

/// Spacing scale, in logical pixels.
abstract final class SpotterSpace {
  static const double none = 0;
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
  static const double gutter = 20;
}

/// Corner radii, in logical pixels.
abstract final class SpotterRadius {
  static const double sm = 4;
  static const double md = 4;
  static const double lg = 8;
  static const double xl = 12;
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
  static const double keypadKeyHeight = 72;
  static const double entryTileHeight = 72;
  static const double heroMinHeight = 152;
  static const double heroMarkWidth = 80;
  static const double recordMarkWidth = 40;
  static const double stripeWidth = 5;
  static const double stripePitch = 18;
  static const double stripeSlope = 24;
}

/// Opacities for disabled content and state layers.
abstract final class SpotterOpacity {
  static const double disabled = 0.38;
  static const double disabledFill = 0.06;
  static const double disabledLabel = 0.75;
  static const double hover = 0.08;
  static const double focus = 0.1;
  static const double pressed = 0.1;
  static const double decoration = 0.26;
}

/// Durations and easing curves.
abstract final class SpotterMotion {
  static const Duration short = Duration(milliseconds: 120);
  static const Duration medium = Duration(milliseconds: 200);
  static const Duration long = Duration(milliseconds: 320);
  static const Cubic standard = Cubic(0.2, 0, 0.2, 1);
  static const Cubic emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1);
}

/// Typography: the font family, the Material 3 type scale and
/// the custom styles. Colours come from the theme.
abstract final class SpotterType {
  static const String fontFamily = 'Barlow';
  static const String displayFontFamily = 'Barlow Condensed';

  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: displayFontFamily,
      fontSize: 57,
      height: 64 / 57,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.25,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    displayMedium: TextStyle(
      fontFamily: displayFontFamily,
      fontSize: 45,
      height: 52 / 45,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    displaySmall: TextStyle(
      fontFamily: displayFontFamily,
      fontSize: 36,
      height: 44 / 36,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    headlineLarge: TextStyle(
      fontFamily: displayFontFamily,
      fontSize: 32,
      height: 40 / 32,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    headlineMedium: TextStyle(
      fontFamily: displayFontFamily,
      fontSize: 28,
      height: 36 / 28,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    headlineSmall: TextStyle(
      fontFamily: displayFontFamily,
      fontSize: 24,
      height: 32 / 24,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    titleLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: 24,
      height: 30 / 24,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.35,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    titleMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      height: 22 / 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    titleSmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      height: 22 / 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    bodyLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    bodyMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      height: 22 / 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    bodySmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.4,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    labelLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      height: 20 / 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    labelMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.25,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    labelSmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: 11,
      height: 16 / 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
      leadingDistribution: TextLeadingDistribution.even,
    ),
  );

  static const TextStyle numericLarge = TextStyle(
    fontFamily: displayFontFamily,
    fontSize: 40,
    height: 48 / 40,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: <FontFeature>[FontFeature.enable('tnum')],
  );

  static const TextStyle numericMedium = TextStyle(
    fontFamily: displayFontFamily,
    fontSize: 32,
    height: 38 / 32,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: <FontFeature>[FontFeature.enable('tnum')],
  );

  static const TextStyle numericHero = TextStyle(
    fontFamily: displayFontFamily,
    fontSize: 96,
    height: 96 / 96,
    fontWeight: FontWeight.w700,
    letterSpacing: -1,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: <FontFeature>[FontFeature.enable('tnum')],
  );

  static const TextStyle numericTile = TextStyle(
    fontFamily: displayFontFamily,
    fontSize: 26,
    height: 28 / 26,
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
    primary: Color(0xFF3D5400),
    onPrimary: Color(0xFFF2F4EA),
    primaryContainer: Color(0xFFDBFC45),
    onPrimaryContainer: Color(0xFF171C0B),
    secondary: Color(0xFF46533A),
    onSecondary: Color(0xFFF1F3E8),
    secondaryContainer: Color(0xFFE2EACB),
    onSecondaryContainer: Color(0xFF293714),
    tertiary: Color(0xFF314668),
    onTertiary: Color(0xFFF6F7F3),
    tertiaryContainer: Color(0xFFDBE3F2),
    onTertiaryContainer: Color(0xFF283B62),
    error: Color(0xFF9A352B),
    onError: Color(0xFFFFF8F4),
    errorContainer: Color(0xFFF8DED6),
    onErrorContainer: Color(0xFF702B21),
    surface: Color(0xFFF1F3E8),
    onSurface: Color(0xFF20251A),
    onSurfaceVariant: Color(0xFF50594A),
    surfaceDim: Color(0xFFDDE2D2),
    surfaceBright: Color(0xFFFAFBF5),
    surfaceContainerLowest: Color(0xFFFFFFFC),
    surfaceContainerLow: Color(0xFFF8F9F1),
    surfaceContainer: Color(0xFFECEFDF),
    surfaceContainerHigh: Color(0xFFE4E8DB),
    surfaceContainerHighest: Color(0xFFD6DCCC),
    outline: Color(0xFF717A67),
    outlineVariant: Color(0xFFADB5A4),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF242A1F),
    onInverseSurface: Color(0xFFF1F3E8),
    inversePrimary: Color(0xFFD9E5B5),
    surfaceTint: Color(0xFF3D5400),
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFD9E5B5),
    onPrimary: Color(0xFF171C0B),
    primaryContainer: Color(0xFFDBFC45),
    onPrimaryContainer: Color(0xFF171C0B),
    secondary: Color(0xFFBCCBB4),
    onSecondary: Color(0xFF242F20),
    secondaryContainer: Color(0xFF292F1F),
    onSecondaryContainer: Color(0xFFE5EBCF),
    tertiary: Color(0xFFC4D5F8),
    onTertiary: Color(0xFF252F43),
    tertiaryContainer: Color(0xFF343E51),
    onTertiaryContainer: Color(0xFFD9E5FF),
    error: Color(0xFFFFB8A8),
    onError: Color(0xFF4D211A),
    errorContainer: Color(0xFF51302A),
    onErrorContainer: Color(0xFFFFD9CF),
    surface: Color(0xFF151715),
    onSurface: Color(0xFFF2F4EA),
    onSurfaceVariant: Color(0xFFB8C1B3),
    surfaceDim: Color(0xFF111310),
    surfaceBright: Color(0xFF30382E),
    surfaceContainerLowest: Color(0xFF0E100D),
    surfaceContainerLow: Color(0xFF1A1D18),
    surfaceContainer: Color(0xFF1E221C),
    surfaceContainerHigh: Color(0xFF232621),
    surfaceContainerHighest: Color(0xFF2B3129),
    outline: Color(0xFF838E7F),
    outlineVariant: Color(0xFF434B41),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE4E8DB),
    onInverseSurface: Color(0xFF20251A),
    inversePrimary: Color(0xFF3D5400),
    surfaceTint: Color(0xFFD9E5B5),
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
    success: Color(0xFF35522E),
    onSuccess: Color(0xFFF2F4EA),
    successContainer: Color(0xFFE2EACB),
    onSuccessContainer: Color(0xFF293714),
    warning: Color(0xFF653B0D),
    onWarning: Color(0xFFFFF8EB),
    warningContainer: Color(0xFFF6E4C7),
    onWarningContainer: Color(0xFF653B0D),
  );

  static const SpotterStatusColors dark = SpotterStatusColors(
    success: Color(0xFFBEDEA7),
    onSuccess: Color(0xFF21331A),
    successContainer: Color(0xFF2A3724),
    onSuccessContainer: Color(0xFFDFEDCE),
    warning: Color(0xFFFFD091),
    onWarning: Color(0xFF402C12),
    warningContainer: Color(0xFF40311C),
    onWarningContainer: Color(0xFFFFD091),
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
