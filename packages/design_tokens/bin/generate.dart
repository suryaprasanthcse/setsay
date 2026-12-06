import 'dart:io';

import 'package:design_tokens/design_tokens.dart';

const String _usage = '''
Generates the member app's Dart theme and the coach desk's CSS variables
from packages/design_tokens/tokens.json.

Usage: dart run bin/generate.dart [--check] [--root <repo root>]

  --check   Write nothing; exit 1 if a generated file is out of date.
  --root    The repository root. Default: found by walking up from the
            current directory.

Exit codes: 0 pass, 1 fail (invalid tokens or out-of-date files),
2 missing input (no tokens.json found), 64 usage error.''';

Future<void> main(List<String> args) async {
  var check = false;
  String? rootArg;
  for (var i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--check':
        check = true;
      case '--root' when i + 1 < args.length:
        rootArg = args[++i];
      case '-h' || '--help':
        stdout.writeln(_usage);
        return;
      default:
        stderr.writeln('Unknown argument: ${args[i]}\n\n$_usage');
        exitCode = 64;
        return;
    }
  }

  final root = rootArg != null
      ? Directory(rootArg)
      : findRepoRoot(Directory.current);
  final source = root == null ? null : File('${root.path}/$tokensPath');
  if (root == null || source == null || !source.existsSync()) {
    stderr.writeln('missing-input: $tokensPath not found');
    exitCode = 2;
    return;
  }

  final Tokens tokens;
  try {
    tokens = Tokens.parse(source.readAsStringSync());
  } on TokenError catch (e) {
    stderr.writeln(e);
    exitCode = 1;
    return;
  }

  final files = await generate(tokens);
  if (check) {
    final stale = outOfSync(root, files);
    if (stale.isEmpty) {
      stdout.writeln('Generated files are in sync with $tokensPath:');
      for (final f in files) {
        stdout.writeln('  ${f.path}');
      }
    } else {
      stderr.writeln(
        'Out of date with $tokensPath (run tool/tokens and commit):',
      );
      for (final path in stale) {
        stderr.writeln('  $path');
      }
      exitCode = 1;
    }
    return;
  }

  final changed = writeAll(root, files);
  for (final f in files) {
    stdout.writeln(
      '${changed.contains(f.path) ? 'wrote    ' : 'unchanged'} ${f.path}',
    );
  }
}
