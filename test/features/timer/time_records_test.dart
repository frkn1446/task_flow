import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import '../projects/projects_support.dart';
import '../today/today_support.dart';

void main() {
  late String taskId;

  Future<TodayApp> open(WidgetTester tester, {bool withRecord = false}) =>
      TodayApp.open(
        tester,
        seed: (a) async {
          final task = await a.tasks.create(title: 'Taslak yaz');
          taskId = task.id;
          if (withRecord) {
            final repo = a.app.container.read(timerRepositoryProvider);
            final from = DateTime(2026, 12, 1, 9);
            await repo.addManual(
              targetType: TimerTargetType.task,
              targetId: task.id,
              startedAt: from,
              endedAt: from.add(const Duration(minutes: 45)),
              dayStartMinutes: 240,
            );
          }
        },
      );

  Future<void> openTask(TodayApp app, WidgetTester tester) async {
    app.app.router.go('/task/$taskId');
    await tester.pumpAndSettle();
    await unfold(tester, 'Gelişmiş');
  }

  group('time records of a task (ROADMAP 1.8.9)', () {
    testWidgets('no records: an empty note and the add button', (tester) async {
      final app = await open(tester);
      await openTask(app, tester);
      expect(find.text('Henüz süre kaydı yok'), findsOneWidget);
      expect(find.text('Süre ekle'), findsOneWidget);
    });

    testWidgets('a record shows its total, day, clock time and mark', (
      tester,
    ) async {
      final app = await open(tester, withRecord: true);
      await openTask(app, tester);
      expect(find.text('Toplam 45 dk'), findsOneWidget);
      expect(find.text('1.12 · 09:00 · 45 dk'), findsOneWidget);
      expect(find.text('elle'), findsOneWidget);
    });

    testWidgets('time is added by hand with a duration choice', (tester) async {
      final app = await open(tester);
      await openTask(app, tester);
      await tester.tap(find.text('Süre ekle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('25 dk').last);
      await tester.pumpAndSettle();
      expect(find.text('Toplam 25 dk'), findsOneWidget);
      expect(find.text('elle'), findsOneWidget);
    });

    testWidgets('a record can be changed or removed', (tester) async {
      final app = await open(tester, withRecord: true);
      await openTask(app, tester);
      await tester.tap(find.text('1.12 · 09:00 · 45 dk'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1 sa').last);
      await tester.pumpAndSettle();
      expect(find.text('Toplam 1 sa'), findsOneWidget);
      await tester.tap(find.text('1.12 · 09:00 · 1 sa'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Süreyi kaldır'));
      await tester.pumpAndSettle();
      expect(find.text('Henüz süre kaydı yok'), findsOneWidget);
    });
  });
}
