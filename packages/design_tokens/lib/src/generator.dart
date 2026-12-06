import 'dart:io';

import 'css_emitter.dart';
import 'dart_emitter.dart';
import 'format.dart';
import 'tokens.dart';

/// A generated file: its path relative to the repository root, and its
/// content with `\n` line endings.
class GeneratedFile {
  const GeneratedFile(this.path, this.content);

  final String path;
  final String content;
}

/// Formats Dart source. The default runs the SDK's own `dart format`, the
/// formatter CI checks the member app with.
typedef DartFormat = Future<String> Function(String source);

/// Every output of [tokens], in a fixed order.
Future<List<GeneratedFile>> generate(
  Tokens tokens, {
  DartFormat format = sdkDartFormat,
}) async => [
  GeneratedFile(dartOutputPath, await format(emitDart(tokens))),
  GeneratedFile(cssOutputPath, emitCss(tokens)),
];

/// Runs `dart format` from the SDK running this program on a temporary copy
/// of [source] and returns the result with `\n` line endings.
Future<String> sdkDartFormat(String source) async {
  final dir = await Directory.systemTemp.createTemp('design_tokens_');
  try {
    final file = File('${dir.path}${Platform.pathSeparator}tokens.g.dart');
    await file.writeAsString(source);
    final result = await Process.run(Platform.resolvedExecutable, [
      'format',
      '--output=write',
      file.path,
    ]);
    if (result.exitCode != 0) {
      throw StateError(
        'dart format failed (${result.exitCode}):\n${result.stderr}',
      );
    }
    return normalizeNewlines(await file.readAsString());
  } finally {
    await dir.delete(recursive: true);
  }
}

/// [text] with `\r\n` turned into `\n`, so a Windows checkout with
/// `core.autocrlf` compares equal to the generated output.
String normalizeNewlines(String text) => text.replaceAll('\r\n', '\n');

/// The repository root: the nearest directory, from [start] upwards, that
/// holds `packages/design_tokens/tokens.json`. Null if there is none.
Directory? findRepoRoot(Directory start) {
  var dir = start.absolute;
  while (true) {
    if (File('${dir.path}/$tokensPath').existsSync()) return dir;
    final parent = dir.parent;
    if (parent.path == dir.path) return null;
    dir = parent;
  }
}

/// Paths of [files] whose copy under [root] is missing or differs.
List<String> outOfSync(Directory root, List<GeneratedFile> files) => [
  for (final f in files)
    if (!_matches(File('${root.path}/${f.path}'), f.content)) f.path,
];

bool _matches(File file, String content) =>
    file.existsSync() && normalizeNewlines(file.readAsStringSync()) == content;

/// Writes [files] under [root] with `\n` line endings. Returns the paths
/// whose content changed.
List<String> writeAll(Directory root, List<GeneratedFile> files) {
  final changed = outOfSync(root, files);
  for (final f in files) {
    if (!changed.contains(f.path)) continue;
    final file = File('${root.path}/${f.path}');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(f.content);
  }
  return changed;
}
