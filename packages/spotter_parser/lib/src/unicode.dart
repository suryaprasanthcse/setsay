import 'dart:convert';
import 'dart:typed_data';

import 'model.dart';
import 'unicode_data.dart';

typedef _Scalar = ({int rune, SourceSpan span});

class _TableReader {
  _TableReader(String data) : bytes = base64Decode(data);

  final Uint8List bytes;
  int offset = 0;
  bool get hasNext => offset < bytes.length;

  int read() {
    var value = 0;
    var shift = 0;
    while (true) {
      final byte = bytes[offset++];
      value |= (byte & 127) << shift;
      if (byte < 128) return value;
      shift += 7;
    }
  }
}

final _decompositions = _readDecompositions();
final _combiningClasses = _readCombiningClasses();
final _compositions = _readCompositions();

Map<int, List<int>> _readDecompositions() {
  final reader = _TableReader(decompositionData);
  final decompositions = <int, List<int>>{};
  while (reader.hasNext) {
    final rune = reader.read();
    decompositions[rune] = List.generate(reader.read(), (_) => reader.read());
  }
  return decompositions;
}

Map<int, int> _readCombiningClasses() {
  final reader = _TableReader(combiningClassData);
  final classes = <int, int>{};
  while (reader.hasNext) {
    final rune = reader.read();
    classes[rune] = reader.read();
  }
  return classes;
}

Map<int, Map<int, int>> _readCompositions() {
  final reader = _TableReader(compositionData);
  final pairs = <int, Map<int, int>>{};
  while (reader.hasNext) {
    final first = reader.read();
    (pairs[first] ??= {})[reader.read()] = reader.read();
  }
  return pairs;
}

const _syllableBase = 0xac00;
const _leadingBase = 0x1100;
const _vowelBase = 0x1161;
const _trailingBase = 0x11a7;
const _vowels = 21;
const _trailing = 28;
const _syllableCount = 19 * _vowels * _trailing;

List<int> _decompose(int rune) {
  final syllable = rune - _syllableBase;
  if (syllable < 0 || syllable >= _syllableCount) {
    return _decompositions[rune] ?? [rune];
  }
  return [
    _leadingBase + syllable ~/ (_vowels * _trailing),
    _vowelBase + syllable ~/ _trailing % _vowels,
    if (syllable % _trailing != 0) _trailingBase + syllable % _trailing,
  ];
}

int? _compose(int first, int second) {
  final leading = first - _leadingBase;
  final vowel = second - _vowelBase;
  if (leading >= 0 && leading < 19 && vowel >= 0 && vowel < _vowels) {
    return _syllableBase + (leading * _vowels + vowel) * _trailing;
  }
  final syllable = first - _syllableBase;
  final trailing = second - _trailingBase;
  if (syllable >= 0 &&
      syllable < _syllableCount &&
      syllable % _trailing == 0 &&
      trailing > 0 &&
      trailing < _trailing) {
    return first + trailing;
  }
  return _compositions[first]?[second];
}

SourceSpan coverSpans(Iterable<SourceSpan> spans) => spans.reduce(
  (a, b) => (
    start: a.start < b.start ? a.start : b.start,
    end: a.end > b.end ? a.end : b.end,
  ),
);

/// NFKC with provenance through decomposition, ordering and composition.
({String text, List<SourceSpan> spans}) unicodeNormalise(String input) {
  final ordered = <_Scalar>[];
  var offset = 0;
  for (final rune in input.runes) {
    final end = offset + (rune > 0xffff ? 2 : 1);
    for (final part in _decompose(rune)) {
      final combining = _combiningClasses[part] ?? 0;
      var position = ordered.length;
      if (combining != 0) {
        while (position > 0 &&
            (_combiningClasses[ordered[position - 1].rune] ?? 0) > combining) {
          position--;
        }
      }
      ordered.insert(position, (rune: part, span: (start: offset, end: end)));
    }
    offset = end;
  }

  final composed = <_Scalar>[];
  var starter = -1;
  var lastClass = 0;
  for (final scalar in ordered) {
    final combining = _combiningClasses[scalar.rune] ?? 0;
    if (starter >= 0 && (lastClass == 0 || lastClass < combining)) {
      final leading = composed[starter];
      final combined = _compose(leading.rune, scalar.rune);
      if (combined != null) {
        composed[starter] = (
          rune: combined,
          span: coverSpans([leading.span, scalar.span]),
        );
        continue;
      }
    }
    if (combining == 0) starter = composed.length;
    lastClass = combining;
    composed.add(scalar);
  }

  final text = StringBuffer();
  final spans = <SourceSpan>[];
  for (final scalar in composed) {
    final lower = switch (scalar.rune) {
      0x2018 || 0x2019 || 0x201a || 0x201b => "'",
      0x201c || 0x201d || 0x201e || 0x201f => '"',
      0x2010 || 0x2011 || 0x2012 || 0x2013 || 0x2014 || 0x2015 || 0x2212 => '-',
      _ => String.fromCharCode(scalar.rune).toLowerCase(),
    };
    text.write(lower);
    spans.addAll(List.filled(lower.length, scalar.span));
  }
  return (text: text.toString(), spans: spans);
}
