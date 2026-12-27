import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/features/projects/domain/project.dart';

import '../features/projects/project_edit_screen_test.dart' show scrollTo;
import '../features/projects/projects_support.dart';
import '../features/today/today_support.dart';

/// What the screens say about a project that rests (DNT-36 (4)).
void main() {
  Finder note(String text) => find.text(text);

  testWidgets('holding a project says what was hidden, with Geri al', (
    tester,
  ) async {
    late Project project;
    final app = await TodayApp.open(
      tester,
      seed: (a) async {
        project = await a.project('Tez');
        for (final title in ['Oku', 'Yaz']) {
          await a.tasks.create(
            title: title,
            projectId: project.id,
            plannedDate: testDay,
          );
        }
      },
    );
    expect(find.text('Oku'), findsOneWidget);
    app.app.router.go('/projects/${project.id}/edit');
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Beklemede'));
    await tester.tap(find.text('Beklemede'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Kaydet'));
    await tester.tap(find.text('Kaydet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Bugünkü 2 iş gizlendi'), findsOneWidget);
    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect((await app.app.byName('Tez')).status, ProjectStatus.active);
    app.app.router.go('/today');
    await tester.pumpAndSettle();
    expect(find.text('Oku'), findsOneWidget);
    expect(find.text('Yaz'), findsOneWidget);
  });

  testWidgets('holding a project without a job today says nothing', (
    tester,
  ) async {
    final app = await ProjectsApp.launch(tester, seed: seedAllGroups);
    final tez = await app.byName('Tez');
    app.router.go('/projects/${tez.id}/edit');
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Beklemede'));
    await tester.tap(find.text('Beklemede'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Kaydet'));
    await tester.tap(find.text('Kaydet'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('gizlendi'), findsNothing);
    await tester.pumpAndSettle();
    expect((await app.byName('Tez')).status, ProjectStatus.onHold);
  });

  testWidgets('adding to a resting project says it will not show', (
    tester,
  ) async {
    await TodayApp.open(
      tester,
      seed: (a) async {
        await a.project('Bekleyen', status: ProjectStatus.onHold);
        await a.project('Uzak', status: ProjectStatus.someday);
        await a.project('Tez');
      },
    );
    await tester.tap(bySpokenLabel('Ekle').last);
    await tester.pumpAndSettle();
    await unfold(tester, 'Ayrıntılar');
    Future<void> pick(String from, String to) async {
      await tester.ensureVisible(find.text(from).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(from).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(to).last);
      await tester.pumpAndSettle();
    }

    const onHold = "Proje beklemede: Bugün'de görünmez";
    const someday = "Proje «Bir gün»de: Bugün'de görünmez";
    await pick('Gelen kutusu', 'Bekleyen');
    expect(note(onHold), findsOneWidget);
    // Folded up it still says so.
    await unfold(tester, 'Ayrıntılar');
    expect(note(onHold), findsOneWidget);
    await unfold(tester, 'Ayrıntılar');
    await pick('Bekleyen', 'Uzak');
    expect(note(someday), findsOneWidget);
    // A routine keeps its own days: it does show.
    await tester.ensureVisible(find.text('Tekrarla'));
    await tester.tap(find.text('Tekrarla'));
    await tester.pumpAndSettle();
    expect(find.textContaining("Bugün'de görünmez"), findsNothing);
    await tester.tap(find.text('Bugün').last);
    await tester.pumpAndSettle();
    await pick('Uzak', 'Tez');
    expect(find.textContaining("Bugün'de görünmez"), findsNothing);
  });

  testWidgets('editing a job of an archived project says so', (tester) async {
    late String id;
    final app = await TodayApp.open(
      tester,
      seed: (a) async {
        final p = await a.project('Eski', status: ProjectStatus.archived);
        id = (await a.tasks.create(title: 'Oku', projectId: p.id)).id;
      },
    );
    app.app.router.go('/task/$id');
    await tester.pumpAndSettle();
    expect(find.text("Proje arşivde: Bugün'de görünmez"), findsOneWidget);
  });
}
