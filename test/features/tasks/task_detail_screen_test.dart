import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/tasks/domain/task.dart';

import '../projects/projects_support.dart';
import 'tasks_support.dart';

const _chips = [
  'Süre',
  'Not',
  'Alt adımlar',
  'Öncelik',
  'Son tarih',
  'Planlanan gün',
  'Etiket',
  'Enerji',
  'Bağlam',
  'Renk / emoji',
  'Bağlantı',
  'Ek',
  'Cihazlar',
  'Hedef',
];

/// Opens the page of the first task of a project holding "Kaynak tara".
Future<(TasksApp, Task)> _open(
  WidgetTester tester, {
  ProjectType type = ProjectType.sequential,
  Future<void> Function(SettingsStore store)? configure,
}) async {
  final app = await TasksApp.open(
    tester,
    titles: const ['Kaynak tara'],
    type: type,
    openPage: false,
    configure: configure,
  );
  final task = (await app.all()).single;
  unawaited(app.app.router.push<void>(taskPage(task)));
  await tester.pumpAndSettle();
  return (app, task);
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
}

Future<Task> _fresh(TasksApp app, Task task) async =>
    (await app.tasks.get(task.id))!;

/// The title field is the first text field of the page.
Finder get _titleField => find.byType(EditableText).first;

void main() {
  group('the page of a task (ROADMAP 1.2.4)', () {
    testWidgets('the done circle is centred on the title box (DNT-22)', (
      tester,
    ) async {
      await _open(tester);
      final circle = tester.getCenter(
        find.descendant(
          of: find.byKey(const Key('taskTitleRow')),
          matching: find.byType(AppCheck),
        ),
      );
      final box = tester.getCenter(
        find.descendant(
          of: find.byKey(const Key('taskTitleRow')),
          matching: find.byType(TextField),
        ),
      );
      expect(circle.dy, closeTo(box.dy, 0.5));
    });

    testWidgets('shows a title and the chips for every field', (tester) async {
      await _open(tester);
      expect(find.text('Görev'), findsOneWidget);
      expect(find.text('Başlık'), findsOneWidget);
      expect(find.text('Alan ekle'), findsOneWidget);
      for (final chip in _chips) {
        expect(find.text(chip), findsOneWidget, reason: chip);
      }
      // Nothing is filled in, so there are no cards.
      expect(find.byIcon(Icons.close), findsNothing);
      expect(bySpokenLabel('Süre alanını kaldır'), findsNothing);
    });

    testWidgets('a missing task says so', (tester) async {
      final app = await TasksApp.open(tester, openPage: false);
      unawaited(app.app.router.push<void>('/task/yok'));
      await tester.pumpAndSettle();
      expect(find.text('Bu görev artık yok'), findsOneWidget);
    });

    testWidgets('the title is saved when submitted', (tester) async {
      final (app, task) = await _open(tester);
      await tester.enterText(_titleField, '  Kaynakları tara ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _settle(tester);
      expect((await _fresh(app, task)).title, 'Kaynakları tara');
    });

    testWidgets('a blank title is refused and the old one stays', (
      tester,
    ) async {
      final (app, task) = await _open(tester);
      await tester.enterText(_titleField, '   ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _settle(tester);
      expect(find.text('Başlık boş olamaz'), findsOneWidget);
      expect((await _fresh(app, task)).title, 'Kaynak tara');
    });

    testWidgets('text typed is saved when the page is left', (tester) async {
      final (app, task) = await _open(tester);
      await tester.enterText(_titleField, 'Yeni ad');
      await tester.tap(bySpokenLabel('Geri'));
      await _settle(tester);
      expect((await _fresh(app, task)).title, 'Yeni ad');
    });

    testWidgets('the check completes the task, and un-ticks it', (
      tester,
    ) async {
      final (app, task) = await _open(tester);
      await tester.tap(bySpokenLabel('Tamamlandı olarak işaretle'));
      await _settle(tester);
      expect((await _fresh(app, task)).status, TaskStatus.done);
      expect(find.text('Görev tamamlandı'), findsOneWidget);
      await tester.tap(bySpokenLabel('Tamamlandı olarak işaretle'));
      await _settle(tester);
      expect((await _fresh(app, task)).status, TaskStatus.open);
      await app.letUndoExpire();
    });
  });

  group('fields', () {
    testWidgets('duration: pick, change and remove', (tester) async {
      final (app, task) = await _open(tester);
      await tester.tap(find.text('Süre'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('45 dk'));
      await _settle(tester);
      expect((await _fresh(app, task)).estimateMin, 45);
      // The chip is gone, the value shows as a card.
      expect(find.text('Süre'), findsOneWidget);
      expect(find.text('45 dk'), findsOneWidget);

      await tester.tap(find.text('45 dk'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Süreyi kaldır'));
      await _settle(tester);
      expect((await _fresh(app, task)).estimateMin, isNull);
      expect(find.text('Varsayılan'), findsNothing);

      // A dismissed sheet changes nothing.
      await tester.tap(find.text('Süre'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();
      expect((await _fresh(app, task)).estimateMin, isNull);
    });

    testWidgets('the card of a field can be cleared', (tester) async {
      final (app, task) = await _open(tester);
      await tester.tap(find.text('Süre'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15 dk'));
      await _settle(tester);
      await tester.tap(bySpokenLabel('Süre alanını kaldır'));
      await _settle(tester);
      expect((await _fresh(app, task)).estimateMin, isNull);
      expect(bySpokenLabel('Süre alanını kaldır'), findsNothing);
    });

    testWidgets('a link nobody can open is copied instead', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied =
                (call.arguments as Map<Object?, Object?>)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final (app, _) = await _open(tester);
      app.app.harness.opener.result = false;
      await tester.tap(find.text('Bağlantı'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(EditableText).at(1),
        'https://ornek.org/a',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('https://ornek.org/a').last);
      await tester.pumpAndSettle();
      expect(copied, 'https://ornek.org/a');
      expect(
        find.text('Tarayıcı bulunamadı, bağlantı kopyalandı'),
        findsOneWidget,
      );

      // A browser that throws is treated the same: copy, never crash.
      app.app.harness.opener
        ..result = true
        ..throwOnOpen = true;
      copied = null;
      await tester.tap(find.text('https://ornek.org/a').last);
      await tester.pumpAndSettle();
      expect(copied, 'https://ornek.org/a');
    });

    testWidgets('notes: typed, saved on leaving, links found and opened', (
      tester,
    ) async {
      final (app, task) = await _open(tester);
      await tester.tap(find.text('Not'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(EditableText).at(1),
        'Kaynak: www.ornek.org/liste.',
      );
      await tester.pumpAndSettle();
      expect(find.text('www.ornek.org/liste'), findsOneWidget);

      await tester.tap(find.text('www.ornek.org/liste'));
      await tester.pumpAndSettle();
      expect(app.app.harness.opener.openedUrls, [
        Uri.parse('https://www.ornek.org/liste'),
      ]);
      expect(
        find.text('Tarayıcı bulunamadı, bağlantı kopyalandı'),
        findsNothing,
      );

      await tester.tap(bySpokenLabel('Geri'));
      await _settle(tester);
      expect((await _fresh(app, task)).notes, 'Kaynak: www.ornek.org/liste.');
    });

    testWidgets('a note that exists shows without being added', (tester) async {
      final app = await TasksApp.open(
        tester,
        titles: const ['A'],
        openPage: false,
        mutate: (app, tasks) =>
            app.tasks.update(tasks.first.copyWith(notes: 'merhaba')),
      );
      final task = (await app.all()).single;
      unawaited(app.app.router.push<void>(taskPage(task)));
      await tester.pumpAndSettle();
      expect(find.text('merhaba'), findsOneWidget);
      // Only the empty fields are offered.
      expect(find.text('Not'), findsOneWidget);
      expect(find.text('Süre'), findsOneWidget);
    });

    testWidgets('priority: added at Orta, changed, cleared', (tester) async {
      final (app, task) = await _open(tester);
      await tester.tap(find.text('Öncelik'));
      await _settle(tester);
      expect((await _fresh(app, task)).priority, 2);
      expect(find.text('Yüksek'), findsOneWidget);
      await tester.tap(find.text('Yüksek'));
      await _settle(tester);
      expect((await _fresh(app, task)).priority, 1);
      await tester.tap(find.text('Düşük'));
      await _settle(tester);
      expect((await _fresh(app, task)).priority, 3);
      await tester.tap(bySpokenLabel('Öncelik alanını kaldır'));
      await _settle(tester);
      expect((await _fresh(app, task)).priority, isNull);
    });

    testWidgets('priority follows the chosen system', (tester) async {
      final (app, task) = await _open(
        tester,
        configure: (store) =>
            store.write(AppSettings.prioritySystem, 'eisenhower'),
      );
      await tester.tap(find.text('Öncelik'));
      await _settle(tester);
      expect(find.text('Acil + önemli'), findsOneWidget);
      expect(find.text('Önemli, acil değil'), findsOneWidget);
      expect(find.text('Acil, önemli değil'), findsOneWidget);
      await tester.tap(find.text('İkisi de değil'));
      await _settle(tester);
      expect((await _fresh(app, task)).priority, 4);
    });

    testWidgets('four levels show P1 to P4', (tester) async {
      await _open(
        tester,
        configure: (store) => store.write(AppSettings.prioritySystem, 'four'),
      );
      await tester.tap(find.text('Öncelik'));
      await _settle(tester);
      for (final p in ['P1', 'P2', 'P3', 'P4']) {
        expect(find.text(p), findsOneWidget);
      }
    });

    testWidgets('deadline and planned day: picked, shown, cleared', (
      tester,
    ) async {
      final (app, task) = await _open(tester);
      await tester.tap(find.text('Son tarih'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bugün'));
      await _settle(tester);
      expect((await _fresh(app, task)).deadline, LogicalDate(2026, 12, 1));
      expect(find.text('1 Aralık'), findsOneWidget);

      await tester.tap(find.text('Planlanan gün'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bugün'));
      await _settle(tester);
      expect((await _fresh(app, task)).plannedDate, LogicalDate(2026, 12, 1));

      await tester.tap(bySpokenLabel('Son tarih alanını kaldır'));
      await _settle(tester);
      expect((await _fresh(app, task)).deadline, isNull);
      await tester.tap(bySpokenLabel('Planlanan gün alanını kaldır'));
      await _settle(tester);
      expect((await _fresh(app, task)).plannedDate, isNull);
    });

    testWidgets('a picker that is dismissed sets nothing', (tester) async {
      final (app, task) = await _open(tester);
      await tester.tap(find.text('Son tarih'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();
      expect((await _fresh(app, task)).deadline, isNull);
    });

    testWidgets('sub-steps: add, tick, delete, clear', (tester) async {
      final (app, task) = await _open(tester);
      await tester.tap(find.text('Alt adımlar'));
      await tester.pumpAndSettle();
      Future<void> addStep(String title) async {
        await tester.enterText(find.byType(EditableText).at(1), title);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
      }

      await addStep('Kitapları listele');
      await addStep('Makaleleri indir');
      await addStep('   ');
      var steps = await app.checklist.getAll(task.id);
      expect(steps.map((s) => s.title), [
        'Kitapları listele',
        'Makaleleri indir',
      ]);

      await tester.tap(bySpokenLabel('Kitapları listele'));
      await _settle(tester);
      steps = await app.checklist.getAll(task.id);
      expect(steps.first.done, isTrue);

      await tester.tap(bySpokenLabel('Alt adımı sil').last);
      await _settle(tester);
      steps = await app.checklist.getAll(task.id);
      expect(steps.map((s) => s.title), ['Kitapları listele']);

      await tester.tap(bySpokenLabel('Alt adımlar alanını kaldır'));
      await _settle(tester);
      expect(await app.checklist.getAll(task.id), isEmpty);
    });

    testWidgets('sub-steps can be dragged into another order', (tester) async {
      final (app, task) = await _open(tester);
      await app.write(() async {
        await app.checklist.add(task.id, 'bir');
        await app.checklist.add(task.id, 'iki');
        await app.checklist.add(task.id, 'üç');
      });
      await tester.pumpAndSettle();
      await tester.drag(
        bySpokenLabel('Sürükleyerek sırala').first,
        const Offset(0, 110),
      );
      await _settle(tester);
      final steps = await app.checklist.getAll(task.id);
      expect(steps.map((s) => s.title).first, isNot('bir'));
      expect(steps, hasLength(3));
    });

    testWidgets('tags: create, toggle, remove', (tester) async {
      final (app, task) = await _open(tester);
      await tester.tap(find.text('Etiket'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).at(1), 'okul');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _settle(tester);
      final tags = await app.tags.getAll();
      expect(tags.map((t) => t.name), ['okul']);
      expect(await app.tags.getTagIds(task.id), {tags.single.id});

      // The tag chip toggles it off and on again.
      await tester.tap(find.text('okul'));
      await _settle(tester);
      expect(await app.tags.getTagIds(task.id), isEmpty);
      await tester.tap(find.text('okul'));
      await _settle(tester);
      expect(await app.tags.getTagIds(task.id), {tags.single.id});

      await tester.tap(bySpokenLabel('Etiket alanını kaldır'));
      await _settle(tester);
      expect(await app.tags.getTagIds(task.id), isEmpty);
    });

    testWidgets('energy and context', (tester) async {
      final (app, task) = await _open(tester);
      await tester.tap(find.text('Enerji'));
      await _settle(tester);
      await tester.tap(find.text('Yüksek'));
      await _settle(tester);
      expect((await _fresh(app, task)).energy, TaskEnergy.high);
      await tester.tap(bySpokenLabel('Enerji alanını kaldır'));
      await _settle(tester);
      expect((await _fresh(app, task)).energy, isNull);

      await tester.tap(find.text('Bağlam'));
      await _settle(tester);
      await tester.tap(find.text('Telefon'));
      await _settle(tester);
      await tester.tap(find.text('Ev'));
      await _settle(tester);
      expect((await _fresh(app, task)).contexts, {
        TaskContext.phone,
        TaskContext.home,
      });
      await tester.tap(find.text('Telefon'));
      await _settle(tester);
      expect((await _fresh(app, task)).contexts, {TaskContext.home});
      await tester.tap(bySpokenLabel('Bağlam alanını kaldır'));
      await _settle(tester);
      expect((await _fresh(app, task)).contextMask, isNull);
    });

    testWidgets('colour and emoji', (tester) async {
      final (app, task) = await _open(tester);
      await tester.tap(find.text('Renk / emoji'));
      await _settle(tester);
      await tester.tap(bySpokenLabel('Renk 3'));
      await _settle(tester);
      expect((await _fresh(app, task)).color, 2);
      await tester.enterText(find.byType(EditableText).at(1), '📚');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.tap(bySpokenLabel('Geri'));
      await _settle(tester);
      expect((await _fresh(app, task)).emoji, '📚');
    });

    testWidgets('link: typed and cleared', (tester) async {
      final (app, task) = await _open(tester);
      await tester.tap(find.text('Bağlantı'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(EditableText).at(1),
        'https://ornek.org/a',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.tap(bySpokenLabel('Geri'));
      await _settle(tester);
      expect((await _fresh(app, task)).url, 'https://ornek.org/a');
    });

    testWidgets('devices and "only this device"', (tester) async {
      final (app, task) = await _open(tester);
      await tester.tap(find.text('Cihazlar'));
      await _settle(tester);
      await tester.tap(find.text('Tablet'));
      await _settle(tester);
      expect((await _fresh(app, task)).visibleOn, 13);
      await tester.tap(bySpokenLabel('Sadece bu cihaz'));
      await _settle(tester);
      expect((await _fresh(app, task)).localOnly, isTrue);
      await tester.tap(find.text('Tablet'));
      await _settle(tester);
      expect((await _fresh(app, task)).visibleOn, 15);
      await tester.tap(bySpokenLabel('Cihazlar alanını kaldır'));
      await _settle(tester);
      final cleared = await _fresh(app, task);
      expect(cleared.localOnly, isFalse);
      expect(cleared.visibleOn, 15);
    });

    testWidgets('a pool item can be set to repeat (DNT-14)', (tester) async {
      final (app, task) = await _open(tester, type: ProjectType.pool);
      expect(find.text('Yapılınca havuzun sonuna git'), findsOneWidget);
      await tester.tap(bySpokenLabel('Yapılınca havuzun sonuna git'));
      await _settle(tester);
      expect((await _fresh(app, task)).repeatable, isTrue);
    });

    testWidgets('a task of an ordinary project has no repeat switch', (
      tester,
    ) async {
      await _open(tester);
      expect(find.text('Yapılınca havuzun sonuna git'), findsNothing);
    });
  });

  group('the menu', () {
    testWidgets('hold and resume', (tester) async {
      final (app, task) = await _open(tester);
      await tester.tap(bySpokenLabel('Görev menüsü'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beklemeye al'));
      await _settle(tester);
      expect((await _fresh(app, task)).status, TaskStatus.waiting);
      expect(find.text('Beklemede'), findsOneWidget);
      await tester.tap(bySpokenLabel('Görev menüsü'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Devam ettir'));
      await _settle(tester);
      expect((await _fresh(app, task)).status, TaskStatus.open);
    });

    testWidgets('postpone', (tester) async {
      final (app, task) = await _open(tester);
      await tester.tap(bySpokenLabel('Görev menüsü'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ertele…'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hafta sonu'));
      await _settle(tester);
      final saved = await _fresh(app, task);
      // 2026-12-01 is a Tuesday; the weekend starts on the 5th.
      expect(saved.plannedDate, LogicalDate(2026, 12, 5));
      expect(saved.postponeCount, 1);
      await app.letUndoExpire();
    });

    testWidgets('delete closes the page and "Geri al" brings it back', (
      tester,
    ) async {
      final (app, task) = await _open(tester);
      await tester.tap(bySpokenLabel('Görev menüsü'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sil'));
      await _settle(tester);
      expect(await app.tasks.get(task.id), isNull);
      expect(find.text('Başlık'), findsNothing);
      expect(find.text('Görev silindi'), findsOneWidget);
      await tester.tap(find.text('Geri al'));
      await _settle(tester);
      expect(await app.tasks.get(task.id), isNotNull);
    });
  });
}
