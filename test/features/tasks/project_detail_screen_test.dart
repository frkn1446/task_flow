import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/tasks/domain/task.dart';

import '../projects/projects_support.dart';
import 'tasks_support.dart';

const five = ['Bir', 'İki', 'Üç', 'Dört', 'Beş'];

void main() {
  group('sequential view (ROADMAP 1.2.3)', () {
    testWidgets('the active task, three faded ones and +N', (tester) async {
      await TasksApp.open(tester, titles: five);
      // Bir is active (it has a check), İki–Dört are faded, Beş is "+1".
      expect(bySpokenLabel('Bir'), findsOneWidget);
      for (final faded in ['İki', 'Üç', 'Dört']) {
        expect(find.text(faded), findsOneWidget);
        expect(bySpokenLabel(faded), findsNothing);
      }
      expect(find.text('Beş'), findsNothing);
      expect(find.text('+1 daha'), findsOneWidget);
      expect(find.textContaining('tamamlandı'), findsNothing);
      expect(find.text('Yeni görev'), findsOneWidget);
    });

    testWidgets('an empty project says so', (tester) async {
      await TasksApp.open(tester, titles: const []);
      expect(find.text('Henüz görev yok'), findsOneWidget);
    });

    testWidgets('the header shows progress and time left', (tester) async {
      final app = await TasksApp.open(tester);
      expect(find.textContaining('0/3 görev · 1 sa 15 dk kalan'), findsWidgets);
      await app.tapCheck('Kaynak tara');
      expect(find.textContaining('1/3 görev · 50 dk kalan'), findsWidgets);
      await app.letUndoExpire();
    });

    testWidgets('a free project makes every open task active', (tester) async {
      await TasksApp.open(tester, titles: five, type: ProjectType.parallel);
      for (final title in five) {
        expect(bySpokenLabel(title), findsOneWidget);
      }
      expect(find.textContaining('daha'), findsNothing);
    });

    testWidgets('"compact" shows only the active task and +N', (tester) async {
      await TasksApp.open(
        tester,
        titles: five,
        configure: (store) => store.write(AppSettings.upcomingMode, 'compact'),
      );
      expect(bySpokenLabel('Bir'), findsOneWidget);
      expect(find.text('İki'), findsNothing);
      expect(find.text('+4 daha'), findsOneWidget);
    });

    testWidgets('"all" fades every later task and has no +N', (tester) async {
      await TasksApp.open(
        tester,
        titles: five,
        configure: (store) => store.write(AppSettings.upcomingMode, 'all'),
      );
      expect(find.text('Beş'), findsOneWidget);
      expect(find.textContaining('daha'), findsNothing);
    });

    testWidgets('the number of faded tasks follows the setting', (
      tester,
    ) async {
      await TasksApp.open(
        tester,
        titles: five,
        configure: (store) => store.write(AppSettings.dimmedCount, 1),
      );
      expect(find.text('İki'), findsOneWidget);
      expect(find.text('Üç'), findsNothing);
      expect(find.text('+3 daha'), findsOneWidget);
    });

    testWidgets('a task can be added from the page', (tester) async {
      final app = await TasksApp.open(tester, titles: const ['Bir']);
      await tester.enterText(find.byType(EditableText).last, '  Yeni iş ');
      await tester.tap(find.text('Ekle'));
      await tester.pumpAndSettle();
      expect(await app.titles(), ['Bir', 'Yeni iş']);
      expect(find.text('Yeni iş'), findsOneWidget);

      // Enter on the keyboard adds too; a blank line adds nothing.
      await tester.enterText(find.byType(EditableText).last, 'Üçüncü');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).last, '   ');
      await tester.tap(find.text('Ekle'));
      await tester.pumpAndSettle();
      expect(await app.titles(), ['Bir', 'Yeni iş', 'Üçüncü']);
    });

    testWidgets('a missing project shows a message', (tester) async {
      final app = await TasksApp.open(tester, openPage: false);
      app.app.router.go('/projects/yok');
      await tester.pumpAndSettle();
      expect(find.text('Bu proje artık yok'), findsOneWidget);
    });
  });

  group('finishing a task (DECISIONS D3, ROADMAP 1.2.5)', () {
    testWidgets('it slides out, the next one moves up with a tint', (
      tester,
    ) async {
      final app = await TasksApp.open(tester, titles: five);
      expect(find.byType(TweenAnimationBuilder<Color?>), findsNothing);

      await tester.tap(bySpokenLabel('Bir'));
      await tester.pump();
      // The preview: still there, shown as done, before the write.
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Bir'), findsOneWidget);
      expect(
        (await app.byTitle('Bir')).status,
        TaskStatus.open,
        reason: 'nothing is written during the preview',
      );

      await tester.pump(const Duration(milliseconds: 200));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect((await app.byTitle('Bir')).status, TaskStatus.done);
      expect(find.text('Bir'), findsNothing);
      expect(find.text('1 tamamlandı'), findsOneWidget);
      // İki is the active task now and Beş came out of the "+N".
      expect(bySpokenLabel('İki'), findsOneWidget);
      expect(find.text('Beş'), findsOneWidget);
      expect(find.textContaining('daha'), findsNothing);
      expect(find.text('Görev tamamlandı'), findsOneWidget);
      await app.letUndoExpire();
    });

    testWidgets('"Geri al" brings the order back exactly', (tester) async {
      final app = await TasksApp.open(tester, titles: five);
      final before = await app.all();
      await app.tapCheck('Bir');
      await tester.tap(find.text('Geri al'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      final after = await app.all();
      expect([for (final t in after) t.id], [for (final t in before) t.id]);
      expect(after.first.status, TaskStatus.open);
      expect(after.first.doneAt, isNull);
      expect(bySpokenLabel('Bir'), findsOneWidget);
      expect(find.text('+1 daha'), findsOneWidget);
      expect(find.textContaining('tamamlandı'), findsNothing);
    });

    testWidgets('finished tasks fold into a row and can be un-ticked', (
      tester,
    ) async {
      final app = await TasksApp.open(tester, titles: five);
      await app.tapCheck('Bir');
      await app.letUndoExpire();
      expect(find.text('Bir'), findsNothing);

      await tester.tap(find.text('1 tamamlandı'));
      await tester.pumpAndSettle();
      expect(find.text('Bir'), findsOneWidget);

      await tester.tap(bySpokenLabel('Bir'));
      await tester.pumpAndSettle();
      expect((await app.byTitle('Bir')).status, TaskStatus.open);
      expect(find.textContaining('tamamlandı'), findsNothing);
      expect(bySpokenLabel('Bir'), findsOneWidget);
    });

    testWidgets('the phone buzzes unless vibration is switched off', (
      tester,
    ) async {
      var buzzes = 0;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') buzzes++;
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final app = await TasksApp.open(tester, titles: five);
      await app.tapCheck('Bir');
      expect(buzzes, 1);
      await app.letUndoExpire();

      await app.app.run(
        () => app.container
            .read(settingsStoreProvider)
            .write(AppSettings.haptics, false),
      );
      await app.tapCheck('İki');
      expect(buzzes, 1);
      await app.letUndoExpire();
    });

    testWidgets('pool items that repeat go to the end instead of leaving', (
      tester,
    ) async {
      final app = await TasksApp.open(
        tester,
        titles: const ['A', 'B', 'C'],
        type: ProjectType.pool,
        mutate: (app, tasks) =>
            app.tasks.update(tasks.first.copyWith(repeatable: true)),
      );
      await app.tapCheck('A');
      expect(await app.titles(), ['B', 'C', 'A']);
      expect((await app.byTitle('A')).status, TaskStatus.open);
      expect(find.text('1 tamamlandı'), findsNothing);
      await app.letUndoExpire();
    });
  });

  group('row actions (ROADMAP 1.2.7)', () {
    testWidgets('skip moves the active task behind the next one', (
      tester,
    ) async {
      final app = await TasksApp.open(tester, titles: five);
      await app.openActions('Bir');
      await tester.tap(find.text('Atla'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(await app.titles(), ['İki', 'Bir', 'Üç', 'Dört', 'Beş']);
      expect(bySpokenLabel('İki'), findsOneWidget);
      expect(bySpokenLabel('Bir'), findsNothing);
      expect(find.text('Görev atlandı'), findsOneWidget);

      await tester.tap(find.text('Geri al'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(await app.titles(), five);
    });

    testWidgets('only the active task of a sequential project can skip', (
      tester,
    ) async {
      final app = await TasksApp.open(tester, titles: five);
      await app.openActions('Üç');
      expect(find.text('Ayrıntıyı aç'), findsOneWidget);
      expect(find.text('Atla'), findsNothing);
    });

    testWidgets('a free project has nothing to skip', (tester) async {
      final app = await TasksApp.open(
        tester,
        titles: five,
        type: ProjectType.parallel,
      );
      await app.openActions('Bir');
      expect(find.text('Atla'), findsNothing);
    });

    testWidgets('hold puts a task aside and resume brings it back', (
      tester,
    ) async {
      final app = await TasksApp.open(tester, titles: five);
      await app.openActions('İki');
      await tester.tap(find.text('Beklemeye al'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect((await app.byTitle('İki')).status, TaskStatus.waiting);
      expect(sectionHeader('Beklemede'), findsWidgets);
      expect(bySpokenLabel('İki'), findsOneWidget);
      // Bir stays active; the faded ones close up behind it.
      expect(bySpokenLabel('Bir'), findsOneWidget);
      expect(find.text('Beş'), findsOneWidget);

      await app.openActions('İki');
      expect(find.text('Beklemeye al'), findsNothing);
      await tester.tap(find.text('Devam ettir'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect((await app.byTitle('İki')).status, TaskStatus.open);
      expect(await app.titles(), five);
    });

    testWidgets('delete goes to the trash with "Geri al"', (tester) async {
      final app = await TasksApp.open(tester, titles: five);
      await app.openActions('Üç');
      await tester.tap(find.text('Sil'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(await app.titles(), ['Bir', 'İki', 'Dört', 'Beş']);
      expect(find.text('Görev silindi'), findsOneWidget);

      await tester.tap(find.text('Geri al'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(await app.titles(), five);
    });

    testWidgets('postpone from the sheet plans the day and counts it', (
      tester,
    ) async {
      final app = await TasksApp.open(tester, titles: five);
      await app.openActions('Bir');
      await tester.tap(find.text('Ertele…'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yarın'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      final bir = await app.byTitle('Bir');
      expect(bir.plannedDate, LogicalDate(2026, 12, 2));
      expect(bir.postponeCount, 1);
      expect(find.text('Ertelendi: 2 Aralık'), findsOneWidget);
      await app.letUndoExpire();
    });
  });

  group('swiping (DECISIONS D8, ROADMAP 1.2.6)', () {
    testWidgets('right completes by default', (tester) async {
      final app = await TasksApp.open(tester, titles: five);
      await tester.fling(find.text('Bir'), const Offset(300, 0), 1000);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect((await app.byTitle('Bir')).status, TaskStatus.done);
      await app.letUndoExpire();
    });

    testWidgets('left opens the postpone menu; the count goes up', (
      tester,
    ) async {
      final app = await TasksApp.open(tester, titles: five);
      await tester.fling(find.text('Bir'), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('Ne zamana ertelensin?'), findsOneWidget);
      await tester.tap(find.text('Haftaya (Pazartesi)'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      final bir = await app.byTitle('Bir');
      // 2026-12-01 is a Tuesday; the next Monday is the 7th.
      expect(bir.plannedDate, LogicalDate(2026, 12, 7));
      expect(bir.postponeCount, 1);
      // The row stays in its place: postponing is not moving.
      expect(await app.titles(), five);
      await app.letUndoExpire();
    });

    testWidgets('the directions can be swapped or switched off', (
      tester,
    ) async {
      final app = await TasksApp.open(
        tester,
        titles: five,
        configure: (store) async {
          await store.write(AppSettings.swipeRight, 'postpone');
          await store.write(AppSettings.swipeLeft, 'none');
        },
      );
      // Left does nothing now.
      await tester.fling(find.text('Bir'), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('Ne zamana ertelensin?'), findsNothing);
      expect((await app.byTitle('Bir')).status, TaskStatus.open);
      // Right postpones now.
      await tester.fling(find.text('Bir'), const Offset(300, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('Ne zamana ertelensin?'), findsOneWidget);
    });

    testWidgets('with both directions off there is nothing to swipe', (
      tester,
    ) async {
      final app = await TasksApp.open(
        tester,
        titles: five,
        configure: (store) async {
          await store.write(AppSettings.swipeRight, 'none');
          await store.write(AppSettings.swipeLeft, 'none');
        },
      );
      await tester.fling(find.text('Bir'), const Offset(300, 0), 1000);
      await tester.pumpAndSettle();
      expect((await app.byTitle('Bir')).status, TaskStatus.open);
    });
  });

  group('folding and the edit mode (DECISIONS D6, D7, ROADMAP 1.2.8)', () {
    testWidgets('tapping the header folds the list and remembers it', (
      tester,
    ) async {
      final app = await TasksApp.open(tester, titles: five);
      await tester.tap(find.textContaining('Tez').first);
      await tester.pumpAndSettle();
      expect(find.text('Bir'), findsNothing);
      expect(find.text('Yeni görev'), findsNothing);

      // Leave and come back: still folded.
      app.app.router.go('/projects');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tez').first);
      await tester.pumpAndSettle();
      expect(find.text('Bir'), findsNothing);

      await tester.tap(find.textContaining('Tez').first);
      await tester.pumpAndSettle();
      expect(find.text('Bir'), findsOneWidget);
    });

    testWidgets('pressing and holding the header starts the edit mode', (
      tester,
    ) async {
      await TasksApp.open(tester, titles: five);
      await tester.longPress(find.textContaining('Tez').first);
      await tester.pumpAndSettle();
      expect(find.text('Bitti'), findsOneWidget);
      // Every open task shows with a handle; dragging is only possible here.
      expect(bySpokenLabel('Sürükleyerek sırala'), findsNWidgets(5));
      await tester.tap(find.text('Bitti'));
      await tester.pumpAndSettle();
      expect(find.text('Bitti'), findsNothing);
      expect(bySpokenLabel('Sürükleyerek sırala'), findsNothing);
    });

    testWidgets('dragging a handle reorders and the order is kept', (
      tester,
    ) async {
      final app = await TasksApp.open(tester, titles: five);
      await tester.longPress(find.textContaining('Tez').first);
      await tester.pumpAndSettle();
      final handle = bySpokenLabel('Sürükleyerek sırala').first;
      await tester.drag(handle, const Offset(0, 130));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect((await app.titles()).first, isNot('Bir'));
      expect(await app.titles(), contains('Bir'));
      expect((await app.titles()).toSet(), five.toSet());
    });

    testWidgets('select, set a duration for all, delete with undo', (
      tester,
    ) async {
      final app = await TasksApp.open(tester, titles: five);
      await tester.longPress(find.textContaining('Tez').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('seçili'), findsNothing);

      await tester.tap(bySpokenLabel('Bir'));
      await tester.tap(bySpokenLabel('İki'));
      await tester.pumpAndSettle();
      expect(find.text('2 seçili'), findsOneWidget);

      await tester.tap(find.text('Süre'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15 dk'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      final tasks = await app.all();
      expect(tasks.map((t) => t.estimateMin), [15, 15, null, null, null]);
      expect(find.textContaining('seçili'), findsNothing);

      await tester.tap(bySpokenLabel('Üç'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sil'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(await app.titles(), ['Bir', 'İki', 'Dört', 'Beş']);
      expect(find.text('Görev silindi'), findsOneWidget);
      await tester.tap(find.text('Geri al'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(await app.titles(), five);
    });

    testWidgets('a task can be unselected again', (tester) async {
      await TasksApp.open(tester, titles: five);
      await tester.longPress(find.textContaining('Tez').first);
      await tester.pumpAndSettle();
      await tester.tap(bySpokenLabel('Bir'));
      await tester.pumpAndSettle();
      expect(find.text('1 seçili'), findsOneWidget);
      await tester.tap(bySpokenLabel('Bir'));
      await tester.pumpAndSettle();
      expect(find.textContaining('seçili'), findsNothing);
    });

    testWidgets('the edit mode of an empty project says so', (tester) async {
      await TasksApp.open(tester, titles: const []);
      await tester.longPress(find.textContaining('Tez').first);
      await tester.pumpAndSettle();
      expect(find.text('Henüz görev yok'), findsOneWidget);
    });
  });

  group('tapping a row (DECISIONS D9, ROADMAP 1.2.9)', () {
    testWidgets('opens the task page by default', (tester) async {
      await TasksApp.open(tester, titles: five);
      await tester.tap(find.text('Bir'));
      await tester.pumpAndSettle();
      expect(find.text('Başlık'), findsOneWidget);
    });

    testWidgets('the setting makes a tap start the timer (placeholder)', (
      tester,
    ) async {
      await TasksApp.open(
        tester,
        titles: five,
        configure: (store) => store.write(AppSettings.rowTap, 'start'),
      );
      await tester.tap(find.text('Bir'));
      await tester.pumpAndSettle();
      expect(find.text('Başlık'), findsNothing);
      expect(find.text('Zamanlayıcı yakında bağlanacak'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('the play button is there on the active task only', (
      tester,
    ) async {
      await TasksApp.open(tester, titles: five);
      expect(bySpokenLabel('Başlat'), findsOneWidget);
      await tester.tap(bySpokenLabel('Başlat'));
      await tester.pumpAndSettle();
      expect(find.text('Zamanlayıcı yakında bağlanacak'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('the Projeler tab shows the numbers (ROADMAP 1.2.3)', () {
    testWidgets('progress and time left appear on the card', (tester) async {
      final app = await TasksApp.open(tester);
      app.app.router.go('/projects');
      await tester.pumpAndSettle();
      expect(find.textContaining('0/3 görev · 1 sa 15 dk kalan'), findsWidgets);
    });
  });
}
