import 'tokens.dart';

/// Where the generated files go, relative to the repository root.
const String tokensPath = 'packages/design_tokens/tokens.json';
const String dartOutputPath = 'apps/member/lib/src/design/tokens.g.dart';
const String cssOutputPath = 'apps/coach/app/tokens.css';

/// The banner at the top of each generated file, as comment lines starting
/// with [prefix].
String generatedHeader(Tokens tokens, String prefix) => [
  'GENERATED CODE. Do not edit by hand.',
  'Source: $tokensPath (${tokens.name}, version ${tokens.version}).',
  'Regenerate with tool/tokens or tool/tokens.ps1. CI job tokens-check',
  'fails when this file is out of date.',
].map((line) => '$prefix $line').join('\n');

/// [n] without a trailing `.0`, so 4.0 prints as 4 and 0.5 as 0.5.
String fmt(num n) {
  if (n is double && n == n.truncateToDouble() && n.abs() < 1e15) {
    return n.toInt().toString();
  }
  return n.toString();
}

/// `primaryContainer` to `primary-container`.
String kebab(String camel) =>
    camel.replaceAllMapped(RegExp('[A-Z]'), (m) => '-${m[0]!.toLowerCase()}');
