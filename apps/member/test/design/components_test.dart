import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotter_member/src/design/design.dart';

import '../support/galleries.dart';
import '../support/harness.dart';

const ScreenConfig _small = ScreenConfig(Brightness.light, 1.0, Size(360, 800));
const ScreenConfig _largeText = ScreenConfig(
  Brightness.dark,
  2.0,
  Size(360, 800),
);

Widget _host(Widget child) => Scaffold(
  body: Padding(padding: const EdgeInsets.all(SpotterSpace.lg), child: child),
);

double _contrastRatio(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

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
      expect(
        theme.textTheme.displayLarge?.fontFamily,
        SpotterType.displayFontFamily,
      );
      expect(
        SpotterType.numericMedium.fontFamily,
        SpotterType.displayFontFamily,
      );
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

    for (final brightness in Brightness.values) {
      testWidgets('disabled Save is muted and readable in ${brightness.name}', (
        tester,
      ) async {
        const enabled = Key('enabled-save');
        const disabled = Key('disabled-save');
        await pumpScreen(
          tester,
          _host(
            Column(
              children: [
                SpotterButton(
                  key: enabled,
                  label: 'Save set',
                  onPressed: () {},
                ),
                const SpotterButton(
                  key: disabled,
                  label: 'Save set',
                  onPressed: null,
                ),
              ],
            ),
          ),
          ScreenConfig(brightness, _small.textScale, _small.size),
        );

        Color fill(Key key) => tester
            .widget<Material>(
              find.descendant(
                of: find.byKey(key),
                matching: find.byType(Material),
              ),
            )
            .color!;
        Color label(Key key) => DefaultTextStyle.of(
          tester.element(
            find.descendant(
              of: find.byKey(key),
              matching: find.text('Save set'),
            ),
          ),
        ).style.color!;

        final disabledButton = tester.widget<FilledButton>(
          find.descendant(
            of: find.byKey(disabled),
            matching: find.byType(FilledButton),
          ),
        );
        final enabledButton = tester.widget<FilledButton>(
          find.descendant(
            of: find.byKey(enabled),
            matching: find.byType(FilledButton),
          ),
        );
        final scheme = Theme.of(tester.element(find.byKey(disabled)))
            .colorScheme;
        final pressedFill = Color.alphaBlend(
          enabledButton.style!.overlayColor!.resolve({WidgetState.pressed})!,
          fill(enabled),
        );

        expect(disabledButton.enabled, isFalse);
        expect(fill(disabled), isNot(fill(enabled)));
        expect(fill(disabled), isNot(pressedFill));
        expect(label(disabled), isNot(label(enabled)));
        expect(
          fill(disabled),
          Color.alphaBlend(
            scheme.onSurface.withValues(alpha: SpotterOpacity.disabledFill),
            scheme.surface,
          ),
        );
        expect(
          label(disabled),
          Color.alphaBlend(
            scheme.onSurface.withValues(alpha: SpotterOpacity.disabledLabel),
            fill(disabled),
          ),
        );
        expect(
          _contrastRatio(label(disabled), fill(disabled)),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          disabledButton.style!.overlayColor!.resolve({
            WidgetState.disabled,
            WidgetState.pressed,
          }),
          isNull,
        );
      });
    }

    testWidgets('destructive uses an error-coloured outline and label', (
      tester,
    ) async {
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
      final style = tester
          .widget<OutlinedButton>(find.byType(OutlinedButton))
          .style!;
      expect(style.foregroundColor!.resolve({}), SpotterColors.light.error);
      expect(style.side!.resolve({})!.color, SpotterColors.light.error);
    });
  });

  group('SpotterConfirmCard', () {
    testWidgets('explains a blocked save and re-enables it after editing', (
      tester,
    ) async {
      var attempts = 0;
      var grams = 1120000;
      await pumpScreen(
        tester,
        _host(
          StatefulBuilder(
            builder: (context, setState) => SpotterConfirmCard(
              exercise: 'Bench press',
              fields: SpotterField(
                label: 'Load',
                value: '${grams ~/ 1000}',
                unit: 'kg',
              ),
              loadReview: SpotterLoadReview(
                grams: grams,
                maximumGrams: 500000,
                previousGrams: 80000,
              ),
              onSave: () async {
                attempts++;
                return true;
              },
              onEdit: () => setState(() => grams = 80000),
              onRerecord: () {},
              onDiscard: () {},
              enableSaveHaptics: false,
            ),
          ),
        ),
        _small,
      );
      expect(find.text('Load out of range'), findsOneWidget);
      final blockedSave = find.ancestor(
        of: find.text('Fix load to save'),
        matching: find.byType(FilledButton),
      );
      expect(tester.widget<FilledButton>(blockedSave).enabled, isFalse);
      await tester.tap(blockedSave, warnIfMissed: false);
      expect(attempts, 0);

      await tester.tap(find.text('Edit'));
      await tester.pump();
      expect(find.text('Load out of range'), findsNothing);
      await tester.tap(find.text('Save set'));
      await tester.pump();
      expect(attempts, 1);
    });

    testWidgets('flags unusual in-range loads without blocking review', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        _host(
          SpotterConfirmCard(
            exercise: 'Bench press',
            fields: const SpotterField(label: 'Load', value: '15', unit: 'kg'),
            loadReview: const SpotterLoadReview(
              grams: 15000,
              maximumGrams: 500000,
              previousGrams: 80000,
            ),
            onSave: () async => true,
            onEdit: () {},
            onRerecord: () {},
            onDiscard: () {},
            enableSaveHaptics: false,
          ),
        ),
        _small,
      );
      expect(find.text('Unusual load'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
        isTrue,
      );
    });

    testWidgets('waits for a local save and allows retry after failure', (
      tester,
    ) async {
      var attempts = 0;
      var edits = 0;
      var result = Completer<bool>();
      await pumpScreen(
        tester,
        _host(
          SpotterConfirmCard(
            exercise: 'Squat',
            fields: const SpotterField(label: 'Sets × reps', value: '3 × 8'),
            onSave: () {
              attempts++;
              return result.future;
            },
            onEdit: () => edits++,
            onRerecord: () {},
            onDiscard: () {},
            enableSaveHaptics: false,
          ),
        ),
        _small,
      );

      await tester.tap(find.text('Save set'));
      await tester.tap(find.text('Save set'));
      await tester.pump();
      expect(attempts, 1);
      expect(find.text('Saving set…'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
        isFalse,
      );
      expect(
        tester
            .widgetList<TextButton>(find.byType(TextButton))
            .every((button) => !button.enabled),
        isTrue,
      );

      result.complete(false);
      await tester.pump();
      await tester.tap(find.text('Edit'));
      expect(edits, 1);

      result = Completer<bool>();
      await tester.tap(find.text('Save set'));
      result.complete(true);
      await tester.pump();
      expect(attempts, 2);
      expect(find.text('Save set'), findsOneWidget);
    });

    testWidgets('appears immediately when animations are disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: SpotterTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: _host(
              SpotterConfirmCard(
                exercise: 'Squat',
                fields: const SizedBox(),
                onSave: () async => true,
                onEdit: () {},
                onRerecord: () {},
                onDiscard: () {},
                enableSaveHaptics: false,
              ),
            ),
          ),
        ),
      );
      final fade = tester.widget<FadeTransition>(
        find.descendant(
          of: find.byType(SpotterConfirmCard),
          matching: find.byType(FadeTransition),
        ),
      );
      expect(fade.opacity.value, 1);
    });
  });

  group('Voltage workout components', () {
    testWidgets('the keypad edits the selected tile at 2x', (tester) async {
      final gallery = galleries.singleWhere(
        (gallery) => gallery.name == 'manual_entry',
      );
      await pumpScreen(tester, gallery.build(), _largeText);
      await tester.tap(find.text('Reps'));
      await tester.pump();
      final tiles = tester.widgetList<SpotterValueTile>(
        find.byType(SpotterValueTile),
      );
      expect(tiles.singleWhere((tile) => tile.selected).label, 'Reps');
      await tester.tap(
        find.descendant(
          of: find.byType(SpotterNumericKeypad),
          matching: find.text('5'),
        ),
      );
      await tester.pump();
      expect(
        tester
            .widgetList<SpotterValueTile>(find.byType(SpotterValueTile))
            .singleWhere((tile) => tile.selected)
            .value,
        '5',
      );
    });

    for (final brightness in Brightness.values) {
      testWidgets('Today keeps recent sets visible in ${brightness.name}', (
        tester,
      ) async {
        final gallery = galleries.singleWhere(
          (gallery) => gallery.name == 'today',
        );
        await pumpScreen(
          tester,
          gallery.build(),
          ScreenConfig(brightness, _small.textScale, _small.size),
        );
        expect(
          tester.getBottomLeft(find.text('Recent sets')).dy,
          lessThan(800),
        );
        final hero = find.byType(SpotterTodayHero);
        expect(tester.widget<SpotterTodayHero>(hero).setCount, 3);
        await tester.tap(find.byType(SpotterRepeatLastSet));
        await tester.pump();
        expect(tester.widget<SpotterTodayHero>(hero).setCount, 4);
      });
    }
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
      expect(find.text('Check'), findsOneWidget);

      await pumpScreen(
        tester,
        _host(const SpotterField(label: 'Load', value: '100')),
        _small,
      );
      expect(find.byIcon(Icons.help_outline), findsNothing);
      expect(find.text('Check'), findsNothing);
      expect(find.byType(SpotterAiBadge), findsNothing);
    });

    testWidgets('keeps the full large values inside the confirm card', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        galleries.singleWhere((gallery) => gallery.name == 'fields').build(),
        _largeText,
      );
      for (final value in ['3 × 8', '100 kg']) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(value, findRichText: true),
        );
        final boxes = paragraph.getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: value.length),
        );
        expect(boxes, isNotEmpty);
        for (final box in boxes) {
          expect(box.left, greaterThanOrEqualTo(0));
          expect(box.right, lessThanOrEqualTo(paragraph.size.width));
          expect(box.bottom, lessThanOrEqualTo(paragraph.size.height));
        }
        expect(paragraph.overflow, isNot(TextOverflow.ellipsis));
      }
    });
  });

  group('SpotterCountStepper', () {
    testWidgets('fits two digits without moving either control at 2x', (
      tester,
    ) async {
      var value = 9;
      await pumpScreen(
        tester,
        _host(
          SpotterCard(
            child: StatefulBuilder(
              builder: (context, setState) => SpotterCountStepper(
                label: 'Sets',
                value: value,
                onChanged: (next) => setState(() => value = next),
              ),
            ),
          ),
        ),
        _largeText,
      );
      final decrease = find.byTooltip('Decrease Sets');
      final increase = find.byTooltip('Increase Sets');
      final controls = [tester.getRect(decrease), tester.getRect(increase)];
      final card = tester.getRect(find.byType(SpotterCard));

      await tester.tap(increase);
      await tester.pump();
      final number = tester.renderObject<RenderParagraph>(find.text('10'));
      final digits = number.getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: 2),
      );
      expect(digits, hasLength(1));
      expect(digits.single.right, lessThanOrEqualTo(number.size.width));
      expect([tester.getRect(decrease), tester.getRect(increase)], controls);
      for (final control in controls) {
        expect(control.left, greaterThanOrEqualTo(card.left));
        expect(control.right, lessThanOrEqualTo(card.right));
        expect(control.width, greaterThanOrEqualTo(SpotterSize.tapTarget));
      }
    });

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
          final scroll = tester
              .state<ScrollableState>(find.byType(Scrollable))
              .position;
          if (scroll.maxScrollExtent > 0) {
            await expectLater(tester, meetsGuideline(textContrastGuideline));
            // At the phone height, the viewport clips the semantics bounds of
            // partially visible controls. Measure the full targets at the same
            // width and text scale after expanding only the test viewport.
            final size = tester.view.physicalSize;
            tester.view.physicalSize = Size(
              size.width,
              size.height +
                  scroll.maxScrollExtent * tester.view.devicePixelRatio,
            );
            await tester.pumpAndSettle();
            expect(scroll.maxScrollExtent, 0);
          }
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });
      }
    }
  });
}
