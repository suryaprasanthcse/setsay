import 'dart:convert';

import 'contrast.dart';

/// Thrown when `tokens.json` is malformed or breaks a rule. Lists every
/// problem found, not just the first.
class TokenError implements Exception {
  TokenError(this.problems);

  final List<String> problems;

  @override
  String toString() =>
      'tokens.json has ${problems.length} problem(s):\n'
      '${problems.map((p) => '  - $p').join('\n')}';
}

/// Colour roles every theme must define. They are the Material 3
/// `ColorScheme` roles the member app's components rely on.
const List<String> requiredSchemeRoles = [
  'primary',
  'onPrimary',
  'primaryContainer',
  'onPrimaryContainer',
  'secondary',
  'onSecondary',
  'secondaryContainer',
  'onSecondaryContainer',
  'tertiary',
  'onTertiary',
  'tertiaryContainer',
  'onTertiaryContainer',
  'error',
  'onError',
  'errorContainer',
  'onErrorContainer',
  'surface',
  'onSurface',
  'onSurfaceVariant',
  'surfaceDim',
  'surfaceBright',
  'surfaceContainerLowest',
  'surfaceContainerLow',
  'surfaceContainer',
  'surfaceContainerHigh',
  'surfaceContainerHighest',
  'outline',
  'outlineVariant',
  'shadow',
  'scrim',
  'inverseSurface',
  'onInverseSurface',
  'inversePrimary',
  'surfaceTint',
];

/// Status roles that `ColorScheme` has no slot for.
const List<String> requiredStatusRoles = [
  'success',
  'onSuccess',
  'successContainer',
  'onSuccessContainer',
  'warning',
  'onWarning',
  'warningContainer',
  'onWarningContainer',
];

/// The Material 3 type scale; each maps to a `TextTheme` field.
const List<String> requiredTypeRoles = [
  'displayLarge',
  'displayMedium',
  'displaySmall',
  'headlineLarge',
  'headlineMedium',
  'headlineSmall',
  'titleLarge',
  'titleMedium',
  'titleSmall',
  'bodyLarge',
  'bodyMedium',
  'bodySmall',
  'labelLarge',
  'labelMedium',
  'labelSmall',
];

/// The themes, in output order.
const List<String> themeNames = ['light', 'dark'];

/// WCAG 2 AA minimum for normal-size text, the same figure Flutter's
/// `textContrastGuideline` uses (ORRERY_SPEC.md §10.1).
const double minTextContrast = 4.5;

/// WCAG 2 AA minimum for non-text interface parts such as outlines.
const double minNonTextContrast = 3.0;

/// Roles drawn as text or icons straight on a surface (a text button's label,
/// a status icon), so each needs text contrast against every surface role.
const List<String> accentRolesOnSurfaces = [
  'primary',
  'secondary',
  'tertiary',
  'error',
  'success',
  'warning',
];

/// The surfaces those roles and `onSurface`/`onSurfaceVariant` sit on.
const List<String> surfaceRoles = [
  'surface',
  'surfaceDim',
  'surfaceBright',
  'surfaceContainerLowest',
  'surfaceContainerLow',
  'surfaceContainer',
  'surfaceContainerHigh',
  'surfaceContainerHighest',
];

final RegExp _hexColor = RegExp(r'^#[0-9A-Fa-f]{6}$');
final RegExp _identifier = RegExp(r'^[a-z][A-Za-z0-9]*$');

/// A text style from the `type` section, in logical pixels.
class TypeStyle {
  const TypeStyle({
    required this.size,
    required this.lineHeight,
    required this.weight,
    required this.tracking,
    required this.features,
    this.family = 'sans',
  });

  final num size;
  final num lineHeight;
  final int weight;
  final num tracking;
  final List<String> features;
  final String family;
}

/// A cubic Bézier easing curve.
class Easing {
  const Easing(this.x1, this.y1, this.x2, this.y2);

  final num x1;
  final num y1;
  final num x2;
  final num y2;
}

/// One theme's colours: the scheme roles, then the status roles.
class ThemeColors {
  const ThemeColors({required this.scheme, required this.status});

  /// Role name to `#RRGGBB`, in file order.
  final Map<String, String> scheme;

  /// Role name to `#RRGGBB`, in file order.
  final Map<String, String> status;

  /// Both maps together.
  Map<String, String> get all => {...scheme, ...status};
}

/// The parsed and validated contents of `tokens.json`.
class Tokens {
  const Tokens({
    required this.name,
    required this.version,
    required this.themes,
    required this.fontFamilies,
    required this.displayFontFamilies,
    required this.typeScale,
    required this.typeCustom,
    required this.space,
    required this.radius,
    required this.size,
    required this.opacity,
    required this.durations,
    required this.easings,
  });

  final String name;
  final int version;

  /// Theme name (`light`, `dark`) to its colours.
  final Map<String, ThemeColors> themes;

  /// The sans-serif stack; the member app uses the first entry.
  final List<String> fontFamilies;
  final List<String> displayFontFamilies;
  final Map<String, TypeStyle> typeScale;
  final Map<String, TypeStyle> typeCustom;
  final Map<String, num> space;
  final Map<String, num> radius;
  final Map<String, num> size;
  final Map<String, num> opacity;

  /// Name to milliseconds.
  final Map<String, int> durations;
  final Map<String, Easing> easings;

  /// Parses [source] and checks every rule. Throws [TokenError] listing all
  /// problems if any rule fails.
  static Tokens parse(String source) {
    final problems = <String>[];
    final Object? root;
    try {
      root = jsonDecode(source);
    } on FormatException catch (e) {
      throw TokenError(['not valid JSON: ${e.message}']);
    }
    if (root is! Map<String, Object?>) {
      throw TokenError(['the top level must be an object']);
    }
    final reader = _Reader(problems);

    final meta = reader.object(root, 'meta');
    final name = reader.string(meta, 'meta.name');
    final version = reader.integer(meta, 'meta.version');

    final colorSection = reader.object(root, 'color');
    final themes = <String, ThemeColors>{};
    for (final theme in themeNames) {
      final t = reader.object(colorSection, theme, path: 'color.$theme');
      themes[theme] = ThemeColors(
        scheme: reader.colors(
          t,
          'scheme',
          'color.$theme.scheme',
          requiredSchemeRoles,
        ),
        status: reader.colors(
          t,
          'status',
          'color.$theme.status',
          requiredStatusRoles,
        ),
      );
    }
    for (final key in colorSection.keys) {
      if (!themeNames.contains(key)) {
        problems.add('color.$key: unknown theme (expected $themeNames)');
      }
    }

    final font = reader.object(root, 'font');
    final family = reader.object(font, 'family', path: 'font.family');
    final fontFamilies = reader.fontStack(family, 'sans');
    final displayFontFamilies = reader.fontStack(family, 'display');

    final type = reader.object(root, 'type');
    final typeScale = reader.typeStyles(
      reader.object(type, 'scale', path: 'type.scale'),
      'type.scale',
      required: requiredTypeRoles,
    );
    final typeCustom = reader.typeStyles(
      reader.object(type, 'custom', path: 'type.custom'),
      'type.custom',
    );
    for (final key in typeCustom.keys) {
      if (typeScale.containsKey(key)) {
        problems.add('type.custom.$key: clashes with a type.scale role');
      }
    }

    final motion = reader.object(root, 'motion');
    final durations = <String, int>{};
    reader
        .numbers(reader.object(motion, 'duration'), 'motion.duration')
        .forEach((k, v) {
          if (v is int && v > 0) {
            durations[k] = v;
          } else {
            problems.add('motion.duration.$k: must be a positive integer (ms)');
          }
        });
    final easings = <String, Easing>{};
    final easingSection = reader.object(motion, 'easing');
    easingSection.forEach((k, v) {
      reader.checkIdentifier(k, 'motion.easing.$k');
      if (v is List && v.length == 4 && v.every((n) => n is num)) {
        final p = v.cast<num>();
        if (p[0] < 0 || p[0] > 1 || p[2] < 0 || p[2] > 1) {
          problems.add('motion.easing.$k: x1 and x2 must be within 0..1');
        }
        easings[k] = Easing(p[0], p[1], p[2], p[3]);
      } else {
        problems.add('motion.easing.$k: must be four numbers [x1, y1, x2, y2]');
      }
    });

    final opacity = reader.numbers(reader.object(root, 'opacity'), 'opacity');
    opacity.forEach((k, v) {
      if (v < 0 || v > 1) problems.add('opacity.$k: must be within 0..1');
    });

    final tokens = Tokens(
      name: name,
      version: version,
      themes: themes,
      fontFamilies: fontFamilies,
      displayFontFamilies: displayFontFamilies,
      typeScale: typeScale,
      typeCustom: typeCustom,
      space: reader.lengths(reader.object(root, 'space'), 'space'),
      radius: reader.lengths(reader.object(root, 'radius'), 'radius'),
      size: reader.lengths(reader.object(root, 'size'), 'size'),
      opacity: opacity,
      durations: durations,
      easings: easings,
    );

    for (final key in root.keys) {
      if (!_topLevelKeys.contains(key)) {
        problems.add('$key: unknown section (expected $_topLevelKeys)');
      }
    }

    if (problems.isEmpty) problems.addAll(contrastProblems(tokens));
    if (problems.isNotEmpty) throw TokenError(problems);
    return tokens;
  }

  static const List<String> _topLevelKeys = [
    'meta',
    'color',
    'font',
    'type',
    'space',
    'radius',
    'size',
    'opacity',
    'motion',
  ];
}

/// Every colour pair that misses its contrast minimum, as messages.
///
/// Rules, for each theme:
/// - every `onX` role against `X`: text contrast;
/// - `onSurface` and `onSurfaceVariant` against every surface role: text;
/// - [accentRolesOnSurfaces] against every surface role: text;
/// - `outline` against every surface role: non-text.
List<String> contrastProblems(Tokens tokens) {
  final problems = <String>[];
  for (final entry in tokens.themes.entries) {
    final colors = entry.value.all;
    void check(String fg, String bg, double min) {
      final ratio = contrastRatio(colors[fg]!, colors[bg]!);
      if (ratio < min) {
        problems.add(
          'color.${entry.key}: $fg on $bg is '
          '${ratio.toStringAsFixed(2)}:1, below $min:1',
        );
      }
    }

    for (final role in colors.keys) {
      if (!role.startsWith('on') || role == 'onSurfaceVariant') continue;
      final base = role.substring(2);
      final bg = base[0].toLowerCase() + base.substring(1);
      if (colors.containsKey(bg)) check(role, bg, minTextContrast);
    }
    for (final bg in surfaceRoles) {
      check('onSurface', bg, minTextContrast);
      check('onSurfaceVariant', bg, minTextContrast);
      for (final fg in accentRolesOnSurfaces) {
        check(fg, bg, minTextContrast);
      }
      check('outline', bg, minNonTextContrast);
    }
  }
  return problems;
}

class _Reader {
  _Reader(this.problems);

  final List<String> problems;

  Map<String, Object?> object(
    Map<String, Object?> parent,
    String key, {
    String? path,
  }) {
    final value = parent[key];
    if (value is Map<String, Object?>) return value;
    problems.add('${path ?? key}: must be an object');
    return const {};
  }

  String string(Map<String, Object?> parent, String path) {
    final value = parent[path.split('.').last];
    if (value is String && value.isNotEmpty) return value;
    problems.add('$path: must be a non-empty string');
    return '';
  }

  int integer(Map<String, Object?> parent, String path) {
    final value = parent[path.split('.').last];
    if (value is int) return value;
    problems.add('$path: must be an integer');
    return 0;
  }

  List<String> fontStack(Map<String, Object?> section, String key) {
    final value = section[key];
    if (value is List &&
        value.isNotEmpty &&
        value.every((item) => item is String && item.trim().isNotEmpty)) {
      return value.cast<String>();
    }
    problems.add('font.family.$key: must be a non-empty list of strings');
    return const [];
  }

  void checkIdentifier(String key, String path) {
    if (!_identifier.hasMatch(key)) {
      problems.add('$path: names must be lowerCamelCase ASCII');
    }
  }

  Map<String, num> numbers(Map<String, Object?> section, String path) {
    final out = <String, num>{};
    section.forEach((k, v) {
      checkIdentifier(k, '$path.$k');
      if (v is num) {
        out[k] = v;
      } else {
        problems.add('$path.$k: must be a number');
      }
    });
    return out;
  }

  Map<String, num> lengths(Map<String, Object?> section, String path) {
    final out = numbers(section, path);
    out.forEach((k, v) {
      if (v < 0) problems.add('$path.$k: must not be negative');
    });
    return out;
  }

  Map<String, String> colors(
    Map<String, Object?> parent,
    String key,
    String path,
    List<String> required,
  ) {
    final section = object(parent, key, path: path);
    final out = <String, String>{};
    section.forEach((k, v) {
      if (!required.contains(k)) {
        problems.add('$path.$k: unknown role');
      } else if (v is String && _hexColor.hasMatch(v)) {
        out[k] = v.toUpperCase();
      } else {
        problems.add('$path.$k: must be a colour written #RRGGBB');
      }
    });
    for (final role in required) {
      if (!section.containsKey(role)) problems.add('$path.$role: missing');
    }
    // Emit in the canonical order so the outputs don't depend on file order.
    return {
      for (final role in required)
        if (out.containsKey(role)) role: out[role]!,
    };
  }

  Map<String, TypeStyle> typeStyles(
    Map<String, Object?> section,
    String path, {
    List<String>? required,
  }) {
    final out = <String, TypeStyle>{};
    section.forEach((k, v) {
      final p = '$path.$k';
      checkIdentifier(k, p);
      if (required != null && !required.contains(k)) {
        problems.add('$p: unknown role');
        return;
      }
      if (v is! Map<String, Object?>) {
        problems.add('$p: must be an object');
        return;
      }
      final size = v['size'];
      final lineHeight = v['lineHeight'];
      final weight = v['weight'];
      final tracking = v['tracking'];
      final features = v['features'] ?? const <Object?>[];
      final family = v.containsKey('family') ? v['family'] : 'sans';
      var ok = true;
      if (size is! num || size <= 0) {
        problems.add('$p.size: must be a positive number');
        ok = false;
      }
      if (lineHeight is! num || lineHeight <= 0) {
        problems.add('$p.lineHeight: must be a positive number');
        ok = false;
      } else if (size is num && lineHeight < size) {
        problems.add('$p.lineHeight: must not be below size');
        ok = false;
      }
      if (weight is! int || weight < 100 || weight > 900 || weight % 100 != 0) {
        problems.add('$p.weight: must be 100, 200, ... or 900');
        ok = false;
      }
      if (tracking is! num) {
        problems.add('$p.tracking: must be a number');
        ok = false;
      }
      if (features is! List ||
          !features.every((f) => f is String && f.length == 4)) {
        problems.add('$p.features: must be a list of 4-letter OpenType tags');
        ok = false;
      }
      if (family != 'sans' && family != 'display') {
        problems.add('$p.family: must be sans or display');
        ok = false;
      }
      for (final key in v.keys) {
        if (!const [
          'size',
          'lineHeight',
          'weight',
          'tracking',
          'features',
          'family',
        ].contains(key)) {
          problems.add('$p.$key: unknown field');
          ok = false;
        }
      }
      if (ok) {
        out[k] = TypeStyle(
          size: size as num,
          lineHeight: lineHeight as num,
          weight: weight as int,
          tracking: tracking as num,
          features: (features as List).cast<String>(),
          family: family as String,
        );
      }
    });
    if (required != null) {
      for (final role in required) {
        if (!section.containsKey(role)) problems.add('$path.$role: missing');
      }
      return {
        for (final role in required)
          if (out.containsKey(role)) role: out[role]!,
      };
    }
    return out;
  }
}
