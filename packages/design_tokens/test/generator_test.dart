import 'dart:convert';
import 'dart:io';

import 'package:design_tokens/design_tokens.dart';
import 'package:test/test.dart';

/// The repository's own tokens.json, read from the package directory.
String readTokens() => File('tokens.json').readAsStringSync();

/// tokens.json with [edit] applied to its decoded form.
String editTokens(void Function(Map<String, dynamic> json) edit) {
  final json = jsonDecode(readTokens()) as Map<String, dynamic>;
  edit(json);
  return jsonEncode(json);
}

Matcher throwsTokenError(String fragment) => throwsA(
  isA<TokenError>().having(
    (e) => e.problems.join('\n'),
    'problems',
    contains(fragment),
  ),
);

void main() {
  group('contrast', () {
    test('black on white is 21:1 and a colour on itself is 1:1', () {
      expect(contrastRatio('#000000', '#FFFFFF'), closeTo(21, 1e-9));
      expect(contrastRatio('#FFFFFF', '#000000'), closeTo(21, 1e-9));
      expect(contrastRatio('#777777', '#777777'), closeTo(1, 1e-9));
    });

    test('matches a known WCAG value', () {
      // #767676 on white is the classic 4.54:1 grey.
      expect(contrastRatio('#767676', '#FFFFFF'), closeTo(4.54, 0.01));
    });
  });

  group('the committed tokens.json', () {
    test('parses and meets every contrast rule', () {
      final tokens = Tokens.parse(readTokens());
      expect(tokens.themes.keys, themeNames);
      expect(tokens.typeScale.keys, requiredTypeRoles);
      expect(contrastProblems(tokens), isEmpty);
    });

    test('the tap target is at least 48 dp (androidTapTargetGuideline)', () {
      final tokens = Tokens.parse(readTokens());
      expect(tokens.size['tapTarget'], greaterThanOrEqualTo(48));
      expect(
        tokens.size['buttonHeight'],
        greaterThanOrEqualTo(tokens.size['tapTarget']!),
      );
    });

    test('warning and error accents are legible on their banners', () {
      final tokens = Tokens.parse(readTokens());
      for (final theme in tokens.themes.entries) {
        final colors = theme.value.all;
        for (final status in ['warning', 'error']) {
          expect(
            contrastRatio(colors[status]!, colors['${status}Container']!),
            greaterThanOrEqualTo(minNonTextContrast),
            reason: '${theme.key} $status banner icon and border',
          );
        }
      }
    });

    test('the light fill outline separates lime from light surfaces', () {
      final colors = Tokens.parse(readTokens()).themes['light']!.all;
      for (final surface in [...surfaceRoles, 'primaryContainer']) {
        expect(
          contrastRatio(colors['primary']!, colors[surface]!),
          greaterThanOrEqualTo(minNonTextContrast),
          reason: 'light fill outline against $surface',
        );
      }
    });
  });

  group('validation', () {
    test('rejects a missing colour role', () {
      final source = editTokens(
        (j) => (j['color']['dark']['scheme'] as Map).remove('onPrimary'),
      );
      expect(
        () => Tokens.parse(source),
        throwsTokenError('color.dark.scheme.onPrimary: missing'),
      );
    });

    test('rejects an unknown colour role', () {
      final source = editTokens(
        (j) => j['color']['light']['status']['danger'] = '#FF0000',
      );
      expect(
        () => Tokens.parse(source),
        throwsTokenError('color.light.status.danger: unknown role'),
      );
    });

    test('rejects a colour that is not #RRGGBB', () {
      final source = editTokens(
        (j) => j['color']['light']['scheme']['primary'] = 'teal',
      );
      expect(
        () => Tokens.parse(source),
        throwsTokenError('color.light.scheme.primary: must be a colour'),
      );
    });

    test('rejects text below 4.5:1 and names the pair', () {
      final source = editTokens(
        (j) => j['color']['light']['scheme']['onPrimary'] = '#3D5400',
      );
      expect(
        () => Tokens.parse(source),
        throwsTokenError('color.light: onPrimary on primary is'),
      );
    });

    test('rejects a font weight that is not a multiple of 100', () {
      final source = editTokens(
        (j) => j['type']['scale']['bodyLarge']['weight'] = 450,
      );
      expect(
        () => Tokens.parse(source),
        throwsTokenError('type.scale.bodyLarge.weight'),
      );
    });

    test('rejects an unknown typography family', () {
      final source = editTokens(
        (j) => j['type']['scale']['displayLarge']['family'] = 'unknown',
      );
      expect(
        () => Tokens.parse(source),
        throwsTokenError('type.scale.displayLarge.family'),
      );
    });

    test('rejects an unknown top-level section', () {
      final source = editTokens((j) => j['shadows'] = <String, Object>{});
      expect(
        () => Tokens.parse(source),
        throwsTokenError('shadows: unknown section'),
      );
    });

    test('reports every problem at once', () {
      final source = editTokens((j) {
        j['space']['md'] = 'twelve';
        j['opacity']['disabled'] = 3;
      });
      expect(
        () => Tokens.parse(source),
        throwsA(
          isA<TokenError>().having((e) => e.problems, 'problems', hasLength(2)),
        ),
      );
    });
  });

  group('output', () {
    test('is identical across runs (reproducible)', () async {
      Future<String> identity(String s) async => s;
      final a = await generate(Tokens.parse(readTokens()), format: identity);
      final b = await generate(Tokens.parse(readTokens()), format: identity);
      expect(a.map((f) => f.path), [dartOutputPath, cssOutputPath]);
      expect(a.map((f) => f.content), b.map((f) => f.content));
    });

    test('does not depend on the order of keys in tokens.json', () async {
      Future<String> identity(String s) async => s;
      final reordered = editTokens((j) {
        final scheme = j['color']['light']['scheme'] as Map<String, dynamic>;
        final reversed = Map.fromEntries(scheme.entries.toList().reversed);
        j['color']['light']['scheme'] = reversed;
      });
      final a = await generate(Tokens.parse(readTokens()), format: identity);
      final b = await generate(Tokens.parse(reordered), format: identity);
      expect(b.map((f) => f.content), a.map((f) => f.content));
    });

    test('Dart output carries every colour role and type role', () {
      final tokens = Tokens.parse(readTokens());
      final dart = emitDart(tokens);
      for (final role in requiredSchemeRoles) {
        expect(dart, contains('$role: Color(0xFF'), reason: role);
      }
      for (final role in requiredTypeRoles) {
        expect(dart, contains('$role: TextStyle('), reason: role);
      }
      expect(dart, contains('primary: Color(0xFF3D5400)'));
      expect(dart, contains('primaryContainer: Color(0xFFDBFC45)'));
      expect(dart, contains("fontFamily = 'Barlow';"));
      expect(dart, contains("displayFontFamily = 'Barlow Condensed';"));
      expect(dart, contains("FontFeature.enable('tnum')"));
    });

    test('CSS output carries both themes and the same values', () {
      final tokens = Tokens.parse(readTokens());
      final css = emitCss(tokens);
      expect(css, contains('--color-primary: #3d5400;'));
      expect(css, contains('--color-primary-container: #dbfc45;'));
      expect(css, contains('--color-on-primary-container: #171c0b;'));
      expect(css, contains('@media (prefers-color-scheme: dark)'));
      expect(css, contains('--color-primary: #d9e5b5;'));
      expect(css, contains('--space-lg: 16px;'));
      expect(css, contains('--type-body-large-size: 1rem;'));
      expect(
        css,
        contains('--motion-easing-standard: cubic-bezier(0.2, 0, 0.2, 1);'),
      );
      expect(
        css,
        contains('--type-numeric-hero-family: var(--font-family-display);'),
      );
      expect(css, contains('"Segoe UI"'));
    });

    test('the committed generated files are in sync', () async {
      final root = findRepoRoot(Directory.current)!;
      final files = await generate(Tokens.parse(readTokens()));
      expect(outOfSync(root, files), isEmpty);
    });
  });

  test('kebab and fmt', () {
    expect(kebab('onPrimaryContainer'), 'on-primary-container');
    expect(fmt(4.0), '4');
    expect(fmt(0.5), '0.5');
    expect(fmt(-0.25), '-0.25');
  });
}
