import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/notifications/widget_port.dart';
import 'package:task_flow/features/widgets/presentation/widget_providers.dart';

import '../today/today_support.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 80)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('the snapshot carries the open tasks, budget and suggestion', (
    tester,
  ) async {
    final app = await TodayApp.open(
      tester,
      seed: (a) async {
        await a.tasks.create(
          title: 'Raporu yaz',
          plannedDate: testDay,
          estimateMin: 30,
        );
        await a.tasks.create(title: 'Postaya git', plannedDate: testDay);
        final p = await a.app.repo.create(
          name: 'Kitap',
          deadline: testDay.addDays(9),
          targetUnit: 'sayfa',
          targetTotal: 30,
        );
        await a.tasks.create(title: 'Oku', projectId: p.id);
      },
    );
    final c = app.app.container..listen(widgetSnapshotProvider, (_, _) {});
    await _settle(tester);
    await _settle(tester);
    final s = c.read(widgetSnapshotProvider);
    expect(s.todayTitle, 'Bugün');
    expect(
      s.todayItems.map((i) => i.title),
      containsAll(['Raporu yaz', 'Postaya git', 'Oku']),
    );
    expect(s.todayItems.length, lessThanOrEqualTo(widgetTodayLimit));
    expect(s.budgetText, startsWith('Planlanan'));
    expect(s.budgetFraction, inInclusiveRange(0, 1));
    expect(s.paceText, 'Kitap: Bugün: 3 sayfa (0/3)');
    expect(s.routinesText, '0/0 tamam');
    expect(s.suggestText, isNot('Şu an önerecek bir şey yok'));
    expect(s.toMap()['todayItems'], isA<List<Object?>>());
    // Equal snapshots compare equal (no needless updates).
    expect(s, c.read(widgetSnapshotProvider));
    expect(s.hashCode, c.read(widgetSnapshotProvider).hashCode);
  });

  testWidgets('an empty day says so', (tester) async {
    final app = await TodayApp.open(tester);
    final c = app.app.container..listen(widgetSnapshotProvider, (_, _) {});
    await _settle(tester);
    final s = c.read(widgetSnapshotProvider);
    expect(s.todayItems, isEmpty);
    expect(s.emptyText, 'Bugün için iş yok');
    expect(s.paceText, 'Tempo hedefi yok');
    expect(s.suggestText, 'Şu an önerecek bir şey yok');
    expect(s.budgetFraction, 0);
  });

  test('the noop port does nothing', () async {
    await const NoopWidgetPort().update(
      const WidgetSnapshot(
        background: 0,
        foreground: 0,
        accent: 0,
        suggestTitle: '',
        suggestText: '',
        budgetTitle: '',
        budgetText: '',
        budgetFraction: 0,
        todayTitle: '',
        todayItems: [],
        paceTitle: '',
        paceText: '',
        routinesTitle: '',
        routinesText: '',
        emptyText: '',
      ),
    );
  });
}
