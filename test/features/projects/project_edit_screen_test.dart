import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/features/projects/domain/project.dart';

import 'projects_support.dart';

/// The text field labelled [label] (its caption sits right above it).
Finder fieldBelow(String label) => find.descendant(
  of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
  matching: find.byType(EditableText),
);

Future<ProjectsApp> openEdit(WidgetTester tester, String name) async {
  final app = await ProjectsApp.launch(tester, seed: seedAllGroups);
  await tester.longPress(find.text(name));
  await tester.pumpAndSettle();
  return app;
}

Future<void> scrollTo(
  WidgetTester tester,
  Finder target, {
  double delta = 120,
}) async {
  await tester.scrollUntilVisible(
    target,
    delta,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  group('edit (ROADMAP 1.1.3)', () {
    testWidgets('loads every field of the project', (tester) async {
      await ProjectsApp.launch(
        tester,
        // Tall enough to build the whole (lazy) form at once.
        size: const Size(400, 2400),
        seed: (repo) async {
          await repo.create(
            name: 'Tez',
            description: 'Uzun açıklama',
            category: 'Okul',
            emoji: '📚',
            deadline: LogicalDate(2026, 12, 15),
            targetUnit: 'sayfa',
            targetTotal: 250,
          );
        },
      );
      await tester.longPress(find.textContaining('Tez'));
      await tester.pumpAndSettle();
      expect(find.text('Projeyi düzenle'), findsOneWidget);

      for (final text in [
        'Tez',
        'Uzun açıklama',
        'Okul',
        '📚',
        'sayfa',
        '250',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.text('15 Aralık'), findsOneWidget);
    });

    testWidgets('editing and saving changes the project', (tester) async {
      final app = await openEdit(tester, 'Tez');
      await tester.enterText(fieldBelow('Ad'), 'Doktora tezi');
      await tester.enterText(fieldBelow('Kategori'), 'Okul');
      await tester.tap(find.text('Serbest'));
      await tester.pumpAndSettle();
      await tester.tap(bySpokenLabel('Renk 5'));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Kaydet'));
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();

      expect(find.text('Projeyi düzenle'), findsNothing);
      expect(find.text('Doktora tezi'), findsOneWidget);
      final saved = await app.byName('Doktora tezi');
      expect(saved.category, 'Okul');
      expect(saved.type, ProjectType.parallel);
      expect(saved.color, 4);
    });

    testWidgets('a blank name is refused and nothing is saved', (tester) async {
      final app = await openEdit(tester, 'Tez');
      await tester.enterText(fieldBelow('Ad'), '  ');
      await scrollTo(tester, find.text('Kaydet'));
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Bir ad yazman gerekiyor'), delta: -200);
      expect(find.text('Bir ad yazman gerekiyor'), findsOneWidget);
      expect(find.text('Projeyi düzenle'), findsOneWidget);
      expect((await app.all()).any((p) => p.name == 'Tez'), isTrue);
    });

    testWidgets('an unusable target amount is refused', (tester) async {
      final app = await openEdit(tester, 'Tez');
      await scrollTo(tester, find.text('Toplam miktar'));
      await tester.enterText(fieldBelow('Toplam miktar'), 'abc');
      await scrollTo(tester, find.text('Kaydet'));
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Geçerli bir sayı yaz'), delta: -120);
      expect(find.text('Geçerli bir sayı yaz'), findsOneWidget);
      expect((await app.byName('Tez')).targetTotal, isNull);

      // A comma decimal and a blank field are both fine.
      await scrollTo(tester, find.text('Toplam miktar'));
      await tester.enterText(fieldBelow('Toplam miktar'), '12,5');
      await scrollTo(tester, find.text('Kaydet'));
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect((await app.byName('Tez')).targetTotal, 12.5);
    });

    testWidgets('the pick mode appears for pools only', (tester) async {
      final app = await openEdit(tester, 'Hobi');
      expect(find.text('Seçim'), findsOneWidget);
      await tester.tap(find.text('Rastgele'));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Kaydet'));
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect((await app.byName('Hobi')).poolPick, PoolPick.random);

      await tester.longPress(find.text('Hobi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sıralı'));
      await tester.pumpAndSettle();
      expect(find.text('Seçim'), findsNothing);
    });

    testWidgets('a project that is gone says so', (tester) async {
      final app = await ProjectsApp.launch(tester);
      unawaited(app.router.push<void>('/projects/missing/edit'));
      await tester.pumpAndSettle();
      expect(find.text('Bu proje artık yok'), findsOneWidget);
    });

    testWidgets('the back arrow returns without saving', (tester) async {
      final app = await openEdit(tester, 'Tez');
      await tester.enterText(fieldBelow('Ad'), 'Başka');
      await tester.tap(bySpokenLabel('Geri'));
      await tester.pumpAndSettle();
      expect(find.text('Projeyi düzenle'), findsNothing);
      expect((await app.all()).any((p) => p.name == 'Tez'), isTrue);
    });
  });

  group('status and archive (ROADMAP 1.1.5)', () {
    testWidgets('archiving from the edit page moves it to the archive', (
      tester,
    ) async {
      final app = await openEdit(tester, 'Tez');
      await tester.tap(find.text('Arşiv'));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Kaydet'));
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect((await app.byName('Tez')).isArchived, isTrue);
      // The archive group is collapsed, so the card is not listed.
      expect(find.text('Tez'), findsNothing);
      expect(sectionHeader('Arşiv'), findsOneWidget);
    });

    testWidgets('an archived project can be made active again', (tester) async {
      final app = await ProjectsApp.launch(tester, seed: seedAllGroups);
      await tester.tap(bySpokenLabel('Aç'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eski'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aktif').last);
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Kaydet'));
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect((await app.byName('Eski')).status, ProjectStatus.active);
    });
  });

  group('deadline picker', () {
    testWidgets('picks a day and saves it', (tester) async {
      final app = await openEdit(tester, 'Bekleyen');
      await scrollTo(tester, find.text('Yok'));
      await tester.tap(find.text('Yok'));
      await tester.pumpAndSettle();
      expect(find.text('Aralık 2026'), findsOneWidget);
      await tester.tap(find.text('20'));
      await tester.pumpAndSettle();
      expect(find.text('20 Aralık'), findsOneWidget);
      await scrollTo(tester, find.text('Kaydet'));
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(
        (await app.byName('Bekleyen')).deadline,
        LogicalDate(2026, 12, 20),
      );
    });

    testWidgets('clearing the date removes the deadline', (tester) async {
      final app = await openEdit(tester, 'Tez');
      await scrollTo(tester, find.text('15 Aralık'));
      await tester.tap(find.text('15 Aralık'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Temizle'));
      await tester.pumpAndSettle();
      expect(find.text('Yok'), findsOneWidget);
      await scrollTo(tester, find.text('Kaydet'));
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect((await app.byName('Tez')).deadline, isNull);
    });
  });

  group('delete to the trash (ROADMAP 1.1.6)', () {
    testWidgets('asks first; cancelling keeps the project', (tester) async {
      final app = await openEdit(tester, 'Tez');
      await scrollTo(tester, find.text('Projeyi sil'));
      await tester.tap(find.text('Projeyi sil'));
      await tester.pumpAndSettle();
      expect(find.text('Proje silinsin mi?'), findsOneWidget);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(find.text('Projeyi düzenle'), findsOneWidget);
      expect((await app.all()).any((p) => p.name == 'Tez'), isTrue);
    });

    testWidgets('delete moves it to the trash; undo brings it back', (
      tester,
    ) async {
      final app = await openEdit(tester, 'Tez');
      await scrollTo(tester, find.text('Projeyi sil'));
      await tester.tap(find.text('Projeyi sil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Projeyi sil').last);
      await tester.pumpAndSettle();

      expect(find.text('Projeyi düzenle'), findsNothing);
      expect(find.text('Tez'), findsNothing);
      expect(find.text('Proje silindi'), findsOneWidget);
      expect((await app.all()).any((p) => p.name == 'Tez'), isFalse);
      expect((await tester.runAsync(app.repo.getDeleted))!.map((p) => p.name), [
        'Tez',
      ]);

      await tester.tap(find.text('Geri al'));
      await tester.pumpAndSettle();
      expect(find.text('Tez'), findsOneWidget);
      expect((await app.all()).any((p) => p.name == 'Tez'), isTrue);
    });
  });
}
