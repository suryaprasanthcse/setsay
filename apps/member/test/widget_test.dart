import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:spotter_member/main.dart';
import 'package:spotter_member/src/build_info.dart';

void main() {
  testWidgets('diagnostics screen shows the commit SHA', (tester) async {
    await tester.pumpWidget(const SpotterApp());

    await tester.tap(find.byKey(const Key('open-diagnostics')));
    await tester.pumpAndSettle();

    expect(find.text('Diagnostics'), findsOneWidget);
    expect(find.byKey(const Key('diag-commit')), findsOneWidget);
    expect(find.text(BuildInfo.gitSha), findsOneWidget);
  });
}
