import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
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

/// The text input under the label [label].
Finder fieldOf(String label) => find.descendant(
  of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
  matching: find.byType(EditableText),
);

Future<void> scrollToTop(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

Future<void> save(WidgetTester tester) async {
  await scrollTo(tester, find.text('Kaydet'));
  await tester.tap(find.text('Kaydet'));
  await tester.pumpAndSettle();
}

void main() {
  group('creating a routine (ROADMAP 1.5.3)', () {
    testWidgets('a name and a kind create it and open its page', (
      tester,
    ) async {
      final app = await launchRoutines(tester);
      await tester.tap(find.text('Yeni rutin').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zincir'));
      await tester.pumpAndSettle();
      expect(find.text('Adım adım yapılan iş'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Sabah rutini');
      await tester.tap(find.text('Oluştur'));
      await tester.pumpAndSettle();

      expect(find.text('Rutini düzenle'), findsOneWidget);
      final routine = (await app.run(() => app.routines.getAll())).single;
      expect(routine.title, 'Sabah rutini');
      expect(routine.kind, RoutineKind.chain);
      expect(routine.startDate, testToday);
      expect(routine.advanceMode, AdvanceMode.manual);
    });

    testWidgets('a blank name is refused', (tester) async {
      final app = await launchRoutines(tester);
      await tester.tap(find.text('Yeni rutin').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), '  ');
      await tester.tap(find.text('Oluştur'));
      await tester.pumpAndSettle();
      expect(find.text('Ad boş olamaz'), findsOneWidget);
      expect(await app.run(() => app.routines.getAll()), isEmpty);
      await tester.enterText(find.byType(EditableText), 'X');
      await tester.pump();
      expect(find.text('Ad boş olamaz'), findsNothing);
    });
  });

  group('the edit page', () {
    testWidgets('shows the saved values', (tester) async {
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
      expect(find.text('Kira'), findsOneWidget);
      await scrollTo(tester, find.text('Kesin saat'));
      expect(find.text('07:30'), findsOneWidget);
      await scrollTo(
        tester,
        find.text('Ayın kaçı? (kısa aylarda ayın son günü)'),
      );
      expect(
        find.text('Ayın kaçı? (kısa aylarda ayın son günü)'),
        findsOneWidget,
      );
      expect(find.text('5'), findsOneWidget);
      expect(find.text('Süre adımlardan hesaplanır'), findsNothing);
    });

    testWidgets('every rule type shows the fields it needs', (tester) async {
      await openEdit(tester, (app) => app.routine('Su iç'));
      Future<void> pick(String label) async {
        final chip = find.widgetWithText(GestureDetector, label);
        await scrollTo(tester, find.text(label).first);
        await tester.tap(find.text(label).first);
        await tester.pumpAndSettle();
        expect(chip, findsWidgets);
      }

      await pick('Belirli günler');
      expect(find.text('Günler'), findsWidgets);
      expect(find.text('Pzt'), findsWidgets);
      await pick('N günde bir');
      expect(find.text('Kaç günde bir?'), findsOneWidget);
      await pick('Ayın günü');
      expect(
        find.text('Ayın kaçı? (kısa aylarda ayın son günü)'),
        findsOneWidget,
      );
      await pick('Haftada N kez');
      expect(find.text('Haftada kaç kez?'), findsOneWidget);
      await pick('Her gün');
      expect(find.text('Haftada kaç kez?'), findsNothing);
    });

    testWidgets('weekly days, dates, time, priority and switches are saved', (
      tester,
    ) async {
      final app = await openEdit(tester, (app) => app.routine('Su iç'));
      final id = (await app.run(() => app.routines.getAll())).single.id;

      await tester.enterText(find.byType(EditableText).first, 'Su iç ve ara');
      await scrollTo(tester, find.text('Belirli günler'));
      await tester.tap(find.text('Belirli günler'));
      await tester.pumpAndSettle();
      for (final day in ['Pzt', 'Çar']) {
        await scrollTo(tester, find.text(day).first);
        await tester.tap(find.text(day).first);
        await tester.pumpAndSettle();
      }
      await scrollTo(tester, find.text('Gün dilimi').first);
      await tester.tap(find.text('Gün dilimi').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Akşam').first);
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Yüksek'));
      await tester.tap(find.text('Yüksek'));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Yapılmazsa ertesi güne devret'));
      await tester.tap(bySpokenLabel('Yapılmazsa ertesi güne devret'));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Etkin'));
      await tester.tap(bySpokenLabel('Etkin'));
      await tester.pumpAndSettle();
      await save(tester);

      final saved = (await app.run(() => app.routines.get(id)))!;
      expect(saved.title, 'Su iç ve ara');
      expect(saved.rule, RecurrenceRule.weekly([1, 3]));
      expect(saved.timeMode, TimeMode.dayPart);
      expect(saved.dayPart, DayPart.evening);
      expect(saved.priority, 1);
      expect(saved.carryOver, isTrue);
      expect(saved.active, isFalse);
      expect(find.text('Rutini düzenle'), findsNothing); // popped back
    });

    testWidgets('exact time, estimate and project link', (tester) async {
      final app = await ProjectsApp.launch(
        tester,
        seed: (repo) async {
          await repo.create(name: 'Ev');
        },
      );
      final routine = await app.routine('Hap');
      unawaited(app.router.push('/routines/${routine.id}'));
      await tester.pumpAndSettle();
      final id = (await app.run(() => app.routines.getAll())).single.id;
      await scrollTo(tester, find.text('Kesin saat'));
      await tester.tap(find.text('Kesin saat'));
      await tester.pumpAndSettle();
      await tester.enterText(fieldOf('Saat (SS:DD)'), '8:05');
      await tester.pump();
      await scrollTo(tester, find.text('Süre (dk)'));
      await tester.enterText(
        find.descendant(
          of: find
              .ancestor(
                of: find.text('Süre (dk)'),
                matching: find.byType(Column),
              )
              .first,
          matching: find.byType(EditableText),
        ),
        '15',
      );
      await scrollTo(tester, find.text('Proje yok').first);
      await tester.tap(find.text('Proje yok').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ev').last);
      await tester.pumpAndSettle();
      await save(tester);

      final saved = (await app.run(() => app.routines.get(id)))!;
      expect(saved.timeMode, TimeMode.exact);
      expect(saved.exactTime, 8 * 60 + 5);
      expect(saved.estimateMin, 15);
      expect(saved.projectId, isNotNull);
    });

    testWidgets('invalid fields keep the page and say why', (tester) async {
      final app = await openEdit(tester, (app) => app.routine('Su iç'));
      final id = (await app.run(() => app.routines.getAll())).single.id;
      await tester.enterText(find.byType(EditableText).first, '');
      await scrollTo(tester, find.text('Belirli günler'));
      await tester.tap(find.text('Belirli günler'));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Kesin saat'));
      await tester.tap(find.text('Kesin saat'));
      await tester.pumpAndSettle();
      await save(tester);

      expect(find.text('Rutini düzenle'), findsOneWidget);
      await scrollTo(tester, find.text('Saati 07:30 gibi yaz'));
      expect(find.text('Saati 07:30 gibi yaz'), findsOneWidget);
      await scrollTo(tester, find.text('En az bir gün seç'));
      expect(find.text('En az bir gün seç'), findsOneWidget);
      await scrollToTop(tester);
      expect(find.text('Ad boş olamaz'), findsOneWidget);
      expect((await app.run(() => app.routines.get(id)))!.title, 'Su iç');
    });

    testWidgets('an estimate of 0 is refused', (tester) async {
      final app = await openEdit(tester, (app) => app.routine('Su iç'));
      await scrollTo(tester, find.text('Süre (dk)'));
      await tester.enterText(
        find.descendant(
          of: find
              .ancestor(
                of: find.text('Süre (dk)'),
                matching: find.byType(Column),
              )
              .first,
          matching: find.byType(EditableText),
        ),
        '0',
      );
      await save(tester);
      expect(find.text('Geçerli bir süre yaz'), findsOneWidget);
      expect(await app.run(() => app.routines.getAll()), hasLength(1));
    });

    testWidgets('delete goes to the trash and Geri al brings it back', (
      tester,
    ) async {
      final app = await openEdit(tester, (app) => app.routine('Su iç'));
      await scrollTo(tester, find.text('Rutini sil'));
      await tester.tap(find.text('Rutini sil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rutini sil').last);
      await tester.pumpAndSettle();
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
      await scrollTo(tester, find.text('Şablon olarak kaydet'));
      await tester.tap(find.text('Şablon olarak kaydet'));
      await tester.pumpAndSettle();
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
      return (app, routine);
    }

    testWidgets('a chain shows steps instead of an estimate', (tester) async {
      await open(tester);
      await scrollTo(tester, find.text('Süre adımlardan hesaplanır'));
      expect(find.text('Süre adımlardan hesaplanır'), findsOneWidget);
      expect(find.text('Henüz adım yok'), findsOneWidget);
      expect(find.text('Adım geçişi'), findsOneWidget);
      expect(find.text('Süre (dk)'), findsNothing);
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
      await tester.pumpAndSettle();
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
