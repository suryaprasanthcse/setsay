/// Source of "now" for the repositories; tests pass a fixed one.
typedef Clock = DateTime Function();

DateTime systemClock() => DateTime.now().toUtc();
