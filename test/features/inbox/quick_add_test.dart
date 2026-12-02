import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/widgets/widgets.dart';

import 'inbox_support.dart';

void main() {
  group('quick add (ROADMAP 1.4.2)', () {
    Future<void> openSheet(WidgetTester tester) async {
      await tester.tap(find.byType(AddFab));
      await tester.pumpAndSettle();
      expect(find.text('Hızlı ekle'), findsOneWidget);
    }

    testWidgets('a blank title asks for a name and adds nothing', (
      tester,
    ) async {
      final app = await openInbox(tester);
      await openSheet(tester);
      await tester.tap(find.text('Ekle'));
      await tester.pumpAndSettle();
      expect(find.text('Bir ad yaz'), findsOneWidget);
      expect(await inboxOf(app), isEmpty);

      // Typing clears the message.
      await tester.enterText(find.byType(EditableText).first, 'a');
      await tester.pumpAndSettle();
      expect(find.text('Bir ad yaz'), findsNothing);
    });

    testWidgets('one line goes to the Inbox with Geri al', (tester) async {
      final app = await openInbox(tester);
      await openSheet(tester);
      await tester.enterText(find.byType(EditableText).first, '  Süt al ');
      await tester.tap(find.text('Ekle'));
      await settleDb(tester);

      expect(find.text('Hızlı ekle'), findsNothing);
      expect(find.text("Inbox'a eklendi"), findsOneWidget);
      final tasks = await inboxOf(app);
      expect(tasks.map((t) => t.title), ['Süt al']);
      expect(tasks.single.estimateMin, isNull);
      expect(tasks.single.plannedDate, isNull);

      await tester.tap(find.text('Geri al'));
      await settleDb(tester);
      expect(await inboxOf(app), isEmpty);
    });

    testWidgets('Enter on the keyboard adds too', (tester) async {
      final app = await openInbox(tester);
      await openSheet(tester);
      await tester.enterText(find.byType(EditableText).first, 'Hızlı');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settleDb(tester);
      expect((await inboxOf(app)).map((t) => t.title), ['Hızlı']);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('chips set duration, project, day and priority', (
      tester,
    ) async {
      final app = await openInbox(tester);
      await openSheet(tester);
      await tester.enterText(find.byType(EditableText).first, 'Rapor');

      await tester.tap(find.text('Süre'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('25 dk'));
      await tester.pumpAndSettle();
      expect(find.text('25 dk'), findsOneWidget);

      await tester.tap(find.text('Proje'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tez').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tarih'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yarın'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Öncelik'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yüksek'));
      await tester.pumpAndSettle();
      expect(find.text('Yüksek'), findsOneWidget);

      await tester.tap(find.text('Ekle'));
      await settleDb(tester);

      final task = (await app.all()).single;
      expect(task.title, 'Rapor');
      expect(task.estimateMin, 25);
      expect(task.priority, 1);
      final today = LogicalDate.fromDateTime(app.app.harness.clock.now());
      expect(task.plannedDate, today.addDays(1));
      expect(find.text('Tez projesine eklendi'), findsOneWidget);
      expect(await inboxOf(app), isEmpty);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('a chosen value can be changed back to nothing', (
      tester,
    ) async {
      final app = await openInbox(tester);
      await openSheet(tester);
      await tester.enterText(find.byType(EditableText).first, 'İş');
      await tester.tap(find.text('Süre'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('25 dk'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('25 dk'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Süreyi kaldır'));
      await tester.pumpAndSettle();
      expect(find.text('Süre'), findsOneWidget);

      await tester.tap(find.text('Öncelik'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Orta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Orta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yok'));
      await tester.pumpAndSettle();
      expect(find.text('Öncelik'), findsOneWidget);

      await tester.tap(find.text('Proje'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tez').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppChip, 'Tez'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Inbox').last);
      await tester.pumpAndSettle();
      expect(find.text('Proje'), findsOneWidget);

      await tester.tap(find.text('Ekle'));
      await settleDb(tester);
      final task = (await inboxOf(app)).single;
      expect(task.estimateMin, isNull);
      expect(task.priority, isNull);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('the day choices: today, weekend, next week', (tester) async {
      final app = await openInbox(tester);
      final today = LogicalDate.fromDateTime(app.app.harness.clock.now());
      final expected = <String, LogicalDate>{
        'Bugün': today,
        'Hafta sonu': today.addDays((DateTime.saturday - today.weekday) % 7),
        'Haftaya (Pazartesi)': today.addDays(8 - today.weekday),
      };
      for (final MapEntry(key: label, value: day) in expected.entries) {
        await openSheet(tester);
        await tester.enterText(find.byType(EditableText).first, 'iş $label');
        await tester.tap(find.text('Tarih'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ekle'));
        await settleDb(tester);
        final task = (await inboxOf(app))
            .firstWhere((t) => t.title == 'iş $label');
        expect(task.plannedDate, day, reason: label);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('"Daha fazla" adds the task and opens its page', (
      tester,
    ) async {
      final app = await openInbox(tester);
      await openSheet(tester);
      await tester.tap(find.text('Daha fazla'));
      await tester.pumpAndSettle();
      // Needs a title first.
      expect(find.text('Bir ad yaz'), findsOneWidget);
      await tester.enterText(find.byType(EditableText).first, 'Ayrıntılı');
      await tester.tap(find.text('Daha fazla'));
      await settleDb(tester);
      expect(find.text('Başlık'), findsOneWidget);
      expect((await inboxOf(app)).map((t) => t.title), ['Ayrıntılı']);
    });

    testWidgets('"Toplu" leads to the paste page', (tester) async {
      await openInbox(tester);
      await openSheet(tester);
      await tester.tap(find.text('Toplu'));
      await tester.pumpAndSettle();
      expect(find.text('Hızlı ekle'), findsNothing);
      expect(find.text('Planı yapıştır'), findsOneWidget);
    });
  });
}
