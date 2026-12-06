import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs before every test in `test/golden/`. Loads Roboto and the Material
/// icon font from the Flutter SDK, so goldens show real text and icons
/// instead of the test font's boxes and the human lead can review them
/// (MASTER_BLUEPRINT.md R14). The fonts come from the pinned SDK, so the
/// Linux runner renders the same glyphs every run.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadSdkFonts();
  await testMain();
}

Future<void> _loadSdkFonts() async {
  final dir = _materialFontsDir();
  final files = dir.listSync().whereType<File>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  final roboto = FontLoader('Roboto');
  final icons = FontLoader('MaterialIcons');
  var robotoCount = 0;
  var iconCount = 0;
  for (final file in files) {
    final name = file.uri.pathSegments.last.toLowerCase();
    final bytes = Future.value(ByteData.sublistView(file.readAsBytesSync()));
    if (RegExp(r'^roboto-[a-z]+\.ttf$').hasMatch(name)) {
      roboto.addFont(bytes);
      robotoCount++;
    } else if (name == 'materialicons-regular.otf') {
      icons.addFont(bytes);
      iconCount++;
    }
  }
  if (robotoCount == 0 || iconCount == 0) {
    throw StateError(
      'Roboto or MaterialIcons missing from ${dir.path}; goldens would '
      'render with the test font. Run `flutter precache` and retry.',
    );
  }
  await roboto.load();
  await icons.load();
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
