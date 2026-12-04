import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/calendar/data/reminder_repository.dart';
import 'package:task_flow/features/calendar/presentation/calendar_grid.dart';
import 'package:task_flow/features/calendar/presentation/calendar_providers.dart';
import 'package:task_flow/features/calendar/presentation/day_panel.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';

import '../../support/harness.dart';
import '../today/today_support.dart';

/// Tuesday 2026-12-01 is "today"; the project is due on the 5th.
Future<TodayApp> _open(
  WidgetTester tester, {
  Size size = const Size(400, 800),
}) => TodayApp.open(
  tester,
  location: '/calendar',
  size: size,
  seed: (a) async {
    final p = await a.app.repo.create(
      name: 'Kitap',
      deadline: testDay.addDays(4),
      targetUnit: 'sayfa',
      targetTotal: 30,
    );
    await a.tasks.create(
      title: 'Oku',
      projectId: p.id,
      estimateMin: 120,
      plannedDate: testDay.addDays(1),
    );
    await a.tasks.create(title: 'Düzelt', deadline: testDay.addDays(2));
  },
);

Finder _cell(int day) =>
    find.byKey(ValueKey('cal-cell-2026-12-${day.toString().padLeft(2, '0')}'));

/// Lets a write run in real time, then the screen catch up.
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 60)),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('reminders: add, order, remove, validate', () async {
    final h = AppHarness();
    final repo = ReminderRepository(
      h.db,
      h.clock,
      UuidV7Generator(h.clock),
      () async => 'd',
    );
    final late = await repo.add(date: testDay, title: ' Geç ', timeMin: 600);
    await repo.add(date: testDay, title: 'Erken', timeMin: 60);
    await repo.add(date: testDay, title: 'Gün boyu', taskId: 't');
    expect(late.title, 'Geç');
    final all = await repo.getAll();
    expect(all.map((r) => r.title), ['Gün boyu', 'Erken', 'Geç']);
    expect(all.first.taskId, 't');
    await repo.remove(late.id);
    expect((await repo.watchAll().first).length, 2);
    await expectLater(
      repo.add(date: testDay, title: '  '),
      throwsArgumentError,
    );
    await expectLater(
      repo.add(date: testDay, title: 'x', timeMin: 1440),
      throwsArgumentError,
    );
  });

  group('month (ROADMAP 2.4.1)', () {
    testWidgets('title, today, deadline dot and task flag', (tester) async {
      await _open(tester);
      expect(find.text('Aralık 2026'), findsOneWidget);
      expect(_cell(1), findsOneWidget);
      // The project dot sits in the cell of its deadline only.
      expect(
        find.descendant(
          of: _cell(5),
          matching: find.byWidgetPredicate(
            (w) => w.key.toString().contains('cal-deadline-'),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _cell(6),
          matching: find.byWidgetPredicate(
            (w) => w.key.toString().contains('cal-deadline-'),
          ),
        ),
        findsNothing,
      );
    });

    testWidgets('next and previous month', (tester) async {
      await _open(tester);
      await tester.tap(find.bySemanticsLabel('Sonraki'));
      await tester.pumpAndSettle();
      expect(find.text('Ocak 2027'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Önceki'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Önceki'));
      await tester.pumpAndSettle();
      expect(find.text('Kasım 2026'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppChip, 'Bugün'));
      await tester.pumpAndSettle();
      expect(find.text('Aralık 2026'), findsOneWidget);
    });

    testWidgets('the planned task fills the bar of its day', (tester) async {
      await _open(tester);
      // 120 min planned on the 2nd of 8 h default: ok; the 3rd is empty.
      expect(
        find.descendant(
          of: _cell(2),
          matching: find.byKey(const ValueKey('cal-fill-ok')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _cell(3),
          matching: find.byKey(const ValueKey('cal-fill-empty')),
        ),
        findsOneWidget,
      );
    });
  });

  group('selected day (ROADMAP 2.4.3)', () {
    testWidgets('deadline with days left and the daily quota', (tester) async {
      await _open(tester);
      await tester.tap(_cell(5));
      await tester.pumpAndSettle();
      expect(find.text('Kitap — 4 gün kaldı · günde 6 sayfa'), findsOneWidget);
    });

    testWidgets('task deadline, planned task and the empty day', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(_cell(3));
      await tester.pumpAndSettle();
      expect(find.text('Düzelt — 2 gün kaldı'), findsOneWidget);
      await tester.tap(_cell(2));
      await tester.pumpAndSettle();
      expect(find.text('Oku · 2 sa'), findsOneWidget);
      await tester.tap(_cell(4));
      await tester.pumpAndSettle();
      expect(find.text('Bu gün için bir şey yok'), findsOneWidget);
    });
  });

  group('actions (ROADMAP 2.4.4)', () {
    testWidgets('plan a task from the calendar and take it off', (
      tester,
    ) async {
      final app = await _open(tester);
      await tester.tap(_cell(4));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Görev planla'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Düzelt'));
      await _settle(tester);
      expect(find.text('PLANLANAN GÖREVLER'), findsOneWidget);
      final t = app.app.container
          .read(allTasksProvider)
          .value!
          .firstWhere((t) => t.title == 'Düzelt');
      expect(t.plannedDate, testDay.addDays(3));
      await tester.tap(find.text('Plandan çıkar'));
      await _settle(tester);
      expect(find.text('PLANLANAN GÖREVLER'), findsNothing);
    });

    testWidgets('add a reminder: mark on the cell and a line in the panel', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(_cell(4));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hatırlatma ekle'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).last, 'Doktor');
      await tester.tap(find.text('Saat'));
      await tester.pumpAndSettle();
      expect(find.text('09:00'), findsOneWidget);
      await tester.tap(find.text('+'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('30').last);
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      expect(find.text('10:30'), findsOneWidget);
      await tester.tap(find.text('Ekle'));
      await _settle(tester);
      expect(find.text('10:30 · Doktor'), findsOneWidget);
      expect(
        find.descendant(
          of: _cell(4),
          matching: find.byKey(const ValueKey('cal-reminder-mark')),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Sil'));
      await _settle(tester);
      expect(find.text('10:30 · Doktor'), findsNothing);
    });

    testWidgets('a blank reminder is not added', (tester) async {
      final app = await _open(tester);
      await tester.tap(find.text('Hatırlatma ekle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ekle'));
      await tester.pumpAndSettle();
      expect(
        await app.app.container.read(reminderRepositoryProvider).getAll(),
        isEmpty,
      );
    });

    testWidgets('long press locks the day; the panel says so', (tester) async {
      final app = await _open(tester);
      await tester.longPress(_cell(8));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tam gün'));
      await tester.pumpAndSettle();
      final locks = await app.app.container
          .read(lockedDayRepositoryProvider)
          .getAll();
      expect(locks.single.start, testDay.addDays(7));
      expect(locks.single.full, isTrue);
      expect(find.text('Tam gün'), findsOneWidget);
      // A second long press offers to take the lock off.
      await tester.longPress(_cell(8));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kilidi kaldır').last);
      await tester.pumpAndSettle();
      expect(
        await app.app.container.read(lockedDayRepositoryProvider).getAll(),
        isEmpty,
      );
    });

    testWidgets('a reduced day lowers the available time', (tester) async {
      final app = await _open(tester);
      await tester.tap(_cell(9));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Günü kilitle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2 sa'));
      await tester.pumpAndSettle();
      expect(
        (await app.app.container.read(lockedDayRepositoryProvider).getAll())
            .single
            .availableMin,
        120,
      );
      expect(find.text('Planlanan 0 dk / 2 sa'), findsOneWidget);
    });
  });

  group('week and tablet (ROADMAP 2.4.2, 2.4.5)', () {
    testWidgets('the week view lists the seven days', (tester) async {
      await _open(tester);
      await tester.tap(find.text('Hafta'));
      await tester.pumpAndSettle();
      expect(find.text('30 Kasım – 6 Aralık'), findsOneWidget);
      for (var d = 0; d < 7; d++) {
        final day = testDay.addDays(d - 1);
        expect(
          find.byKey(ValueKey('cal-week-${day.toIso()}')),
          findsOneWidget,
          reason: day.toIso(),
        );
      }
      await tester.tap(find.bySemanticsLabel('Sonraki'));
      await tester.pumpAndSettle();
      expect(find.text('7 Aralık – 13 Aralık'), findsOneWidget);
    });

    testWidgets('on a tablet the panel sits beside the grid', (tester) async {
      await _open(tester, size: const Size(900, 700));
      final grid = tester.getTopLeft(find.byType(MonthGrid)).dx;
      final panel = tester.getTopLeft(find.byType(DayPanel)).dx;
      expect(panel, greaterThan(grid + 300));
    });
  });
}
