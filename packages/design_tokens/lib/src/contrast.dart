import 'dart:math' as math;

/// The WCAG 2 contrast ratio of two `#RRGGBB` colours, from 1 to 21.
double contrastRatio(String a, String b) {
  final la = relativeLuminance(a);
  final lb = relativeLuminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

/// WCAG 2 relative luminance of a `#RRGGBB` colour, from 0 to 1.
double relativeLuminance(String hex) {
  final value = int.parse(hex.substring(1), radix: 16);
  double channel(int shift) {
    final c = ((value >> shift) & 0xFF) / 255;
    return c <= 0.04045
        ? c / 12.92
        : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(16) + 0.7152 * channel(8) + 0.0722 * channel(0);
}
