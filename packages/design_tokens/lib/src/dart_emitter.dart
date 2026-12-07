import 'format.dart';
import 'tokens.dart';

/// Dart source for `apps/member/lib/src/design/tokens.g.dart`, before
/// `dart format`. Depends only on [tokens], so it is reproducible.
String emitDart(Tokens tokens) {
  final b = StringBuffer()
    ..writeln(generatedHeader(tokens, '//'))
    ..writeln()
    ..writeln("import 'package:material_ui/material_ui.dart';")
    ..writeln();

  void numbers(String cls, String doc, Map<String, num> values) {
    b
      ..writeln('/// $doc')
      ..writeln('abstract final class $cls {');
    values.forEach(
      (k, v) => b.writeln('  static const double $k = ${fmt(v)};'),
    );
    b
      ..writeln('}')
      ..writeln();
  }

  numbers('SpotterSpace', 'Spacing scale, in logical pixels.', tokens.space);
  numbers('SpotterRadius', 'Corner radii, in logical pixels.', tokens.radius);
  numbers('SpotterSize', 'Fixed sizes, in logical pixels.', tokens.size);
  numbers(
    'SpotterOpacity',
    'Opacities for disabled content and state layers.',
    tokens.opacity,
  );

  b
    ..writeln('/// Durations and easing curves.')
    ..writeln('abstract final class SpotterMotion {');
  tokens.durations.forEach(
    (k, v) =>
        b.writeln('  static const Duration $k = Duration(milliseconds: $v);'),
  );
  tokens.easings.forEach(
    (k, e) => b.writeln(
      '  static const Cubic $k = '
      'Cubic(${fmt(e.x1)}, ${fmt(e.y1)}, ${fmt(e.x2)}, ${fmt(e.y2)});',
    ),
  );
  b
    ..writeln('}')
    ..writeln();

  b
    ..writeln('/// Typography: the font family, the Material 3 type scale and')
    ..writeln('/// the custom styles. Colours come from the theme.')
    ..writeln('abstract final class SpotterType {')
    ..writeln(
      "  static const String fontFamily = '${tokens.fontFamilies.first}';",
    )
    ..writeln(
      "  static const String displayFontFamily = '${tokens.displayFontFamilies.first}';",
    )
    ..writeln()
    ..writeln('  static const TextTheme textTheme = TextTheme(');
  tokens.typeScale.forEach((k, s) => b.writeln('    $k: ${_textStyle(s)},'));
  b.writeln('  );');
  tokens.typeCustom.forEach((k, s) {
    b
      ..writeln()
      ..writeln('  static const TextStyle $k = ${_textStyle(s)};');
  });
  b
    ..writeln('}')
    ..writeln();

  b
    ..writeln('/// Material 3 colour schemes, one per theme.')
    ..writeln('abstract final class SpotterColors {');
  tokens.themes.forEach((theme, colors) {
    b
      ..writeln('  static const ColorScheme $theme = ColorScheme(')
      ..writeln('    brightness: Brightness.$theme,');
    colors.scheme.forEach((k, v) => b.writeln('    $k: ${_color(v)},'));
    b
      ..writeln('  );')
      ..writeln();
  });
  b
    ..writeln('}')
    ..writeln();

  final roles = tokens.themes.values.first.status.keys.toList();
  const cls = 'SpotterStatusColors';
  b
    ..writeln(
      '/// Status colours that [ColorScheme] has no role for. Read them',
    )
    ..writeln('/// with `Theme.of(context).extension<$cls>()`.')
    ..writeln('@immutable')
    ..writeln('class $cls extends ThemeExtension<$cls> {')
    ..writeln('  const $cls({');
  for (final r in roles) {
    b.writeln('    required this.$r,');
  }
  b.writeln('  });');
  tokens.themes.forEach((theme, colors) {
    b
      ..writeln()
      ..writeln('  static const $cls $theme = $cls(');
    colors.status.forEach((k, v) => b.writeln('    $k: ${_color(v)},'));
    b.writeln('  );');
  });
  b.writeln();
  for (final r in roles) {
    b.writeln('  final Color $r;');
  }
  b
    ..writeln()
    ..writeln('  @override')
    ..writeln('  $cls copyWith({');
  for (final r in roles) {
    b.writeln('    Color? $r,');
  }
  b
    ..writeln('  }) {')
    ..writeln('    return $cls(');
  for (final r in roles) {
    b.writeln('      $r: $r ?? this.$r,');
  }
  b
    ..writeln('    );')
    ..writeln('  }')
    ..writeln()
    ..writeln('  @override')
    ..writeln('  $cls lerp($cls? other, double t) {')
    ..writeln('    if (other == null) return this;')
    ..writeln('    return $cls(');
  for (final r in roles) {
    b.writeln('      $r: Color.lerp($r, other.$r, t)!,');
  }
  b
    ..writeln('    );')
    ..writeln('  }')
    ..writeln('}');
  return b.toString();
}

String _color(String hex) => 'Color(0xFF${hex.substring(1).toUpperCase()})';

String _textStyle(TypeStyle s) {
  final parts = [
    'fontFamily: ${s.family == 'display' ? 'displayFontFamily' : 'fontFamily'}',
    'fontSize: ${fmt(s.size)}',
    'height: ${fmt(s.lineHeight)} / ${fmt(s.size)}',
    'fontWeight: FontWeight.w${s.weight}',
    'letterSpacing: ${fmt(s.tracking)}',
    'leadingDistribution: TextLeadingDistribution.even',
    if (s.features.isNotEmpty)
      'fontFeatures: <FontFeature>[${s.features.map((f) => "FontFeature.enable('$f')").join(', ')}]',
  ];
  return 'TextStyle(${parts.join(', ')})';
}
