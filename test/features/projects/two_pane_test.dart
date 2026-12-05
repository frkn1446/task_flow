import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../today/today_support.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 80)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<TodayApp> _open(WidgetTester tester, Size size) => TodayApp.open(
  tester,
  location: '/projects',
  size: size,
  seed: (a) async {
    final p = await a.project('Tez');
    await a.tasks.create(title: 'Kaynak tara', projectId: p.id);
    await a.project('Hobi');
  },
);

void main() {
  testWidgets('wide: tapping a project opens it beside the list (4.5.1)', (
    tester,
  ) async {
    final app = await _open(tester, const Size(1100, 700));
    await _settle(tester);
    await tester.tap(find.text('Tez').first);
    await _settle(tester);
    await _settle(tester);
    await _settle(tester);
    expect(app.topLocation, '/projects');
    expect(find.text('Kaynak tara'), findsOneWidget);
    expect(find.byKey(const ValueKey('project-selected')), findsOneWidget);
    // Both panes at once: the list still shows the other project.
    expect(find.text('Hobi'), findsOneWidget);
    final list = tester.getTopLeft(find.text('Hobi')).dx;
    final detail = tester.getTopLeft(find.text('Kaynak tara')).dx;
    expect(detail, greaterThan(list + 300));
  });

  testWidgets('narrow tablet: a project still opens as a page', (tester) async {
    final app = await _open(tester, const Size(700, 1000));
    await _settle(tester);
    await tester.tap(find.text('Tez').first);
    await tester.pumpAndSettle();
    expect(app.topLocation, startsWith('/projects/'));
  });
}
