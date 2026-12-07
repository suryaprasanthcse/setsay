import 'format.dart';
import 'tokens.dart';

const Set<String> _genericFamilies = {
  'serif',
  'sans-serif',
  'monospace',
  'cursive',
  'fantasy',
  'system-ui',
  'ui-sans-serif',
  'ui-serif',
  'ui-monospace',
  'ui-rounded',
};

/// CSS for `apps/coach/app/tokens.css`. The light theme is the default and
/// the dark theme follows `prefers-color-scheme`. Depends only on [tokens].
String emitCss(Tokens tokens) {
  final b = StringBuffer()
    ..writeln('/*')
    ..writeln(generatedHeader(tokens, ' *'))
    ..writeln(' */')
    ..writeln()
    ..writeln(':root {')
    ..writeln('  color-scheme: light dark;')
    ..writeln()
    ..writeln('  --font-family-sans: ${_fontStack(tokens.fontFamilies)};')
    ..writeln(
      '  --font-family-display: ${_fontStack(tokens.displayFontFamilies)};',
    );

  void typeStyles(Map<String, TypeStyle> styles) {
    styles.forEach((k, s) {
      final p = '--type-${kebab(k)}';
      b
        ..writeln('  $p-family: var(--font-family-${s.family});')
        ..writeln('  $p-size: ${_rem(s.size)};')
        ..writeln('  $p-line-height: ${_rem(s.lineHeight)};')
        ..writeln('  $p-weight: ${s.weight};')
        ..writeln('  $p-tracking: ${fmt(s.tracking)}px;');
      if (s.features.isNotEmpty) {
        b.writeln(
          '  $p-features: ${s.features.map((f) => '"$f"').join(', ')};',
        );
      }
    });
  }

  typeStyles(tokens.typeScale);
  typeStyles(tokens.typeCustom);

  void lengths(String prefix, Map<String, num> values) {
    b.writeln();
    values.forEach(
      (k, v) => b.writeln('  --$prefix-${kebab(k)}: ${fmt(v)}px;'),
    );
  }

  lengths('space', tokens.space);
  lengths('radius', tokens.radius);
  lengths('size', tokens.size);

  b.writeln();
  tokens.opacity.forEach(
    (k, v) => b.writeln('  --opacity-${kebab(k)}: ${fmt(v)};'),
  );
  b.writeln();
  tokens.durations.forEach(
    (k, v) => b.writeln('  --motion-duration-${kebab(k)}: ${v}ms;'),
  );
  tokens.easings.forEach(
    (k, e) => b.writeln(
      '  --motion-easing-${kebab(k)}: cubic-bezier('
      '${fmt(e.x1)}, ${fmt(e.y1)}, ${fmt(e.x2)}, ${fmt(e.y2)});',
    ),
  );

  final light = tokens.themes['light']!;
  b.writeln();
  _colors(b, light, '  ');
  b.writeln('}');

  for (final entry in tokens.themes.entries) {
    if (entry.key == 'light') continue;
    b
      ..writeln()
      ..writeln('@media (prefers-color-scheme: ${entry.key}) {')
      ..writeln('  :root {');
    _colors(b, entry.value, '    ');
    b
      ..writeln('  }')
      ..writeln('}');
  }
  return b.toString();
}

void _colors(StringBuffer b, ThemeColors colors, String indent) {
  colors.all.forEach(
    (k, v) => b.writeln('$indent--color-${kebab(k)}: ${v.toLowerCase()};'),
  );
}

String _rem(num px) => '${fmt(px / 16)}rem';

String _fontStack(List<String> families) => families
    .map(
      (f) =>
          _genericFamilies.contains(f) ||
              RegExp(r'^-?[A-Za-z][\w-]*$').hasMatch(f)
          ? f
          : '"$f"',
    )
    .join(', ');
