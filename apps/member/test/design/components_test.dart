import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotter_member/src/design/design.dart';

import '../support/galleries.dart';
import '../support/harness.dart';

const ScreenConfig _small = ScreenConfig(Brightness.light, 1.0, Size(360, 800));

Widget _host(Widget child) => Scaffold(
  body: Padding(padding: const EdgeInsets.all(SpotterSpace.lg), child: child),
);

void main() {
  group('theme', () {
    testWidgets('takes its colours and type from the tokens', (tester) async {
      late ThemeData theme;
      await pumpScreen(
        tester,
        Builder(
          builder: (context) {
            theme = Theme.of(context);
            return const SizedBox();
          },
        ),
        _small,
      );
      expect(theme.colorScheme.primary, SpotterColors.light.primary);
      expect(theme.colorScheme.surface, SpotterColors.light.surface);
      expect(theme.extension<SpotterStatusColors>(), SpotterStatusColors.light);
      expect(
        theme.textTheme.bodyLarge?.fontSize,
        SpotterType.textTheme.bodyLarge?.fontSize,
      );
      expect(theme.textTheme.bodyLarge?.fontFamily, SpotterType.fontFamily);
    });

    testWidgets('dark mode uses the dark tokens', (tester) async {
      late ThemeData theme;
      await pumpScreen(
        tester,
        Builder(
          builder: (context) {
            theme = Theme.of(context);
            return const SizedBox();
          },
        ),
        const ScreenConfig(Brightness.dark, 1.0, Size(360, 800)),
      );
      expect(theme.colorScheme.primary, SpotterColors.dark.primary);
      expect(theme.extension<SpotterStatusColors>(), SpotterStatusColors.dark);
    });
  });

  group('SpotterButton', () {
    testWidgets('calls onPressed and meets the button height', (tester) async {
      var taps = 0;
      await pumpScreen(
        tester,
        _host(SpotterButton(label: 'Save set', onPressed: () => taps++)),
        _small,
      );
      await tester.tap(find.text('Save set'));
      expect(taps, 1);
      expect(
        tester.getSize(find.byType(FilledButton)).height,
        greaterThanOrEqualTo(SpotterSize.buttonHeight),
      );
    });

    testWidgets('a null onPressed disables it', (tester) async {
      await pumpScreen(
        tester,
        _host(const SpotterButton(label: 'Save set', onPressed: null)),
        _small,
      );
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
        isFalse,
      );
    });

    testWidgets('destructive uses the error colours', (tester) async {
      await pumpScreen(
        tester,
        _host(
          SpotterButton(
            label: 'Discard',
            variant: SpotterButtonVariant.destructive,
            onPressed: () {},
          ),
        ),
        _small,
      );
      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.byType(Material),
        ),
      );
      expect(material.color, SpotterColors.light.error);
    });
  });

  group('SpotterField', () {
    testWidgets('reads as one sentence with its marks', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpScreen(
        tester,
        _host(
          SpotterField(
            label: 'Load',
            value: '100',
            unit: 'kg',
            confidence: SpotterConfidence.low,
            aiFilled: true,
            onTap: () {},
          ),
        ),
        _small,
      );
      expect(
        tester.getSemantics(find.byType(SpotterField)),
        matchesSemantics(
          label: 'Load: 100 kg, low confidence, please check, filled by AI',
          isButton: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('marks low confidence with an icon, not colour alone', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        _host(
          const SpotterField(
            label: 'Load',
            value: '100',
            confidence: SpotterConfidence.low,
          ),
        ),
        _small,
      );
      expect(find.byIcon(Icons.help_outline), findsOneWidget);

      await pumpScreen(
        tester,
        _host(const SpotterField(label: 'Load', value: '100')),
        _small,
      );
      expect(find.byIcon(Icons.help_outline), findsNothing);
      expect(find.byType(SpotterAiBadge), findsNothing);
    });
  });

  group('SpotterCountStepper', () {
    testWidgets('steps within min and max', (tester) async {
      var value = 1;
      await pumpScreen(
        tester,
        StatefulBuilder(
          builder: (context, setState) => _host(
            SpotterCountStepper(
              label: 'Sets',
              value: value,
              min: 1,
              max: 2,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
        _small,
      );

      await tester.tap(find.byTooltip('Decrease Sets'));
      await tester.pump();
      expect(value, 1, reason: 'already at min');

      await tester.tap(find.byTooltip('Increase Sets'));
      await tester.pump();
      expect(value, 2);

      await tester.tap(find.byTooltip('Increase Sets'));
      await tester.pump();
      expect(value, 2, reason: 'already at max');
    });
  });

  group('SpotterStatusBanner', () {
    testWidgets('labels its icon and runs its action', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await pumpScreen(
        tester,
        _host(
          SpotterStatusBanner(
            status: SpotterStatus.warning,
            title: 'Open Setsay to sync 3 sets',
            actionLabel: 'Sync now',
            onAction: () => taps++,
          ),
        ),
        _small,
      );
      // The icon's label leads the banner's merged announcement.
      expect(
        find.bySemanticsLabel(RegExp(r'^Warning\nOpen Setsay to sync 3 sets')),
        findsOneWidget,
      );
      await tester.tap(find.text('Sync now'));
      expect(taps, 1);
      handle.dispose();
    });
  });

  // C-U1 (ORRERY_SPEC.md §10.1): every gallery, in both themes and at both
  // text scales and phone sizes, lays out without overflow and meets the
  // tap-target, label and contrast guidelines.
  group('accessibility', () {
    for (final gallery in galleries) {
      for (final config in allScreenConfigs) {
        testWidgets('${gallery.name} ${config.id}', (tester) async {
          final handle = tester.ensureSemantics();
          await pumpScreen(tester, gallery.build(), config);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });
      }
    }
  });
}
