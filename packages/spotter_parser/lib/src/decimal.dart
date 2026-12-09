/// An exact base-10 value for checking bounds before rounding to stored units.
class Decimal {
  Decimal(this.coefficient, this.places);

  factory Decimal.parse(String text) {
    final point = text.indexOf('.');
    return Decimal(
      BigInt.parse(text.replaceFirst('.', '')),
      point < 0 ? 0 : text.length - point - 1,
    );
  }

  final BigInt coefficient;
  final int places;
  late final BigInt scale = BigInt.from(10).pow(places);

  int compareTo(Decimal other) =>
      (coefficient * other.scale).compareTo(other.coefficient * scale);

  int compareToInt(int other) =>
      coefficient.compareTo(BigInt.from(other) * scale);

  bool isIntegralWhenScaled(int multiplier) =>
      (coefficient * BigInt.from(multiplier)) % scale == BigInt.zero;

  int roundScaled(int numerator, [int denominator = 1]) {
    final value = coefficient * BigInt.from(numerator);
    final divisor = scale * BigInt.from(denominator);
    final rounded =
        (value.abs() * BigInt.two + divisor) ~/ (divisor * BigInt.two);
    return rounded.toInt() * value.sign;
  }

  String plusHalf() {
    final shifted = places == 0 ? coefficient * BigInt.from(10) : coefficient;
    final placesAfter = places == 0 ? 1 : places;
    final half = BigInt.from(5) * BigInt.from(10).pow(placesAfter - 1);
    final sum = shifted + half;
    final digits = sum.abs().toString().padLeft(placesAfter + 1, '0');
    final point = digits.length - placesAfter;
    final sign = sum.isNegative ? '-' : '';
    final whole = digits.substring(0, point);
    final fraction = digits.substring(point);
    return '$sign$whole.$fraction';
  }
}
