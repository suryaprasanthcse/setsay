import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Literal styling that must come from the tokens instead. Each pattern runs
/// on the source with comments removed.
final Map<String, RegExp> _forbidden = {
  'a colour literal': RegExp(r'\bColor\s*\(\s*0x|\bColor\.from(ARGB|RGBO)\b'),
  'a Colors.* constant': RegExp(r'\bColors\.'),
  'a new TextStyle (use the theme or SpotterType)': RegExp(r'\bTextStyle\s*\('),
  'a literal font size or weight': RegExp(
    r'\b(fontSize|fontWeight|letterSpacing|height)\s*:\s*[\d.]',
  ),
  'a literal inset': RegExp(r'\bEdgeInsets(Directional)?\.\w+\([^)]*\b\d'),
  'a literal radius': RegExp(r'\b(Radius|BorderRadius)\.circular\(\s*\d'),
  'a literal width, height or size': RegExp(
    r'\b(width|height|size|minWidth|minHeight|spacing|runSpacing|thickness|space)\s*:\s*\d',
  ),
  'a literal Size': RegExp(r'\bSize(\.square)?\s*\(\s*\d'),
  'a literal Duration': RegExp(r'\bDuration\s*\('),
  'a literal opacity': RegExp(r'\b(alpha|opacity)\s*:\s*[\d.]'),
};

String _stripComments(String source) => source
    .replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '')
    .replaceAll(RegExp(r'//.*'), '');

void main() {
  test('the theme and base components use only tokens', () {
    final dir = Directory('lib/src/design');
    final files =
        dir
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))
            .where((f) => !f.path.endsWith('.g.dart'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    expect(files, isNotEmpty);

    final violations = <String>[];
    for (final file in files) {
      final lines = _stripComments(file.readAsStringSync()).split('\n');
      for (var i = 0; i < lines.length; i++) {
        _forbidden.forEach((what, pattern) {
          if (pattern.hasMatch(lines[i])) {
            violations.add('${file.path}:${i + 1}: $what: ${lines[i].trim()}');
          }
        });
      }
    }
    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('the scan catches literals', () {
    const samples = [
      'color: Color(0xFF000000),',
      'color: Colors.red,',
      'style: TextStyle(color: c),',
      'padding: EdgeInsets.all(16),',
      'padding: EdgeInsetsDirectional.only(start: 8),',
      'borderRadius: BorderRadius.circular(12),',
      'const SizedBox(height: 8),',
      'minimumSize: Size(48, 56),',
      'duration: Duration(milliseconds: 200),',
      'withValues(alpha: 0.5)',
    ];
    for (final sample in samples) {
      expect(
        _forbidden.values.any((p) => p.hasMatch(sample)),
        isTrue,
        reason: sample,
      );
    }
    expect(
      _forbidden.values.any(
        (p) => p.hasMatch('padding: EdgeInsets.all(SpotterSpace.lg),'),
      ),
      isFalse,
    );
  });
}
