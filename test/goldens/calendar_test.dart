import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/features/calendar/data/reminder_repository.dart';
import 'package:task_flow/features/locked_days/data/locked_day_repository.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';

import '../support/golden.dart';
import '../support/screens_harness.dart';

/// Golden images of the Takvim tab (ROADMAP 2.4.6): Sade light and dark,
/// Akış light, and Sade on a tablet.
void main() {
  Future<void> seed(AppDatabase db, Clock clock) async {
    final ids = UuidV7Generator(clock);
    Future<String> device() async => 'device-1';
    final today = LogicalDate(2026, 12, 1);
    final tasks = TaskRepository(db, clock, ids, device);
    await tasks.create(
      title: 'Raporu yaz',
      plannedDate: today.addDays(1),
      estimateMin: 300,
    );
    await tasks.create(title: 'Vergi', deadline: today.addDays(11));
    await tasks.create(
      title: 'Sunum',
      plannedDate: today.addDays(2),
      estimateMin: 700,
    );
    await LockedDayRepository(db, clock, ids, device).add(
      start: today.addDays(8),
      end: today.addDays(9),
      full: true,
      today: today,
    );
    await LockedDayRepository(db, clock, ids, device).add(
      start: today.addDays(14),
      end: today.addDays(14),
      full: false,
      availableMin: 120,
      today: today,
    );
    await ReminderRepository(
      db,
      clock,
      ids,
      device,
    ).add(date: today.addDays(2), title: 'Ara', timeMin: 600);
  }

  Future<void> check(
    WidgetTester tester,
    String name, {
    required String theme,
    required bool dark,
    Size cell = const Size(400, 900),
  }) async {
    enableBlurredShadows();
    await pumpScreens(
      tester,
      theme: theme,
      specs: [ScreenSpec(dark: dark, location: (_) => '/calendar')],
      columns: 1,
      cellSize: cell,
      extraSeed: seed,
    );
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(screensKey),
      matchesGoldenFile('calendar/${name}_${dark ? 'dark' : 'light'}.png'),
    );
  }

  group('Takvim', () {
    for (final id in AppThemeId.values) {
      for (final dark in [false, true]) {
        testWidgets('${id.name} ${dark ? 'dark' : 'light'}', (tester) async {
          await check(
            tester,
            'calendar_${id.name}',
            theme: id.name,
            dark: dark,
          );
        });
      }
    }
    testWidgets('sade tablet light', (tester) async {
      await check(
        tester,
        'calendar_sade_tablet',
        theme: 'sade',
        dark: false,
        cell: const Size(900, 700),
      );
    });
  });
}
