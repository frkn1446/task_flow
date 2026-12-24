import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/widgets/widgets.dart';

import 'package:task_flow/features/projects/domain/project.dart';

import '../projects/projects_support.dart';
import 'inbox_support.dart';

void main() {
  group('the Inbox (ROADMAP 1.4.1)', () {
    testWidgets('the first line of Projeler opens the empty Gelen kutusu', (
      tester,
    ) async {
      await openInbox(tester);
      await tester.tap(find.text('Gelen kutusu'));
      await tester.pumpAndSettle();
      expect(find.text('Gelen kutusu boş'), findsOneWidget);
      expect(find.text('Toplu ekle'), findsOneWidget);

      // Back to the projects.
      await tester.tap(find.byType(AppIcon).first);
      await tester.pumpAndSettle();
      expect(find.text('Tez'), findsOneWidget);
      expect(find.text('Gelen kutusu boş'), findsNothing);
    });

    testWidgets('lists the open tasks without a project', (tester) async {
      final app = await openInbox(tester, inbox: const ['Süt al', 'Fatura']);
      final row = find.byKey(const ValueKey('inbox-row'));
      expect(
        find.descendant(of: row, matching: find.text('2')),
        findsOneWidget,
      );
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.text('Süt al'), findsOneWidget);
      expect(find.text('Fatura'), findsOneWidget);
      // The project page tasks are not here.
      expect(await inboxOf(app), hasLength(2));
    });

    testWidgets('ticking a task completes it and it leaves the list', (
      tester,
    ) async {
      final app = await openInbox(
        tester,
        inbox: const ['Süt al', 'Fatura'],
        showInbox: true,
      );
      await tester.tap(bySpokenLabel('Süt al'));
      await settleDb(tester);
      expect(find.text('Süt al'), findsNothing);
      expect(find.text('Fatura'), findsOneWidget);
      final done = (await inboxOf(app)).firstWhere((t) => t.title == 'Süt al');
      expect(done.isDone, isTrue);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('moves a task into a project, with Geri al', (tester) async {
      final app = await openInbox(
        tester,
        inbox: const ['Süt al'],
        showInbox: true,
      );
      await tester.tap(bySpokenLabel('Projeye taşı'));
      await tester.pumpAndSettle();
      expect(find.text('Hangi projeye?'), findsOneWidget);
      await tester.tap(find.text('Tez').last);
      await settleDb(tester);

      expect(find.text('Süt al'), findsNothing);
      expect(find.text('Tez projesine taşındı'), findsOneWidget);
      expect(await inboxOf(app), isEmpty);
      expect((await app.all()).map((t) => t.title), ['Süt al']);

      await tester.tap(find.text('Geri al'));
      await settleDb(tester);
      expect(await app.all(), isEmpty);
      expect((await inboxOf(app)).map((t) => t.title), ['Süt al']);
      expect(find.text('Süt al'), findsOneWidget);
    });

    testWidgets('a task moved to a project lands at its end', (tester) async {
      final app = await openInbox(
        tester,
        inbox: const ['Yeni'],
        showInbox: true,
      );
      await app.write(
        () => app.tasks.create(title: 'Eski', projectId: app.project.id),
      );
      await tester.tap(bySpokenLabel('Projeye taşı'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tez').last);
      await settleDb(tester);
      expect((await app.all()).map((t) => t.title), ['Eski', 'Yeni']);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('the picker leaves archived projects out', (tester) async {
      final app = await openInbox(
        tester,
        inbox: const ['Süt al'],
        showInbox: true,
      );
      await app.write(() async {
        final old = await app.app.repo.create(name: 'Eski proje');
        await app.app.repo.setStatus(old.id, ProjectStatus.archived);
      });
      await tester.tap(bySpokenLabel('Projeye taşı'));
      await tester.pumpAndSettle();
      expect(find.text('Tez'), findsWidgets);
      expect(find.text('Eski proje'), findsNothing);
    });

    testWidgets('the picker says so when there is no project', (tester) async {
      final app = await openInbox(
        tester,
        inbox: const ['Süt al'],
        showInbox: true,
      );
      await app.write(() => app.app.repo.softDelete(app.project.id));
      await tester.tap(bySpokenLabel('Projeye taşı'));
      await tester.pumpAndSettle();
      expect(find.text('Önce bir proje oluştur.'), findsOneWidget);
    });

    testWidgets('a tap opens the task page; Toplu ekle opens the paste page', (
      tester,
    ) async {
      await openInbox(tester, inbox: const ['Süt al'], showInbox: true);
      await tester.tap(find.text('Toplu ekle'));
      await tester.pumpAndSettle();
      expect(find.text('Planı yapıştır'), findsOneWidget);
      await tester.tap(bySpokenLabel('Geri'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Süt al'));
      await tester.pumpAndSettle();
      expect(find.text('Düzenle'), findsOneWidget);
    });

    testWidgets('the reorder and new-project buttons belong to projects', (
      tester,
    ) async {
      await openInbox(tester, showInbox: true);
      expect(find.text('Yeni proje'), findsNothing);
      expect(find.byType(AppButton), findsWidgets);
    });
  });
}
