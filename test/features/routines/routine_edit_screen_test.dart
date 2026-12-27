import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_template.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';

import '../projects/projects_support.dart';
import 'routines_support.dart';

Future<ProjectsApp> openEdit(
  WidgetTester tester,
  Future<Routine> Function(ProjectsApp app) seed,
) async {
  final app = await ProjectsApp.launch(tester);
  final routine = await seed(app);
  unawaited(app.router.push('/routines/${routine.id}'));
  await tester.pumpAndSettle();
  return app;
}

/// Scrolls the page until [finder] is built and on screen (the list builds
/// its rows lazily).
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  final list = find.byType(Scrollable).first;
  if (finder.evaluate().isEmpty) {
    for (var i = 0; i < 40; i++) {
      await tester.drag(list, const Offset(0, 300));
      await tester.pump();
    }
  }
  for (var i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
    await tester.drag(list, const Offset(0, -200));
    await tester.pump();
  }
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
}

/// Scrolls to [finder] and taps it.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The text input with the key [key].
Finder field(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(EditableText),
);

Future<void> save(WidgetTester tester) =>
    tapOn(tester, find.byKey(const ValueKey('job-save')));

void main() {
  group('the edit page', () {
    testWidgets('is the add form filled in', (tester) async {
      await openEdit(
        tester,
        (app) => app.routine(
          'Kira',
          kind: RoutineKind.check,
          rule: RecurrenceRule.monthlyDay(1),
          timeMode: TimeMode.exact,
          exactTime: 450,
          estimateMin: 5,
        ),
      );
      expect(find.text('Düzenle'), findsOneWidget);
      expect(find.text('Kira'), findsOneWidget);
      // The rule does not go by weekdays: it is said in words, on the page
      // and in the line of the closed part.
      expect(find.text('Her ayın 1. günü'), findsNWidgets(2));
      expect(find.text('5 dk'), findsOneWidget);
      expect(find.text('07:30'), findsOneWidget); // the closed part says it
      // Nobody asks for a kind.
      expect(find.text('Tür'), findsNothing);
      expect(find.text('Kontrol'), findsNothing);
      await tapOn(tester, find.text('Gün seç'));
      expect(find.text('Pzt'), findsOneWidget);
      expect(find.text('Her ayın 1. günü'), findsNothing);
    });

    testWidgets('a special rule asks for its number', (tester) async {
      final app = await openEdit(tester, (app) => app.routine('Su iç'));
      final id = (await app.run(() => app.routines.getAll())).single.id;
      await tapOn(tester, find.text('Gelişmiş'));
      await tapOn(tester, find.text('Ayın günü'));
      expect(
        find.text('Ayın kaçı? (kısa aylarda ayın son günü)'),
        findsOneWidget,
      );
      await tapOn(tester, find.text('Haftada N kez'));
      expect(find.text('Haftada kaç kez?'), findsOneWidget);
      await tester.enterText(field('rule-number'), '9');
      await save(tester);
      expect(find.text('Düzenle'), findsOneWidget);
      expect(find.text('Geçerli bir sayı yaz'), findsOneWidget);
      await tapOn(tester, find.text('N günde bir'));
      expect(find.text('Kaç günde bir?'), findsOneWidget);
      await tester.enterText(field('rule-number'), '3');
      await save(tester);
      expect(find.text('Düzenle'), findsNothing);
      expect(
        (await app.run(() => app.routines.get(id)))!.rule,
        RecurrenceRule.everyNDays(3),
      );
    });

    testWidgets('days, part of the day, priority and switches are saved', (
      tester,
    ) async {
      final app = await openEdit(tester, (app) => app.routine('Su iç'));
      final id = (await app.run(() => app.routines.getAll())).single.id;
      await tester.enterText(find.byType(EditableText).first, 'Su iç ve ara');
      for (final day in ['Sal', 'Per', 'Cum', 'Cmt', 'Paz']) {
        await tapOn(tester, find.text(day));
      }
      await tapOn(tester, find.text('Gelişmiş'));
      await tapOn(tester, find.text('Akşam'));
      await tapOn(tester, find.text('Yüksek'));
      await tapOn(tester, bySpokenLabel('Yapılmazsa ertesi güne devret'));
      await tapOn(tester, bySpokenLabel('Etkin'));
      await tapOn(tester, find.text('Gelişmiş'));
      expect(
        find.text('Pasif · Akşam · Yüksek · Yapılmazsa ertesi güne devret'),
        findsOneWidget,
      );
      await save(tester);

      final saved = (await app.run(() => app.routines.get(id)))!;
      expect(saved.title, 'Su iç ve ara');
      expect(saved.rule, RecurrenceRule.weekly([1, 3]));
      expect(saved.timeMode, TimeMode.dayPart);
      expect(saved.dayPart, DayPart.evening);
      expect(saved.priority, 1);
      expect(saved.carryOver, isTrue);
      expect(saved.active, isFalse);
      expect(find.text('Düzenle'), findsNothing); // popped back
    });

    testWidgets('hour, duration and project; leaving saves too', (
      tester,
    ) async {
      final app = await ProjectsApp.launch(
        tester,
        seed: (repo) async {
          await repo.create(name: 'Ev');
        },
      );
      final routine = await app.routine('Hap');
      unawaited(app.router.push('/routines/${routine.id}'));
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('10 dk'));
      await tapOn(tester, find.text('Ayrıntılar'));
      await tester.enterText(field('job-time'), '8:05');
      await tapOn(tester, find.text('Proje yok'));
      await tapOn(tester, find.text('Ev').last);
      await tapOn(tester, bySpokenLabel('Geri'));

      final saved = (await app.run(() => app.routines.get(routine.id)))!;
      expect(saved.timeMode, TimeMode.exact);
      expect(saved.exactTime, 8 * 60 + 5);
      expect(saved.estimateMin, 10);
      expect(saved.projectId, isNotNull);
    });

    testWidgets('invalid fields keep the page and say why', (tester) async {
      final app = await openEdit(tester, (app) => app.routine('Su iç'));
      final id = (await app.run(() => app.routines.getAll())).single.id;
      await tester.enterText(find.byType(EditableText).first, '');
      for (var day = 1; day <= 7; day++) {
        await tapOn(tester, find.byKey(ValueKey('day:$day')));
      }
      await tapOn(tester, find.text('Ayrıntılar'));
      await tester.enterText(field('job-time'), 'x');
      await save(tester);

      expect(find.text('Düzenle'), findsOneWidget);
      expect(find.text('Saati 14:30 gibi yaz'), findsOneWidget);
      expect(find.text('En az bir gün seç'), findsOneWidget);
      expect(find.text('Bir ad yaz'), findsOneWidget);
      expect((await app.run(() => app.routines.get(id)))!.title, 'Su iç');
    });

    testWidgets('typed steps make it stepped', (tester) async {
      final app = await openEdit(tester, (app) => app.routine('Sabah'));
      final id = (await app.run(() => app.routines.getAll())).single.id;
      await tapOn(tester, find.text('Ayrıntılar'));
      await tester.enterText(field('job-steps'), 'Yüz\nDiş');
      await save(tester);
      expect(
        (await app.run(() => app.routines.get(id)))!.kind,
        RoutineKind.chain,
      );
      expect(
        (await app.run(() => app.routines.getSteps(id))).map((s) => s.title),
        ['Yüz', 'Diş'],
      );
    });

    testWidgets('Bugün turns it into a task, Geri al turns it back', (
      tester,
    ) async {
      final app = await openEdit(tester, (app) => app.routine('Su iç'));
      await tapOn(tester, find.text('Bugün'));
      expect(find.text('Gelişmiş'), findsNothing);
      await save(tester);
      expect(find.text('«Su iç» artık tekrarlanmıyor'), findsOneWidget);
      expect(await app.run(() => app.routines.getAll()), isEmpty);
      await tapOn(tester, find.text('Geri al'));
      expect(await app.run(() => app.routines.getAll()), hasLength(1));
    });

    testWidgets('delete goes to the trash and Geri al brings it back', (
      tester,
    ) async {
      final app = await openEdit(tester, (app) => app.routine('Su iç'));
      await tapOn(tester, bySpokenLabel('Menü'));
      await tapOn(tester, find.text('Sil'));
      expect(await app.run(() => app.routines.getAll()), isEmpty);
      expect(find.text('Rutin silindi'), findsOneWidget);
      await tester.tap(find.text('Geri al'));
      await tester.pumpAndSettle();
      expect(await app.run(() => app.routines.getAll()), hasLength(1));
    });

    testWidgets('a missing routine shows a message', (tester) async {
      final app = await ProjectsApp.launch(tester);
      unawaited(app.router.push('/routines/nope'));
      await tester.pumpAndSettle();
      expect(find.text('Rutin bulunamadı'), findsOneWidget);
    });

    testWidgets('the Ek section is there for routines', (tester) async {
      await openEdit(tester, (app) => app.routine('Su iç'));
      await tapOn(tester, find.text('Gelişmiş'));
      await scrollTo(tester, sectionHeader('Ek'));
      expect(sectionHeader('Ek'), findsOneWidget);
      await scrollTo(tester, find.text('Ek ekle'));
      expect(find.text('Ek ekle'), findsOneWidget);
    });

    testWidgets('save as template stores it and Geri al removes it', (
      tester,
    ) async {
      final app = await openEdit(tester, (app) async {
        final r = await app.routine('Sabah', kind: RoutineKind.chain);
        await app.steps(r.id, [('Yüz', 60)]);
        return r;
      });
      await tapOn(tester, bySpokenLabel('Menü'));
      await tapOn(tester, find.text('Şablon olarak kaydet'));
      final all = await app.run(
        () => app.container.read(templateRepositoryProvider).getAll(),
      );
      expect(all.single.name, 'Sabah');
      expect(all.single.kind, TemplateKind.routine);
      expect((all.single.payload['steps']! as List).length, 1);
      expect(find.text('Şablon kaydedildi'), findsOneWidget);
      await tester.tap(find.text('Geri al'));
      await tester.pumpAndSettle();
      expect(
        await app.run(
          () => app.container.read(templateRepositoryProvider).getAll(),
        ),
        isEmpty,
      );
    });
  });

  group('steps', () {
    Finder sheetFields() => find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(EditableText),
    );

    Future<(ProjectsApp, Routine)> open(
      WidgetTester tester, {
      RoutineKind kind = RoutineKind.chain,
      List<(String, int?)> steps = const [],
    }) async {
      late Routine routine;
      final app = await openEdit(tester, (app) async {
        routine = await app.routine('Sabah', kind: kind);
        if (steps.isNotEmpty) await app.steps(routine.id, steps);
        return routine;
      });
      await tapOn(tester, find.text('Ayrıntılar'));
      return (app, routine);
    }

    testWidgets('Süre comes from the steps until one is chosen', (
      tester,
    ) async {
      final (app, routine) = await open(
        tester,
        steps: [('Yüz', 90), ('Diş', 120)],
      );
      bool chosen(String label) =>
          tester.widget<AppChip>(find.widgetWithText(AppChip, label)).accent;
      expect(chosen('Adımlardan (4 dk)'), isTrue);
      expect(find.widgetWithText(AppChip, 'Yok'), findsNothing);
      await tapOn(tester, find.text('10 dk'));
      expect(chosen('Adımlardan (4 dk)'), isFalse);
      expect(chosen('10 dk'), isTrue);
      // Back to the steps.
      await tapOn(tester, find.text('Adımlardan (4 dk)'));
      expect(chosen('Adımlardan (4 dk)'), isTrue);
      // The steps of a task have no lengths.
      await tapOn(tester, find.text('Bugün'));
      expect(chosen('Yok'), isTrue);
      expect(find.text('Adımlardan (4 dk)'), findsNothing);
      await tapOn(tester, find.text('Tekrarla'));
      // A duration of its own wins, as before.
      await tapOn(tester, find.text('10 dk'));
      await tapOn(tester, find.byKey(const ValueKey('job-save')));
      final saved = await app.run(() => app.routines.get(routine.id));
      expect(saved!.estimateMin, 10);
    });

    testWidgets('steps without lengths leave "Yok"', (tester) async {
      await open(tester, steps: [('Yüz', null), ('Diş', null)]);
      final none = find.widgetWithText(AppChip, 'Yok');
      expect(tester.widget<AppChip>(none).accent, isTrue);
      expect(find.textContaining('Adımlardan'), findsNothing);
      await tapOn(tester, find.text('Gelişmiş'));
      expect(find.text('Adım geçişi'), findsOneWidget);
    });

    testWidgets('add, edit and delete a step', (tester) async {
      final (app, routine) = await open(tester);
      await scrollTo(tester, find.text('Adım ekle'));
      await tester.tap(find.text('Adım ekle'));
      await tester.pumpAndSettle();
      await tester.enterText(sheetFields().first, 'Yüz yıka');
      await tester.enterText(sheetFields().at(1), '1,5');
      await tester.tap(find.text('Kaydet').last);
      await tester.pumpAndSettle();
      var steps = await app.run(() => app.routines.getSteps(routine.id));
      expect(steps.single.title, 'Yüz yıka');
      expect(steps.single.durationSec, 90);
      expect(find.text('1 dk 30 sn'), findsOneWidget);

      // Edit it.
      await scrollTo(tester, find.text('Yüz yıka'));
      await tester.tap(find.text('Yüz yıka'));
      await tester.pumpAndSettle();
      expect(find.text('Adımı düzenle'), findsOneWidget);
      expect(find.text('Ek ekle'), findsWidgets); // attachments of the step
      await tester.enterText(sheetFields().first, 'Yüzünü yıka');
      await tester.tap(find.text('Kaydet').last);
      await tester.pumpAndSettle();
      steps = await app.run(() => app.routines.getSteps(routine.id));
      expect(steps.single.title, 'Yüzünü yıka');

      // Delete it.
      await scrollTo(tester, find.text('Yüzünü yıka'));
      await tester.tap(find.text('Yüzünü yıka'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Adımı sil'));
      await tester.pumpAndSettle();
      expect(await app.run(() => app.routines.getSteps(routine.id)), isEmpty);
      expect(find.text('Henüz adım yok'), findsOneWidget);
    });

    testWidgets('a blank name or a bad number is refused', (tester) async {
      final (app, routine) = await open(tester);
      await scrollTo(tester, find.text('Adım ekle'));
      await tester.tap(find.text('Adım ekle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kaydet').last);
      await tester.pumpAndSettle();
      expect(find.text('Ad boş olamaz'), findsWidgets);
      await tester.enterText(sheetFields().first, 'Diş');
      await tester.enterText(sheetFields().at(1), 'abc');
      await tester.tap(find.text('Kaydet').last);
      await tester.pumpAndSettle();
      expect(find.text('Geçerli bir sayı yaz'), findsOneWidget);
      expect(await app.run(() => app.routines.getSteps(routine.id)), isEmpty);
    });

    testWidgets('the arrows reorder the steps', (tester) async {
      final (app, routine) = await open(
        tester,
        steps: [('A', 60), ('B', 60), ('C', null)],
      );
      await scrollTo(tester, find.text('A'));
      // Move B up: the second row's up arrow.
      await tester.tap(bySpokenLabel('Yukarı taşı').at(1));
      await tester.pumpAndSettle();
      var steps = await app.run(() => app.routines.getSteps(routine.id));
      expect(steps.map((s) => s.title), ['B', 'A', 'C']);
      await tester.tap(bySpokenLabel('Aşağı taşı').at(1));
      await tester.pumpAndSettle();
      steps = await app.run(() => app.routines.getSteps(routine.id));
      expect(steps.map((s) => s.title), ['B', 'C', 'A']);
    });

    testWidgets('a workout step has sets, reps, weight, rest and days', (
      tester,
    ) async {
      final (app, routine) = await open(tester, kind: RoutineKind.workout);
      await scrollTo(tester, find.text('Adım ekle'));
      await tester.tap(find.text('Adım ekle'));
      await tester.pumpAndSettle();
      expect(find.text('Set'), findsOneWidget);
      expect(find.text('Tekrar'), findsOneWidget);
      expect(find.text('Ağırlık (kg)'), findsOneWidget);
      expect(find.text('Dinlenme (sn)'), findsOneWidget);
      await tester.enterText(sheetFields().first, 'Squat');
      await tester.enterText(sheetFields().at(2), '3');
      await tester.enterText(sheetFields().at(3), '12');
      await tester.enterText(sheetFields().at(4), '20,5');
      await tester.enterText(sheetFields().at(5), '60');
      // Only Monday and Wednesday: switch the other days off.
      for (final day in ['Sal', 'Per', 'Cum', 'Cmt', 'Paz']) {
        await tester.ensureVisible(find.text(day).last);
        await tester.tap(find.text(day).last);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Kaydet').last);
      await tester.pumpAndSettle();
      final step = (await app.run(() => app.routines.getSteps(routine.id)))
          .single;
      expect(step.sets, 3);
      expect(step.reps, 12);
      expect(step.weight, 20.5);
      expect(step.restSec, 60);
      expect(step.weekdayMask, 1 | 4); // Monday and Wednesday
    });

    testWidgets('a workout shows its program by weekday and adds per day', (
      tester,
    ) async {
      late Routine routine;
      final app = await openEdit(tester, (app) async {
        routine = await app.routine('Sabah', kind: RoutineKind.workout);
        await app.run(() async {
          await app.routines.addStep(
            routine.id,
            title: 'Bench press',
            weekdayMask: 1, // Monday
            sets: 3,
            reps: 10,
            weight: 20,
            restSec: 90,
          );
          await app.routines.addStep(
            routine.id,
            title: 'Barfiks',
            weekdayMask: 1 | 4, // Monday and Wednesday
          );
        });
        return routine;
      });
      await tapOn(tester, find.text('Ayrıntılar'));
      await scrollTo(tester, sectionHeader('Haftalık program'));
      expect(sectionHeader('Haftalık program'), findsOneWidget);
      // Monday has both, Wednesday one; the other five days are rest days.
      expect(find.text('Bench press'), findsNWidgets(2)); // list + program
      expect(find.text('Barfiks'), findsNWidgets(3)); // list + Mon + Wed
      await scrollTo(tester, find.text('Dinlenme günü').last);
      expect(find.text('Dinlenme günü'), findsNWidgets(5));
      // The step list shows the targets of an exercise.
      expect(find.text('3 × 10 · 20 kg · 90 sn dinlenme'), findsWidgets);

      // "Hareket ekle" on Friday starts a step that applies on Friday only.
      await tester.ensureVisible(find.text('Hareket ekle').at(4));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hareket ekle').at(4));
      await tester.pumpAndSettle();
      await tester.enterText(sheetFields().first, 'Squat');
      await tester.tap(find.text('Kaydet').last);
      await tester.pumpAndSettle();
      final steps = await app.run(() => app.routines.getSteps(routine.id));
      expect(steps.last.title, 'Squat');
      expect(steps.last.weekdayMask, 1 << 4);
      expect(find.text('Dinlenme günü'), findsNWidgets(4));
    });

    testWidgets('the history of an exercise opens from its step sheet', (
      tester,
    ) async {
      late Routine routine;
      await openEdit(tester, (app) async {
        routine = await app.routine('Sabah', kind: RoutineKind.workout);
        await app.run(
          () => app.routines.addStep(routine.id, title: 'Bench press'),
        );
        return routine;
      });
      await tapOn(tester, find.text('Ayrıntılar'));
      await scrollTo(tester, find.text('Bench press'));
      await tester.tap(find.text('Bench press').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Geçmiş'));
      await tester.pumpAndSettle();
      expect(find.text('Geçmiş: Bench press'), findsOneWidget);
      expect(find.text('Henüz kayıtlı set yok'), findsOneWidget);
    });
  });
}
