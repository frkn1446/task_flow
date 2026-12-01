import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_card.dart';

import 'projects_support.dart';

void main() {
  group('empty state', () {
    testWidgets('invites to create the first project', (tester) async {
      await ProjectsApp.launch(tester);
      expect(find.text('Henüz proje yok'), findsOneWidget);
      expect(find.text('Yeni proje'), findsNWidgets(2)); // header + empty
      expect(find.text('Sırala'), findsNothing);
    });
  });

  group('create (ROADMAP 1.1.2)', () {
    testWidgets('a name alone is enough; defaults apply', (tester) async {
      final app = await ProjectsApp.launch(tester);
      await tester.tap(find.text('Yeni proje').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'Tez');
      await tester.tap(find.text('Oluştur'));
      await tester.pumpAndSettle();

      expect(find.text('Henüz proje yok'), findsNothing);
      expect(find.text('Tez'), findsOneWidget);
      expect(sectionHeader('Aktif'), findsOneWidget);
      final project = await app.byName('Tez');
      expect(project.type, ProjectType.sequential);
      expect(project.status, ProjectStatus.active);
      expect(project.color, 0);
    });

    testWidgets('a blank name is refused with a message', (tester) async {
      final app = await ProjectsApp.launch(tester);
      await tester.tap(find.text('Yeni proje').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), '   ');
      await tester.tap(find.text('Oluştur'));
      await tester.pumpAndSettle();

      expect(find.text('Bir ad yazman gerekiyor'), findsOneWidget);
      expect(await app.all(), isEmpty);
      // Typing a name clears the message and the sheet still works.
      await tester.enterText(find.byType(EditableText), 'X');
      await tester.pump();
      expect(find.text('Bir ad yazman gerekiyor'), findsNothing);
    });

    testWidgets('type pool shows the pick mode and creates a pool', (
      tester,
    ) async {
      final app = await ProjectsApp.launch(tester);
      await tester.tap(find.text('Yeni proje').first);
      await tester.pumpAndSettle();
      expect(find.text('Seçim'), findsNothing);
      await tester.tap(find.text('Havuz'));
      await tester.pumpAndSettle();
      expect(find.text('Seçim'), findsOneWidget);
      await tester.tap(find.text('Rastgele'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'Hobi');
      await tester.tap(find.text('Oluştur'));
      await tester.pumpAndSettle();

      final project = await app.byName('Hobi');
      expect(project.type, ProjectType.pool);
      expect(project.poolPick, PoolPick.random);
      expect(sectionHeader('Vakit kalırsa'), findsOneWidget);
      expect(find.text('Rastgele'), findsOneWidget);
    });
  });

  group('groups (ROADMAP 1.1.4, DNT-14)', () {
    testWidgets('one group per status, pools apart, archive collapsed', (
      tester,
    ) async {
      await ProjectsApp.launch(tester, seed: seedAllGroups);
      for (final label in [
        'Aktif',
        'Beklemede',
        'Bir gün',
        'Vakit kalırsa',
        'Arşiv',
      ]) {
        expect(sectionHeader(label), findsOneWidget, reason: label);
      }
      for (final name in ['Tez', 'Bekleyen', 'Bir gün işi', 'Hobi']) {
        expect(find.text(name), findsOneWidget, reason: name);
      }
      expect(find.text('Eski'), findsNothing);
    });

    testWidgets('the cards show the deadline and the days left', (
      tester,
    ) async {
      final app = await ProjectsApp.launch(tester, seed: seedAllGroups);
      expect(find.text('15 Aralık · 14 gün kaldı'), findsOneWidget);

      final tez = await app.byName('Tez');
      await app.run(
        () => app.repo.update(tez.copyWith(deadline: LogicalDate(2026, 12, 1))),
      );
      expect(find.text('1 Aralık · Bugün bitiyor'), findsOneWidget);
      await app.run(
        () =>
            app.repo.update(tez.copyWith(deadline: LogicalDate(2026, 11, 28))),
      );
      expect(find.text('28 Kasım · 3 gün gecikti'), findsOneWidget);
    });

    testWidgets('a pool card tells how it picks', (tester) async {
      await ProjectsApp.launch(tester, seed: seedAllGroups);
      expect(find.text('Sıradaki'), findsOneWidget);
    });

    testWidgets('the archive opens and a project can leave it', (tester) async {
      final app = await ProjectsApp.launch(tester, seed: seedAllGroups);
      await tester.tap(bySpokenLabel('Aç'));
      await tester.pumpAndSettle();
      expect(find.text('Eski'), findsOneWidget);
      expect(find.text('Arşivden çıkar'), findsOneWidget);

      await tester.tap(find.text('Arşivden çıkar'));
      await tester.pumpAndSettle();
      expect((await app.byName('Eski')).status, ProjectStatus.active);
      expect(sectionHeader('Arşiv'), findsNothing);
      expect(find.text('Eski'), findsOneWidget);
    });

    testWidgets('a status change moves the card to its group', (tester) async {
      final app = await ProjectsApp.launch(tester, seed: seedAllGroups);
      final tez = await app.byName('Tez');
      await app.run(() => app.repo.setStatus(tez.id, ProjectStatus.someday));
      // Bir gün now holds two projects.
      expect(find.text('2'), findsOneWidget);
    });
  });

  group('reorder mode (ROADMAP 1.1.4)', () {
    Future<ProjectsApp> launchThree(WidgetTester tester) => ProjectsApp.launch(
      tester,
      seed: (repo) async {
        for (final name in ['A', 'B', 'C']) {
          await repo.create(name: name);
        }
      },
    );

    testWidgets('needs at least two projects', (tester) async {
      await ProjectsApp.launch(
        tester,
        seed: (repo) async {
          await repo.create(name: 'A');
        },
      );
      expect(find.text('Sırala'), findsNothing);
    });

    testWidgets('shows drag handles only while sorting', (tester) async {
      await launchThree(tester);
      expect(find.byType(ReorderableListView), findsNothing);
      await tester.tap(find.text('Sırala'));
      await tester.pumpAndSettle();
      expect(find.text('Bitti'), findsOneWidget);
      expect(find.byType(ReorderableListView), findsOneWidget);
      expect(bySpokenLabel('Sürükleyerek sırala'), findsNWidgets(3));

      await tester.tap(find.text('Bitti'));
      await tester.pumpAndSettle();
      expect(find.byType(ReorderableListView), findsNothing);
      expect(find.text('Sırala'), findsOneWidget);
    });

    testWidgets('dragging a handle reorders and persists', (tester) async {
      final app = await launchThree(tester);
      await tester.tap(find.text('Sırala'));
      await tester.pumpAndSettle();

      // Drag C above A.
      final handle = bySpokenLabel('Sürükleyerek sırala').at(2);
      final gesture = await tester.startGesture(tester.getCenter(handle));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.moveBy(const Offset(0, -150));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.up();
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect((await app.all()).map((p) => p.name), ['C', 'A', 'B']);
    });

    testWidgets('the reorder callback moves between neighbours', (
      tester,
    ) async {
      final app = await launchThree(tester);
      await tester.tap(find.text('Sırala'));
      await tester.pumpAndSettle();
      ReorderableListView list() =>
          tester.widget<ReorderableListView>(find.byType(ReorderableListView));
      await app.run(() async => list().onReorderItem!(0, 2));
      expect((await app.all()).map((p) => p.name), ['B', 'C', 'A']);
      await app.run(() async => list().onReorderItem!(2, 0));
      expect((await app.all()).map((p) => p.name), ['A', 'B', 'C']);
      // Dropping an item where it was changes nothing.
      await app.run(() async => list().onReorderItem!(1, 1));
      expect((await app.all()).map((p) => p.name), ['A', 'B', 'C']);
    });

    testWidgets('the order is still there after a restart', (tester) async {
      final app = await launchThree(tester);
      final c = await app.byName('C');
      final a = await app.byName('A');
      await app.run(() => app.repo.move(c.id, beforeId: a.id));
      // "Restart": drop the whole app, start a new one on the same database.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
      await tester.pumpWidget(
        ProviderScope(
          overrides: app.harness.overrides(),
          child: const TaskFlowApp(),
        ),
      );
      await tester.pumpAndSettle();
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first))
          .read(appRouterProvider)
          .go('/projects');
      await tester.pumpAndSettle();
      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      expect(top('C'), lessThan(top('A')));
      expect(top('A'), lessThan(top('B')));
    });
  });

  group('opening a project', () {
    testWidgets('tapping a card opens the project and its tasks', (
      tester,
    ) async {
      await ProjectsApp.launch(tester, seed: seedAllGroups);
      await tester.tap(find.text('Tez'));
      await tester.pumpAndSettle();
      expect(find.text('Yeni görev'), findsOneWidget);
      expect(find.text('Projeyi düzenle'), findsNothing);
    });

    testWidgets('pressing and holding a card opens its edit page', (
      tester,
    ) async {
      await ProjectsApp.launch(tester, seed: seedAllGroups);
      await tester.longPress(find.text('Tez'));
      await tester.pumpAndSettle();
      expect(find.text('Projeyi düzenle'), findsOneWidget);
      expect(find.text('Tez'), findsOneWidget); // the name field
    });

    testWidgets('cards expose their handles only in the matching mode', (
      tester,
    ) async {
      await ProjectsApp.launch(tester, seed: seedAllGroups);
      final cards = tester.widgetList<ProjectCard>(find.byType(ProjectCard));
      expect(cards.every((c) => c.reorderIndex == null), isTrue);
      expect(cards.every((c) => c.onRestore == null), isTrue);
    });
  });
}
