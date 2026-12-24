import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/detail/task_field_cards.dart';

import '../projects/projects_support.dart';
import 'tasks_support.dart';

const _chips = [
  'Öncelik',
  'Son tarih',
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
  bool advanced = true,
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
  if (advanced) await _tap(tester, find.text('Gelişmiş'));
  return (app, task);
}

/// Scrolls to [finder] and taps it.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _field(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(EditableText),
);

Future<void> _settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
}

Future<Task> _fresh(TasksApp app, Task task) async =>
    (await app.tasks.get(task.id))!;

/// The title field is the first text field of the page.
Finder get _titleField => find.byType(EditableText).first;

void main() {
  group('the page of a task (ROADMAP 1.2.4)', () {
    testWidgets('is the add form filled in, the rest under Gelişmiş', (
      tester,
    ) async {
      await _open(tester, advanced: false);
      expect(find.text('Düzenle'), findsOneWidget);
      expect(find.text('Kaynak tara'), findsOneWidget);
      expect(find.text('Ne zaman'), findsOneWidget);
      expect(find.text('Süre'), findsOneWidget);
      expect(find.text('Alan ekle'), findsNothing);
      await _tap(tester, find.text('Gelişmiş'));
      for (final chip in _chips) {
        expect(find.text(chip), findsOneWidget, reason: chip);
      }
    });

    testWidgets('a filled advanced field shows in one line', (tester) async {
      final app = await TasksApp.open(
        tester,
        titles: const ['A'],
        openPage: false,
        mutate: (app, tasks) => app.tasks.update(
          tasks.first.copyWith(
            priority: 1,
            deadline: LogicalDate(2026, 12, 5),
            notes: 'merhaba',
          ),
        ),
      );
      unawaited(app.app.router.push<void>(taskPage((await app.all()).single)));
      await tester.pumpAndSettle();
      expect(find.text('Öncelik · Son tarih 5 Aralık'), findsOneWidget);
      expect(find.text('Tez · Not'), findsOneWidget);
      expect(find.text('merhaba'), findsNothing);
      await _tap(tester, find.text('Gelişmiş'));
      expect(find.text('Öncelik · Son tarih 5 Aralık'), findsNothing);
      expect(find.text('5 Aralık'), findsOneWidget);
    });

    testWidgets('a missing task says so', (tester) async {
      final app = await TasksApp.open(tester, openPage: false);
      unawaited(app.app.router.push<void>('/task/yok'));
      await tester.pumpAndSettle();
      expect(find.text('Bu görev artık yok'), findsOneWidget);
    });

    testWidgets('Kaydet saves and closes', (tester) async {
      final (app, task) = await _open(tester, advanced: false);
      await tester.enterText(_titleField, '  Kaynakları tara ');
      await _tap(tester, find.text('25 dk'));
      await _tap(tester, find.text('Bugün'));
      await _tap(tester, find.byKey(const ValueKey('job-save')));
      expect(find.text('Düzenle'), findsNothing);
      final saved = await _fresh(app, task);
      expect(saved.title, 'Kaynakları tara');
      expect(saved.estimateMin, 25);
      expect(saved.plannedDate, LogicalDate(2026, 12, 1));
      expect(saved.projectId, task.projectId);
    });

    testWidgets('a blank name is refused; leaving keeps the old one', (
      tester,
    ) async {
      final (app, task) = await _open(tester, advanced: false);
      await tester.enterText(_titleField, '   ');
      await _tap(tester, find.byKey(const ValueKey('job-save')));
      expect(find.text('Bir ad yaz'), findsOneWidget);
      await _tap(tester, find.text('10 dk'));
      await _tap(tester, bySpokenLabel('Geri'));
      final saved = await _fresh(app, task);
      expect(saved.title, 'Kaynak tara');
      expect(saved.estimateMin, 10);
    });

    testWidgets('hour, steps and note under Ayrıntılar', (tester) async {
      final (app, task) = await _open(tester, advanced: false);
      await _tap(tester, find.text('Bugün'));
      await _tap(tester, find.text('Ayrıntılar'));
      await tester.enterText(_field('job-time'), '9.15');
      await tester.enterText(_field('job-steps'), 'bir\niki');
      await tester.enterText(_field('job-note'), 'not');
      await _tap(tester, find.byKey(const ValueKey('job-save')));
      expect((await _fresh(app, task)).notes, 'not');
      expect((await app.checklist.getAll(task.id)).map((s) => s.title), [
        'bir',
        'iki',
      ]);
      // The page shows them again.
      unawaited(app.app.router.push<void>(taskPage(task)));
      await tester.pumpAndSettle();
      expect(find.text('09:15 · Tez · 2 adım · Not'), findsOneWidget);
      await _tap(tester, find.text('Ayrıntılar'));
      expect(find.text('09:15'), findsOneWidget);
      expect(find.text('iki'), findsOneWidget);
    });

    testWidgets('Tekrarla turns it into a routine, Geri al turns it back', (
      tester,
    ) async {
      final (app, task) = await _open(tester, advanced: false);
      await _tap(tester, find.text('Tekrarla'));
      expect(find.text('Gelişmiş'), findsNothing);
      await _tap(tester, find.byKey(const ValueKey('job-save')));
      expect(find.text('«Kaynak tara» artık tekrarlanıyor'), findsOneWidget);
      expect(await app.tasks.get(task.id), isNull);
      final routine = (await app.app.run(
        () => app.app.container.read(routineRepositoryProvider).getAll(),
      )).single;
      expect(routine.projectId, task.projectId);
      await _tap(tester, find.text('Geri al'));
      expect(await app.tasks.get(task.id), isNotNull);
    });

    testWidgets('text typed is saved when the page is left', (tester) async {
      final (app, task) = await _open(tester);
      await tester.enterText(_titleField, 'Yeni ad');
      await tester.tap(bySpokenLabel('Geri'));
      await _settle(tester);
      expect((await _fresh(app, task)).title, 'Yeni ad');
    });
  });

  group('fields', () {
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
      await _tap(tester, find.text('Bağlantı'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(EditableText).at(1),
        'https://ornek.org/a',
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.text('https://ornek.org/a').last);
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
      await _tap(tester, find.text('https://ornek.org/a').last);
      await tester.pumpAndSettle();
      expect(copied, 'https://ornek.org/a');
    });

    testWidgets('links in the note are found and opened', (tester) async {
      final (app, task) = await _open(tester, advanced: false);
      await _tap(tester, find.text('Ayrıntılar'));
      await tester.enterText(
        _field('job-note'),
        'Kaynak: www.ornek.org/liste.',
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.text('www.ornek.org/liste'));
      expect(app.app.harness.opener.openedUrls, [
        Uri.parse('https://www.ornek.org/liste'),
      ]);
      await _tap(tester, bySpokenLabel('Geri'));
      expect((await _fresh(app, task)).notes, 'Kaynak: www.ornek.org/liste.');
    });

    testWidgets('priority: added at Orta, changed, cleared', (tester) async {
      final (app, task) = await _open(tester);
      await _tap(tester, find.text('Öncelik'));
      await _settle(tester);
      expect((await _fresh(app, task)).priority, 2);
      expect(find.text('Yüksek'), findsOneWidget);
      await _tap(tester, find.text('Yüksek'));
      await _settle(tester);
      expect((await _fresh(app, task)).priority, 1);
      await _tap(tester, find.text('Düşük'));
      await _settle(tester);
      expect((await _fresh(app, task)).priority, 3);
      await _tap(tester, bySpokenLabel('Öncelik alanını kaldır'));
      await _settle(tester);
      expect((await _fresh(app, task)).priority, isNull);
    });

    testWidgets('priority follows the chosen system', (tester) async {
      final (app, task) = await _open(
        tester,
        configure: (store) =>
            store.write(AppSettings.prioritySystem, 'eisenhower'),
      );
      await _tap(tester, find.text('Öncelik'));
      await _settle(tester);
      expect(find.text('Acil + önemli'), findsOneWidget);
      expect(find.text('Önemli, acil değil'), findsOneWidget);
      expect(find.text('Acil, önemli değil'), findsOneWidget);
      await _tap(tester, find.text('İkisi de değil'));
      await _settle(tester);
      expect((await _fresh(app, task)).priority, 4);
    });

    testWidgets('four levels show P1 to P4', (tester) async {
      await _open(
        tester,
        configure: (store) => store.write(AppSettings.prioritySystem, 'four'),
      );
      await _tap(tester, find.text('Öncelik'));
      await _settle(tester);
      for (final p in ['P1', 'P2', 'P3', 'P4']) {
        expect(find.text(p), findsOneWidget);
      }
    });

    testWidgets('deadline: picked, shown, cleared; another day', (
      tester,
    ) async {
      final (app, task) = await _open(tester);
      await _tap(tester, find.text('Son tarih'));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Bugün').last);
      await _settle(tester);
      expect((await _fresh(app, task)).deadline, LogicalDate(2026, 12, 1));
      expect(find.text('1 Aralık'), findsOneWidget);
      await _tap(tester, bySpokenLabel('Son tarih alanını kaldır'));
      await _settle(tester);
      expect((await _fresh(app, task)).deadline, isNull);

      await _tap(tester, bySpokenLabel('Başka gün: Sonra'));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('10').last);
      await _settle(tester);
      // The day is one of the answers now.
      expect(find.text('10 Aralık'), findsNWidgets(2));
      await _tap(tester, find.byKey(const ValueKey('job-save')));
      await _settle(tester);
      expect((await _fresh(app, task)).plannedDate, LogicalDate(2026, 12, 10));
    });

    testWidgets('a picker that is dismissed sets nothing', (tester) async {
      final (app, task) = await _open(tester);
      await _tap(tester, find.text('Son tarih'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();
      expect((await _fresh(app, task)).deadline, isNull);
    });

    testWidgets('sub-steps: add, tick, delete, clear', (tester) async {
      final (app, task) = await _open(tester);
      await app.write(() => app.checklist.add(task.id, 'ilk'));
      await _tap(tester, find.text('Ayrıntılar'));
      Future<void> addStep(String title) async {
        await tester.enterText(
          find.descendant(
            of: find.byType(ChecklistCard),
            matching: find.byType(EditableText),
          ),
          title,
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
      }

      await addStep('Kitapları listele');
      await addStep('Makaleleri indir');
      await addStep('   ');
      var steps = await app.checklist.getAll(task.id);
      expect(steps.map((s) => s.title), [
        'ilk',
        'Kitapları listele',
        'Makaleleri indir',
      ]);

      await _tap(tester, bySpokenLabel('Kitapları listele'));
      await _settle(tester);
      steps = await app.checklist.getAll(task.id);
      expect(steps[1].done, isTrue);

      await _tap(tester, bySpokenLabel('Alt adımı sil').last);
      await _settle(tester);
      steps = await app.checklist.getAll(task.id);
      expect(steps.map((s) => s.title), ['ilk', 'Kitapları listele']);

      await _tap(tester, bySpokenLabel('Alt adımlar alanını kaldır'));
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
      await _tap(tester, find.text('Ayrıntılar'));
      final handle = bySpokenLabel('Sürükleyerek sırala').first;
      await tester.ensureVisible(handle);
      await tester.pumpAndSettle();
      await tester.timedDrag(
        handle,
        const Offset(0, 110),
        const Duration(milliseconds: 500),
      );
      await _settle(tester);
      final steps = await app.checklist.getAll(task.id);
      expect(steps.map((s) => s.title).first, isNot('bir'));
      expect(steps, hasLength(3));
    });

    testWidgets('tags: create, toggle, remove', (tester) async {
      final (app, task) = await _open(tester);
      await _tap(tester, find.text('Etiket'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).at(1), 'okul');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _settle(tester);
      final tags = await app.tags.getAll();
      expect(tags.map((t) => t.name), ['okul']);
      expect(await app.tags.getTagIds(task.id), {tags.single.id});

      // The tag chip toggles it off and on again.
      await _tap(tester, find.text('okul'));
      await _settle(tester);
      expect(await app.tags.getTagIds(task.id), isEmpty);
      await _tap(tester, find.text('okul'));
      await _settle(tester);
      expect(await app.tags.getTagIds(task.id), {tags.single.id});

      await _tap(tester, bySpokenLabel('Etiket alanını kaldır'));
      await _settle(tester);
      expect(await app.tags.getTagIds(task.id), isEmpty);
    });

    testWidgets('energy and context', (tester) async {
      final (app, task) = await _open(tester);
      await _tap(tester, find.text('Enerji'));
      await _settle(tester);
      await _tap(tester, find.text('Yüksek'));
      await _settle(tester);
      expect((await _fresh(app, task)).energy, TaskEnergy.high);
      await _tap(tester, bySpokenLabel('Enerji alanını kaldır'));
      await _settle(tester);
      expect((await _fresh(app, task)).energy, isNull);

      await _tap(tester, find.text('Bağlam'));
      await _settle(tester);
      await _tap(tester, find.text('Telefon'));
      await _settle(tester);
      await _tap(tester, find.text('Ev'));
      await _settle(tester);
      expect((await _fresh(app, task)).contexts, {
        TaskContext.phone,
        TaskContext.home,
      });
      await _tap(tester, find.text('Telefon'));
      await _settle(tester);
      expect((await _fresh(app, task)).contexts, {TaskContext.home});
      await _tap(tester, bySpokenLabel('Bağlam alanını kaldır'));
      await _settle(tester);
      expect((await _fresh(app, task)).contextMask, isNull);
    });

    testWidgets('colour and emoji', (tester) async {
      final (app, task) = await _open(tester);
      await _tap(tester, find.text('Renk / emoji'));
      await _settle(tester);
      await _tap(tester, bySpokenLabel('Renk 3'));
      await _settle(tester);
      expect((await _fresh(app, task)).color, 2);
      await tester.enterText(find.byType(EditableText).at(1), '📚');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _tap(tester, bySpokenLabel('Geri'));
      await _settle(tester);
      expect((await _fresh(app, task)).emoji, '📚');
    });

    testWidgets('link: typed and cleared', (tester) async {
      final (app, task) = await _open(tester);
      await _tap(tester, find.text('Bağlantı'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(EditableText).at(1),
        'https://ornek.org/a',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _tap(tester, bySpokenLabel('Geri'));
      await _settle(tester);
      expect((await _fresh(app, task)).url, 'https://ornek.org/a');
    });

    testWidgets('devices and "only this device"', (tester) async {
      final (app, task) = await _open(tester);
      await _tap(tester, find.text('Cihazlar'));
      await _settle(tester);
      await _tap(tester, find.text('Tablet'));
      await _settle(tester);
      expect((await _fresh(app, task)).visibleOn, 13);
      await _tap(tester, bySpokenLabel('Sadece bu cihaz'));
      await _settle(tester);
      expect((await _fresh(app, task)).localOnly, isTrue);
      await _tap(tester, find.text('Tablet'));
      await _settle(tester);
      expect((await _fresh(app, task)).visibleOn, 15);
      await _tap(tester, bySpokenLabel('Cihazlar alanını kaldır'));
      await _settle(tester);
      final cleared = await _fresh(app, task);
      expect(cleared.localOnly, isFalse);
      expect(cleared.visibleOn, 15);
    });

    testWidgets('a pool item can be set to repeat (DNT-14)', (tester) async {
      final (app, task) = await _open(tester, type: ProjectType.pool);
      expect(find.text('Yapılınca havuzun sonuna git'), findsOneWidget);
      await _tap(tester, bySpokenLabel('Yapılınca havuzun sonuna git'));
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
    testWidgets('complete and open again', (tester) async {
      final (app, task) = await _open(tester, advanced: false);
      await _tap(tester, bySpokenLabel('Menü'));
      await _tap(tester, find.text('Tamamla'));
      expect((await _fresh(app, task)).status, TaskStatus.done);
      await app.letUndoExpire();
      unawaited(app.app.router.push<void>(taskPage(task)));
      await tester.pumpAndSettle();
      await _tap(tester, bySpokenLabel('Menü'));
      await _tap(tester, find.text('Geri aç'));
      expect((await _fresh(app, task)).status, TaskStatus.open);
    });

    testWidgets('hold and resume', (tester) async {
      final (app, task) = await _open(tester);
      await _tap(tester, bySpokenLabel('Menü'));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Beklemeye al'));
      await _settle(tester);
      expect((await _fresh(app, task)).status, TaskStatus.waiting);
      expect(find.text('Beklemede'), findsOneWidget);
      await _tap(tester, bySpokenLabel('Menü'));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Devam ettir'));
      await _settle(tester);
      expect((await _fresh(app, task)).status, TaskStatus.open);
    });

    testWidgets('postpone', (tester) async {
      final (app, task) = await _open(tester);
      await _tap(tester, bySpokenLabel('Menü'));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Ertele…'));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Hafta sonu'));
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
      await _tap(tester, bySpokenLabel('Menü'));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Sil'));
      await _settle(tester);
      expect(await app.tasks.get(task.id), isNull);
      expect(find.text('Düzenle'), findsNothing);
      expect(find.text('Görev silindi'), findsOneWidget);
      await _tap(tester, find.text('Geri al'));
      await _settle(tester);
      expect(await app.tasks.get(task.id), isNotNull);
    });
  });
}
