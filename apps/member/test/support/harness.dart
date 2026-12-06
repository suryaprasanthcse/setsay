import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotter_member/src/design/design.dart';

/// One screenshot configuration from ORRERY_SPEC.md §10.2: theme, text
/// scale and phone size.
class ScreenConfig {
  const ScreenConfig(this.brightness, this.textScale, this.size);

  final Brightness brightness;
  final double textScale;

  /// Logical size in dp.
  final Size size;

  /// For golden file names, such as `dark_2.0x_412x915`.
  String get id =>
      '${brightness.name}_${textScale.toStringAsFixed(1)}x_'
      '${size.width.toInt()}x${size.height.toInt()}';
}

/// The two phone sizes in ORRERY_SPEC.md §10.2.
const List<Size> phoneSizes = [Size(360, 800), Size(412, 915)];

/// The two text scales in ORRERY_SPEC.md §10.2.
const List<double> textScales = [1.0, 2.0];

/// Every combination of theme, text scale and phone size.
final List<ScreenConfig> allScreenConfigs = [
  for (final brightness in Brightness.values)
    for (final scale in textScales)
      for (final size in phoneSizes) ScreenConfig(brightness, scale, size),
];

/// Wraps the app in golden tests; goldens capture this boundary.
const Key screenBoundaryKey = Key('screen-boundary');

/// Golden pixel density. 2.0 keeps text legible when reviewing images.
const double goldenPixelRatio = 2.0;

/// Pumps [screen] in the member app's theme at [config] and settles it.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen,
  ScreenConfig config,
) async {
  tester.view
    ..devicePixelRatio = goldenPixelRatio
    ..physicalSize = config.size * goldenPixelRatio;
  tester.platformDispatcher.textScaleFactorTestValue = config.textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(
    RepaintBoundary(
      key: screenBoundaryKey,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: SpotterTheme.light(),
        darkTheme: SpotterTheme.dark(),
        themeMode: config.brightness == Brightness.dark
            ? ThemeMode.dark
            : ThemeMode.light,
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
