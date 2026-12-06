/// Facts about this build, fixed at compile time with `--dart-define`.
///
/// CI and local runs pass `--dart-define=GIT_SHA=<full commit SHA>` so the
/// diagnostics screen can show which commit a build came from (G0, check 3).
/// A build made without it shows `unknown`.
class BuildInfo {
  const BuildInfo._();

  static const String gitSha = String.fromEnvironment(
    'GIT_SHA',
    defaultValue: 'unknown',
  );

  /// The first 7 characters of [gitSha], or `unknown`.
  static String get shortSha =>
      gitSha.length >= 7 ? gitSha.substring(0, 7) : gitSha;

  static const String buildMode = bool.fromEnvironment('dart.vm.product')
      ? 'release'
      : bool.fromEnvironment('dart.vm.profile')
      ? 'profile'
      : 'debug';
}
