import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import '../features/projects/projects_support.dart';

/// DNT-33 (monkey, seed 4404): a page opened by a `taskflow://` link (a
/// notification, a widget, a tile) is the only page on the stack. Its
/// "Kapat" threw "There is nothing to pop" and did nothing; now it goes to
/// Bugün. Opened from inside the app it still goes back.
void main() {
  const pages = [
    '/timer',
    '/suggest',
    '/plan',
    '/weekly',
    '/budget',
    '/search',
    '/trash',
    '/logbook',
    '/locked-days',
    '/backup',
    '/logs',
    '/achievements',
    '/themes',
  ];

  for (final page in pages) {
    testWidgets('$page opened by a link: Kapat goes to Bugün', (tester) async {
      final app = await ProjectsApp.launch(tester, location: page);
      expect(app.location, page);
      await tester.tap(bySpokenLabel('Kapat').first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(app.location, '/today');
    });
  }

  testWidgets('opened from inside the app: Kapat goes back', (tester) async {
    final app = await ProjectsApp.launch(tester);
    // push completes only when the page closes: not awaited.
    unawaited(app.router.push('/trash'));
    await tester.pumpAndSettle();
    await tester.tap(bySpokenLabel('Kapat').first);
    await tester.pumpAndSettle();
    expect(app.location, '/projects');
  });
}
