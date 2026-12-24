import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_template.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';

import '../projects/projects_support.dart';
import 'routines_support.dart';

void main() {
  group('pausing (ROADMAP 1.5.7)', () {
    testWidgets('all routines can be paused from today and the pause ended', (
      tester,
    ) async {
      final app = await launchRoutines(
        tester,
        seed: (app) async {
          await app.routine('Su iç');
          await app.routine('Vitamin', kind: RoutineKind.check);
        },
      );
      expect(find.textContaining('· Bugün'), findsNWidgets(2));
      await tester.tap(find.byKey(const ValueKey('routines-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rutinleri duraklat'));
      await tester.pumpAndSettle();
      expect(find.text('Rutinleri duraklat'), findsOneWidget);
      await tester.tap(find.text('Duraklat').last);
      await tester.pumpAndSettle();

      expect(find.textContaining('Duraklatıldı'), findsWidgets);
      final pauses = await app.run(
        () => app.container.read(routinePauseRepositoryProvider).getAll(),
      );
      expect(pauses.single.isForAll, isTrue);
      expect(pauses.single.startDate, testToday);

      await tester.tap(find.text('Bitir'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Duraklatıldı'), findsNothing);
      expect(find.textContaining('· Bugün'), findsNWidgets(2));
    });

    testWidgets('a pause can be undone from the bar', (tester) async {
      final app = await launchRoutines(
        tester,
        seed: (app) async {
          await app.routine('Su iç');
        },
      );
      await tester.tap(find.byKey(const ValueKey('routines-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rutinleri duraklat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Duraklat').last);
      await tester.pumpAndSettle();
      expect(find.text('Rutinler duraklatıldı'), findsOneWidget);
      expect(find.textContaining('Duraklatıldı'), findsWidgets);
      await tester.tap(find.text('Geri al'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Duraklatıldı'), findsNothing);
      final pauses = await app.run(
        () => app.container.read(routinePauseRepositoryProvider).getAll(),
      );
      expect(pauses, isEmpty);
    });

    testWidgets('one routine can be paused for a chosen length', (
      tester,
    ) async {
      final app = await launchRoutines(
        tester,
        seed: (app) async {
          await app.routine('Su iç');
          await app.routine('Vitamin');
        },
      );
      await tester.tap(find.byKey(const ValueKey('routines-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rutinleri duraklat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tek rutin'));
      await tester.pumpAndSettle();
      // Nothing chosen yet: the button waits.
      expect(find.text('Bir rutin seç'), findsOneWidget);
      await tester.tap(find.text('Vitamin').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('1 hafta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Duraklat').last);
      await tester.pumpAndSettle();

      final pause = (await app.run(
        () => app.container.read(routinePauseRepositoryProvider).getAll(),
      )).single;
      expect(pause.isForAll, isFalse);
      expect(pause.endDate, testToday.addDays(6));
      expect(find.textContaining('Vitamin · '), findsWidgets);
      // Only that routine is paused.
      expect(find.textContaining('Duraklatıldı'), findsOneWidget);
    });

    testWidgets('a past pause leaves no strip', (tester) async {
      await launchRoutines(
        tester,
        seed: (app) async {
          await app.routine('Su iç');
          await app.run(
            () => app.container
                .read(routinePauseRepositoryProvider)
                .add(
                  startDate: testToday.addDays(-5),
                  endDate: testToday.addDays(-3),
                  today: testToday,
                ),
          );
        },
      );
      expect(find.text('Bitir'), findsNothing);
      expect(find.textContaining('Duraklatıldı'), findsNothing);
    });
  });

  group('templates (ROADMAP 1.5.9)', () {
    testWidgets('the five ready-made templates create a routine', (
      tester,
    ) async {
      final app = await launchRoutines(tester);
      await tester.tap(find.byKey(const ValueKey('routines-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Şablondan ekle'));
      await tester.pumpAndSettle();
      for (final name in [
        'Sabah rutini',
        'Akşam rutini',
        'Haftalık temizlik',
        'Çalışma bloğu',
        'Spor — tam vücut',
      ]) {
        expect(find.textContaining(name), findsOneWidget, reason: name);
      }
      expect(sectionHeader('Kendi şablonların'), findsNothing);
      await tester.tap(find.textContaining('Sabah rutini'));
      await tester.pumpAndSettle();

      expect(find.text('Düzenle'), findsOneWidget);
      final routine = (await app.run(() => app.routines.getAll())).single;
      expect(routine.title, 'Sabah rutini');
      expect(routine.kind, RoutineKind.chain);
      expect(routine.dayPart, DayPart.morning);
      expect(routine.startDate, testToday);
      final steps = await app.run(() => app.routines.getSteps(routine.id));
      expect(steps, hasLength(5));
      expect(steps.first.title, 'Yatağı topla');
      expect(steps.first.durationSec, 120);
    });

    testWidgets('the workout template has sets, reps and rest', (tester) async {
      final app = await launchRoutines(tester);
      await tester.tap(find.byKey(const ValueKey('routines-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Şablondan ekle'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Spor — tam vücut'));
      await tester.pumpAndSettle();
      final routine = (await app.run(() => app.routines.getAll())).single;
      expect(routine.kind, RoutineKind.workout);
      final steps = await app.run(() => app.routines.getSteps(routine.id));
      expect(steps.map((s) => s.title), [
        'Isınma',
        'Squat',
        'Şınav',
        'Lunge',
        'Plank',
        'Esneme',
      ]);
      final squat = steps[1];
      expect(squat.sets, 3);
      expect(squat.reps, 12);
      expect(squat.restSec, 60);
      expect(steps.first.sets, isNull);
    });

    testWidgets('own templates are listed and can be deleted', (tester) async {
      final app = await launchRoutines(
        tester,
        seed: (app) async {
          await app.run(
            () => app.container
                .read(templateRepositoryProvider)
                .save(
                  name: 'Benim şablonum',
                  kind: TemplateKind.routine,
                  payload: {
                    'title': 'Benim şablonum',
                    'kind': 'single',
                    'rule': {'type': 'daily'},
                  },
                ),
          );
          // A project template does not belong in this list.
          await app.run(
            () => app.container
                .read(templateRepositoryProvider)
                .save(
                  name: 'Proje şablonu',
                  kind: TemplateKind.project,
                  payload: {'name': 'P', 'type': 'sequential'},
                ),
          );
        },
      );
      await tester.tap(find.byKey(const ValueKey('routines-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Şablondan ekle'));
      await tester.pumpAndSettle();
      expect(sectionHeader('Kendi şablonların'), findsOneWidget);
      expect(find.textContaining('Benim şablonum'), findsOneWidget);
      expect(find.textContaining('Proje şablonu'), findsNothing);
      // A real tap: the sheet sits above the add button (root navigator).
      await tester.tap(find.widgetWithText(AppChip, 'Sil'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: find.byType(Dialog), matching: find.text('Sil')),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Benim şablonum'), findsNothing);
      expect(
        await app.run(
          () => app.container.read(templateRepositoryProvider).getAll(),
        ),
        hasLength(1),
      );
    });
  });

  group('repeating project jobs (ROADMAP 1.5.10)', () {
    Future<(ProjectsApp, Project)> withProject(
      WidgetTester tester, {
      bool routine = false,
    }) async {
      final app = await ProjectsApp.launch(
        tester,
        seed: (repo) async {
          await repo.create(name: 'Ev');
        },
      );
      final project = await app.byName('Ev');
      if (routine) await app.routine('Kira öde', projectId: project.id);
      unawaited(app.router.push('/projects/${project.id}'));
      await tester.pumpAndSettle();
      return (app, project);
    }

    testWidgets('a job linked to the project shows on its page', (
      tester,
    ) async {
      await withProject(tester, routine: true);
      expect(sectionHeader('Tekrarlı işler'), findsOneWidget);
      expect(find.text('Kira öde'), findsOneWidget);
      expect(find.textContaining('Her gün · Bugün'), findsOneWidget);
    });

    testWidgets('a project without jobs shows no section', (tester) async {
      await withProject(tester);
      expect(sectionHeader('Tekrarlı işler'), findsNothing);
    });

    testWidgets('the project menu adds a job linked to the project', (
      tester,
    ) async {
      final (app, project) = await withProject(tester);
      await tester.tap(bySpokenLabel('Proje menüsü'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tekrarlı iş ekle'));
      await tester.pumpAndSettle();
      expect(find.text('Pzt'), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('job-name')),
          matching: find.byType(EditableText),
        ),
        'Kira',
      );
      await tester.tap(find.byKey(const ValueKey('job-save')));
      await tester.pumpAndSettle();

      final routine = (await app.run(() => app.routines.getAll())).single;
      expect(routine.title, 'Kira');
      expect(routine.projectId, project.id);
      expect(routine.kind, RoutineKind.single);
      expect(find.text('Kira'), findsOneWidget); // on the project page
    });

    testWidgets('a project saves as a template and starts new ones', (
      tester,
    ) async {
      // Seed while no page with live queries is open (see tasks_support).
      final app = await ProjectsApp.launch(tester, location: neutralLocation);
      late Project project;
      await app.run(() async {
        project = await app.repo.create(name: 'Ev');
        final tasks = app.container.read(taskRepositoryProvider);
        await tasks.create(
          title: 'Boya',
          projectId: project.id,
          estimateMin: 90,
        );
        final done = await tasks.create(title: 'Bitti', projectId: project.id);
        await tasks.complete(done.id);
      });
      unawaited(app.router.push('/projects/${project.id}'));
      await tester.pumpAndSettle();
      await tester.tap(bySpokenLabel('Proje menüsü'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Şablon olarak kaydet'));
      await tester.pumpAndSettle();

      final templates = await app.run(
        () => app.container.read(templateRepositoryProvider).getAll(),
      );
      expect(templates.single.kind, TemplateKind.project);
      // Only the open task is kept.
      expect((templates.single.payload['tasks']! as List).length, 1);
      expect(find.text('Şablon kaydedildi'), findsOneWidget);

      // Back on the list, start a project from it.
      app.router.go('/projects');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yeni proje').first);
      await tester.pumpAndSettle();
      expect(find.text('Şablondan başla'), findsOneWidget);
      await tester.tap(find.text('Ev').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).last, 'Yazlık');
      await tester.tap(find.text('Oluştur'));
      await tester.pumpAndSettle();

      final created = await app.byName('Yazlık');
      final tasks = await app.run(
        () => app.container
            .read(taskRepositoryProvider)
            .getForProject(created.id),
      );
      expect(tasks.map((t) => t.title), ['Boya']);
      expect(tasks.single.estimateMin, 90);
    });
  });
}
