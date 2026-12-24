import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/widgets/widgets.dart';

import '../features/today/today_support.dart';

/// ROADMAP 4.7: every tappable has a label, is at least 48 dp, and the main
/// screens survive text scale 2.0 without overflow.
const _screens = [
  '/today',
  '/projects',
  '/calendar',
  '/stats',
  '/settings',
  '/settings/advanced',
  '/routines',
  '/more',
  '/inbox',
  '/timeline',
  '/suggest',
  '/plan?day=today',
  '/weekly',
  '/achievements',
];

Future<TodayApp> _open(WidgetTester tester, String path, {double scale = 1}) =>
    TodayApp.open(
      tester,
      location: path,
      textScale: scale,
      seed: (a) async {
        final p = await a.project('Tez');
        await a.tasks.create(title: 'Kaynak tara', projectId: p.id);
        await a.tasks.create(
          title: 'Rapor',
          plannedDate: testDay,
          deadline: testDay.addDays(2),
        );
      },
    );

void main() {
  for (final path in _screens) {
    group(path, () {
      testWidgets('every tappable is labelled', (tester) async {
        await _open(tester, path);
        final bad = <String>[];
        for (final e in find.byType(Tappable).evaluate()) {
          final t = e.widget as Tappable;
          final hasText = find
              .descendant(of: find.byWidget(t), matching: find.byType(Text))
              .evaluate()
              .isNotEmpty;
          if ((t.semanticLabel ?? '').isEmpty && !hasText) {
            bad.add(t.child.runtimeType.toString());
          }
        }
        expect(bad, isEmpty, reason: 'unlabelled: $bad');
      });

      testWidgets('every tappable is at least 48 dp', (tester) async {
        await _open(tester, path);
        final small = <String>[];
        for (final e in find.byType(Tappable).evaluate()) {
          final size = tester.getSize(find.byWidget(e.widget));
          if (size.width < 47.9 || size.height < 47.9) {
            small.add('${(e.widget as Tappable).semanticLabel} $size');
          }
        }
        expect(small, isEmpty, reason: 'too small: $small');
      });

      testWidgets('text scale 2.0 does not overflow', (tester) async {
        await _open(tester, path, scale: 2);
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('the semantics tree of Bugün has labelled buttons', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _open(tester, '/today');
    expect(find.bySemanticsLabel(RegExp('Rapor')), findsWidgets);
    expect(find.bySemanticsLabel('Rutinler'), findsWidgets);
    handle.dispose();
  });
}
