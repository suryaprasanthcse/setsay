import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the bundled Voltage fonts and the pinned SDK's Material icons so
/// the gallery goldens render the same font assets as the app.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    (FontLoader('Barlow')
          ..addFont(rootBundle.load('assets/fonts/Barlow-Medium.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Barlow-SemiBold.ttf')))
        .load(),
    (FontLoader('Barlow Condensed')
          ..addFont(rootBundle.load('assets/fonts/BarlowCondensed-Bold.ttf')))
        .load(),
    _loadIcons(),
  ]);
  await testMain();
}

Future<void> _loadIcons() async {
  final dir = _materialFontsDir();
  // Match the name case-insensitively: the SDK ships
  // MaterialIcons-Regular.otf, and Linux file names are case-sensitive.
  final file = dir.existsSync()
      ? dir
            .listSync()
            .whereType<File>()
            .where(
              (f) =>
                  f.uri.pathSegments.last.toLowerCase() ==
                  'materialicons-regular.otf',
            )
            .firstOrNull
      : null;
  if (file == null) {
    throw StateError(
      'MaterialIcons missing from ${dir.path}; goldens would '
      'render with the test font. Run `flutter precache` and retry.',
    );
  }
  await (FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync()))))
      .load();
}

/// `<flutter root>/bin/cache/artifacts/material_fonts`, found from
/// FLUTTER_ROOT or, failing that, from the flutter_tester executable, which
/// lives under the SDK's `bin/cache`.
Directory _materialFontsDir() {
  const relative = 'bin/cache/artifacts/material_fonts';
  final candidates = <Directory>[];
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null && root.isNotEmpty) {
    candidates.add(Directory('$root/$relative'));
  }
  var dir = File(Platform.resolvedExecutable).parent;
  while (dir.parent.path != dir.path) {
    candidates.add(Directory('${dir.path}/$relative'));
    dir = dir.parent;
  }
  for (final candidate in candidates) {
    if (candidate.existsSync()) return candidate;
  }
  throw StateError(
    'Could not find $relative under FLUTTER_ROOT or above '
    '${Platform.resolvedExecutable}.',
  );
}
