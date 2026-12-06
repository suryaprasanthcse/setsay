// C-U2 goldens (ORRERY_SPEC.md §10.2): each base-component gallery in light
// and dark, at text scales 1.0 and 2.0, at 360 x 800 and 412 x 915 dp.
//
// Goldens are generated and compared on the Linux CI runner only, so fonts
// and rendering match; on any other OS these tests are skipped. CI job
// `member-goldens` runs them; see apps/member/test/golden/README.md.
@Tags(['golden'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../support/galleries.dart';
import '../support/harness.dart';

void main() {
  final skip = Platform.isLinux
      ? null
      : 'goldens run on the Linux CI runner only (ORRERY_SPEC.md §10.2)';

  for (final gallery in galleries) {
    group(gallery.name, () {
      for (final config in allScreenConfigs) {
        testWidgets(config.id, (tester) async {
          await pumpScreen(tester, gallery.build(), config);
          await expectLater(
            find.byKey(screenBoundaryKey),
            matchesGoldenFile('goldens/${gallery.name}/${config.id}.png'),
          );
        }, skip: skip != null);
      }
    }, skip: skip);
  }
}
