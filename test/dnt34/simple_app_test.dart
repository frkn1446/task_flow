// Four tabs, a calm Bugün, one behaviour for every row and a short settings
// page (DNT-34 F1-F4).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/settings/presentation/setting_row.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import '../features/today/today_support.dart';

Future<void> _tab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(AppTabBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

double _y(WidgetTester tester, Finder finder) => tester.getTopLeft(finder).dy;

void main() {
  group('F1: four tabs', () {
    testWidgets('Bugün, Rutinler, Projeler and Diğer', (tester) async {
      final app = await TodayApp.open(tester);
      final bar = tester.widget<AppTabBar>(find.byType(AppTabBar));
      expect(bar.items.map((i) => i.label), [
        'Bugün',
        'Rutinler',
        'Projeler',
        'Diğer',
      ]);
      await _tab(tester, 'Rutinler');
      expect(app.topLocation, '/routines');
      await _tab(tester, 'Projeler');
      expect(app.topLocation, '/projects');
      await _tab(tester, 'Diğer');
      expect(app.topLocation, '/more');
    });

    testWidgets('Diğer lists seven pages; each opens and closes again', (
      tester,
    ) async {
      final app = await TodayApp.open(tester, location: '/more');
      const pages = {
        'Takvim': '/calendar',
        'Günü planla': '/plan',
        'Haftalık değerlendirme': '/weekly',
        'İstatistik': '/stats',
        'Ayarlar': '/settings',
        'Yedekleme': '/backup',
        'Çöp kutusu': '/trash',
      };
      expect(find.byType(LinkRow), findsNWidgets(pages.length));
      for (final MapEntry(key: label, value: path) in pages.entries) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(app.topLocation, path, reason: label);
        // The first glyph of a page leads back.
        await tester.tap(find.byType(AppIcon).first);
        await tester.pumpAndSettle();
        expect(app.topLocation, '/more', reason: label);
      }
    });

    testWidgets('an old link to a former tab still opens and can be closed', (
      tester,
    ) async {
      final app = await TodayApp.open(tester);
      for (final path in ['/calendar', '/stats', '/settings']) {
        app.app.router.go('taskflow:/$path');
        await tester.pumpAndSettle();
        expect(app.topLocation, path);
        await tester.tap(find.byType(AppIcon).first);
        await tester.pumpAndSettle();
        expect(app.topLocation, '/today');
      }
    });

    testWidgets('Gelen kutusu is the first line of Projeler', (tester) async {
      final app = await TodayApp.open(
        tester,
        location: '/projects',
        seed: (a) async {
          await a.project('Tez');
          await a.tasks.create(title: 'Kutudaki');
        },
      );
      final inbox = find.byKey(const ValueKey('inbox-row'));
      expect(_y(tester, inbox), lessThan(_y(tester, find.text('Tez'))));
      await tester.tap(inbox);
      await tester.pumpAndSettle();
      expect(app.topLocation, '/inbox');
      expect(find.text('Kutudaki'), findsOneWidget);
    });

    testWidgets('the workout template is behind the menu of Rutinler', (
      tester,
    ) async {
      await TodayApp.open(tester, location: '/routines');
      await tester.tap(find.byKey(const ValueKey('routines-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Şablondan ekle'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Spor'), findsWidgets);
    });

    testWidgets('+ on Rutinler starts with Tekrarla', (tester) async {
      await TodayApp.open(tester, location: '/routines');
      await tester.tap(find.byType(AddFab));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('day:1')), findsOneWidget);
    });
  });

  group('F2: Bugün', () {
    Future<TodayApp> open(WidgetTester tester) => TodayApp.open(
      tester,
      size: const Size(400, 1200),
      seed: (a) async {
        await a.routines.create(
          title: 'Su iç',
          kind: RoutineKind.single,
          startDate: testDay,
          estimateMin: 10,
        );
        final p = await a.project('Tez');
        await a.tasks.create(title: 'Birinci', projectId: p.id);
        await a.tasks.create(title: 'İkinci', projectId: p.id);
        await a.tasks.create(title: 'Fatura', plannedDate: testDay);
        final done = await a.tasks.create(title: 'Bitti', plannedDate: testDay);
        await a.tasks.complete(done.id);
      },
    );

    testWidgets('shows only its sections, in order', (tester) async {
      await open(tester);
      final order = [
        find.textContaining('Aralık').first,
        find.text('Şimdi ne yapsam?'),
        find.byKey(const ValueKey('budget-line')),
        find.text('Su iç'),
        find.text('Fatura'),
        find.text('Birinci'),
        find.byKey(const ValueKey('today-closed')),
      ];
      final ys = [for (final f in order) _y(tester, f)];
      expect(ys, [...ys]..sort());
      // Only the next task of a project, no faded ones; the closed ones are
      // folded; no view chips.
      for (final gone in [
        'İkinci',
        'Bitti',
        'Liste',
        'Zaman çizelgesi',
        'Günü planla',
      ]) {
        expect(find.text(gone), findsNothing, reason: gone);
      }
    });

    testWidgets('the timeline is behind the menu', (tester) async {
      final app = await open(tester);
      await tester.tap(find.byKey(const ValueKey('today-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zaman çizelgesi'));
      await tester.pumpAndSettle();
      expect(app.topLocation, '/timeline');
      expect(find.byKey(const ValueKey('today-timeline')), findsOneWidget);
      await tester.tap(find.byType(AppIcon).first);
      await tester.pumpAndSettle();
      expect(app.topLocation, '/today');
    });
  });

  group('F3: rows', () {
    testWidgets('a task and a routine behave the same', (tester) async {
      final app = await TodayApp.open(
        tester,
        size: const Size(400, 1000),
        seed: (a) async {
          await a.tasks.create(
            title: 'Fatura',
            plannedDate: testDay,
            estimateMin: 10,
          );
          await a.routines.create(
            title: 'Su iç',
            kind: RoutineKind.single,
            startDate: testDay,
            estimateMin: 10,
          );
        },
      );
      for (final (title, put) in [
        ('Fatura', 'Ertele'),
        ('Su iç', 'Bugün atla'),
      ]) {
        // A tap edits.
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
        expect(find.text('Düzenle'), findsOneWidget, reason: title);
        await tester.tap(find.byType(AppIcon).first);
        await tester.pumpAndSettle();
        expect(app.topLocation, '/today');

        // The long press offers the same three things.
        await tester.longPress(find.text(title));
        await tester.pumpAndSettle();
        final rows = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Text),
        );
        final texts = [
          for (final e in rows.evaluate()) (e.widget as Text).data!,
        ];
        expect(texts.first, title);
        expect(texts.skip(1).toList(), ['Baştan', put, 'Sil'], reason: title);
        await tester.tapAt(const Offset(200, 20));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('Atla is offered when the project has a next task', (
      tester,
    ) async {
      final app = await TodayApp.open(
        tester,
        size: const Size(400, 1000),
        seed: (a) async {
          final p = await a.project('Tez');
          await a.tasks.create(title: 'Birinci', projectId: p.id);
          await a.tasks.create(title: 'İkinci', projectId: p.id);
        },
      );
      expect(find.text('Birinci'), findsOneWidget);
      await tester.longPress(find.text('Birinci'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Atla'));
      await tester.pumpAndSettle();
      expect(find.text('Birinci'), findsNothing);
      expect(find.text('İkinci'), findsOneWidget);
      expect(app.topLocation, '/today');
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('Baştan of a task drops the open session', (tester) async {
      late String id;
      final app = await TodayApp.open(
        tester,
        size: const Size(400, 1000),
        seed: (a) async {
          id = (await a.tasks.create(title: 'Fatura', plannedDate: testDay)).id;
          await a.app.container
              .read(workServiceProvider)
              .start(TimerTargetType.task, id);
          a.app.harness.clock.advance(const Duration(minutes: 12));
        },
      );
      final work = app.app.container.read(workServiceProvider);
      await tester.longPress(find.byKey(ValueKey('today:$id')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Baştan').last);
      await tester.pumpAndSettle();
      final open = await app.app.run(
        () => work.timer.repository.openFor(TimerTargetType.task, id),
      );
      expect(
        elapsedMs(
          open!.session,
          app.app.harness.clock.now().millisecondsSinceEpoch,
        ),
        0,
      );
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('F4: settings', () {
    testWidgets('at most twelve lines, the rest under Gelişmiş', (
      tester,
    ) async {
      final app = await TodayApp.open(
        tester,
        location: '/settings',
        size: const Size(400, 2400),
      );
      final main = tester
          .widgetList<SettingRow>(find.byType(SettingRow))
          .map((r) => r.def.key)
          .toSet();
      final links = find.byType(LinkRow).evaluate().length;
      // One more line may appear: the notification permission.
      expect(main.length + links + 1, lessThanOrEqualTo(12));

      await tester.tap(find.text('Gelişmiş'));
      await tester.pumpAndSettle();
      expect(app.topLocation, '/settings/advanced');
      final rest = <String>{};
      for (var i = 0; i < 12; i++) {
        rest.addAll(
          tester
              .widgetList<SettingRow>(find.byType(SettingRow))
              .map((r) => r.def.key),
        );
        await tester.drag(find.byType(ListView).last, const Offset(0, -1500));
        await tester.pumpAndSettle();
      }
      expect(main.intersection(rest), isEmpty);
      expect({...main, ...rest}, {for (final d in AppSettings.all) d.key});
    });

    test('gamification is off until it is chosen', () {
      expect(AppSettings.gamificationLevel.defaultValue, 'off');
      expect(AppSettings.confetti.defaultValue, isFalse);
    });
  });
}
