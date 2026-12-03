import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/features/routines/domain/routine.dart';

import '../today/today_support.dart';

void main() {
  Future<TodayApp> open(WidgetTester tester) => TodayApp.open(
    tester,
    location: '/search',
    seed: (a) async {
      final p = await a.project('İstanbul planı');
      await a.tasks.create(
        title: 'Otel ara',
        projectId: p.id,
        notes: 'Taksim yakını',
        estimateMin: 15,
        priority: 1,
      );
      await a.tasks.create(
        title: 'Bilet al',
        projectId: p.id,
        estimateMin: 60,
        deadline: LogicalDate(2026, 11, 28),
      );
      await a.tasks.create(title: 'Çamaşır', estimateMin: 30);
      final done = await a.tasks.create(title: 'Pasaport yenile');
      await a.tasks.complete(done.id);
      await a.routines.create(
        title: 'Sabah yürüyüşü',
        kind: RoutineKind.single,
        startDate: testDay,
      );
    },
  );

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(EditableText).first, text);
    await tester.pumpAndSettle();
  }

  group('search (ROADMAP 1.9.3, 1.9.4)', () {
    testWidgets('nothing typed: a hint', (tester) async {
      await open(tester);
      expect(find.text('Bir şey yaz ya da süz'), findsOneWidget);
    });

    testWidgets('"istanbul" finds "İstanbul planı" and its tasks', (
      tester,
    ) async {
      await open(tester);
      await type(tester, 'istanbul');
      expect(find.text('3 sonuç'), findsOneWidget);
      expect(find.text('İstanbul planı'), findsOneWidget);
      expect(find.text('Otel ara'), findsOneWidget);
      expect(find.text('Çamaşır'), findsNothing);
    });

    testWidgets('notes are searched', (tester) async {
      await open(tester);
      await type(tester, 'taksim');
      expect(find.text('Otel ara'), findsOneWidget);
      expect(find.text('1 sonuç'), findsOneWidget);
    });

    testWidgets('nothing matches: says so', (tester) async {
      await open(tester);
      await type(tester, 'zzzz');
      expect(find.text('Eşleşen bir şey yok'), findsOneWidget);
    });

    testWidgets('filters narrow to tasks without any text', (tester) async {
      await open(tester);
      await tester.tap(find.text('≤ 30 dk'));
      await tester.pumpAndSettle();
      expect(find.text('2 sonuç'), findsOneWidget);
      expect(find.text('Otel ara'), findsOneWidget);
      expect(find.text('Çamaşır'), findsOneWidget);
      await tester.tap(find.text('Yüksek'));
      await tester.pumpAndSettle();
      expect(find.text('1 sonuç'), findsOneWidget);
      expect(find.text('Çamaşır'), findsNothing);
      await tester.tap(find.text('Süzgeçleri temizle'));
      await tester.pumpAndSettle();
      expect(find.text('Bir şey yaz ya da süz'), findsOneWidget);
    });

    testWidgets('status and deadline filters', (tester) async {
      await open(tester);
      await tester.tap(find.text('Tamamlanan'));
      await tester.pumpAndSettle();
      expect(find.text('Pasaport yenile'), findsOneWidget);
      expect(find.text('1 sonuç'), findsOneWidget);
      await tester.tap(find.text('Tamamlanan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gecikmiş'));
      await tester.pumpAndSettle();
      expect(find.text('Bilet al'), findsOneWidget);
      expect(find.text('1 sonuç'), findsOneWidget);
    });

    testWidgets('a result opens its page', (tester) async {
      final app = await open(tester);
      await type(tester, 'çamaşır');
      await tester.tap(find.text('Çamaşır'));
      await tester.pumpAndSettle();
      expect(app.topLocation, startsWith('/task/'));
    });
  });
}
