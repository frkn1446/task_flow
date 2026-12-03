import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../today/today_support.dart';

void main() {
  Future<TodayApp> open(
    WidgetTester tester, {
    Future<void> Function(TodayApp app)? seed,
  }) => TodayApp.open(tester, location: '/trash', seed: seed);

  Future<void> deleted(TodayApp a, String title, {String? project}) async {
    final p = project == null ? null : await a.project(project);
    final t = await a.tasks.create(title: title, projectId: p?.id);
    await a.tasks.softDelete(t.id);
  }

  group('trash screen (ROADMAP 1.9.1)', () {
    testWidgets('empty: says so and how long things are kept', (tester) async {
      await open(tester);
      expect(find.text('Çöp kutusu boş'), findsOneWidget);
      expect(
        find.text('Sildiğin her şey burada 30 gün bekler.'),
        findsOneWidget,
      );
      expect(find.text('Boşalt'), findsNothing);
    });

    testWidgets('a deleted task shows its kind, project, day and days left', (
      tester,
    ) async {
      await open(tester, seed: (a) => deleted(a, 'Taslak', project: 'Tez'));
      expect(find.text('Taslak'), findsOneWidget);
      expect(
        find.text('Görev · Tez · bugün silindi · 30 gün kaldı'),
        findsOneWidget,
      );
    });

    testWidgets('Geri yükle brings it back and the row goes', (tester) async {
      final app = await open(tester, seed: (a) => deleted(a, 'Taslak'));
      await tester.tap(find.text('Geri yükle'));
      await tester.pumpAndSettle();
      expect(find.text('Çöp kutusu boş'), findsOneWidget);
      final back = await app.app.run(() => app.tasks.getDeleted());
      expect(back, isEmpty);
    });

    testWidgets('Kalıcı sil asks first, then removes for good', (tester) async {
      final app = await open(tester, seed: (a) => deleted(a, 'Taslak'));
      await tester.tap(find.text('Kalıcı sil'));
      await tester.pumpAndSettle();
      expect(find.text('Kalıcı silinsin mi?'), findsOneWidget);
      expect(find.text('"Taslak" geri getirilemez.'), findsOneWidget);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(find.text('Taslak'), findsOneWidget);
      await tester.tap(find.text('Kalıcı sil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kalıcı sil').last);
      await tester.pumpAndSettle();
      expect(find.text('Çöp kutusu boş'), findsOneWidget);
      expect(await app.app.run(() => app.tasks.getDeleted()), isEmpty);
    });

    testWidgets('Boşalt asks with the count, then clears everything', (
      tester,
    ) async {
      await open(
        tester,
        seed: (a) async {
          await deleted(a, 'Bir');
          await deleted(a, 'İki');
        },
      );
      await tester.tap(find.text('Boşalt'));
      await tester.pumpAndSettle();
      expect(
        find.text('2 öğe kalıcı olarak silinecek. Bu geri alınamaz.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Boşalt').last);
      await tester.pumpAndSettle();
      expect(find.text('Çöp kutusu boş'), findsOneWidget);
    });

    testWidgets('Ayarlar → Çöp kutusu opens it', (tester) async {
      final app = await TodayApp.open(
        tester,
        location: '/settings',
        size: const Size(400, 4200),
      );
      await tester.tap(find.text('Çöp kutusu'));
      await tester.pumpAndSettle();
      expect(app.topLocation, '/trash');
    });
  });
}
