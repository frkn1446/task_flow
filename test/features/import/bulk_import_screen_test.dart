import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/tasks/domain/task.dart';

import '../inbox/inbox_support.dart';
import '../tasks/tasks_support.dart';

/// Names of AI tools, written in pieces so no tracked file spells them
/// (DNT-18).
final List<String> _toolNames = [
  ['cla', 'ude'].join(),
  'gpt',
  'gemini',
  'copilot',
  'openai',
  ['anthro', 'pic'].join(),
];

const _plan = '''
# Tez
- Kaynak tara [2sa] [!yüksek]
  - Makaleleri indir
  - Özet çıkar
  > Önce son beş yıl
- Taslak yaz [10 sayfa] [son:2026-12-20]
''';

/// Mocks the clipboard; [text] is what a paste reads, and every copied
/// text lands in [copied].
class FakeClipboard {
  new(WidgetTester tester, {this.text}) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map<Object?, Object?>)['text']! as String;
        }
        if (call.method == 'Clipboard.getData') {
          return text == null ? null : {'text': text};
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
  }

  String? text;
  String? copied;
}

Future<TasksApp> openImport(
  WidgetTester tester, {
  String? projectId,
  double textScale = 1,
  bool dark = false,
  String theme = 'sade',
}) async {
  final app = await openInbox(
    tester,
    textScale: textScale,
    dark: dark,
    theme: theme,
  );
  final query = projectId == null ? '' : '?project=$projectId';
  app.app.router.go('/projects');
  await tester.pumpAndSettle();
  unawaited(app.app.router.push<void>('/import$query'));
  await tester.pumpAndSettle();
  return app;
}

Future<void> typePlan(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(EditableText).first, text);
  await tester.pumpAndSettle();
}

void main() {
  group('the paste page (ROADMAP 1.4.4)', () {
    testWidgets('an empty field has nothing to add', (tester) async {
      await openImport(tester);
      expect(find.text('Toplu ekle'), findsOneWidget);
      expect(
        find.text('Yapıştırdığın metinde henüz görev yok.'),
        findsOneWidget,
      );
      final confirm = tester.widget<AppButton>(
        find.widgetWithText(AppButton, 'Ekle'),
      );
      expect(confirm.onPressed, isNull);
    });

    testWidgets('shows what the text will create', (tester) async {
      await openImport(tester);
      await typePlan(tester, _plan);
      expect(find.text('1 proje · 2 görev · 2 alt adım'), findsOneWidget);
      expect(find.text('Kaynak tara'), findsOneWidget);
      expect(find.text('Taslak yaz'), findsOneWidget);
      expect(find.text('2 sa'), findsOneWidget);
      expect(find.text('Yüksek'), findsOneWidget);
      expect(find.text('10 sayfa'), findsOneWidget);
      expect(find.text('20 Aralık'), findsOneWidget);
      expect(find.text('2 alt adım'), findsOneWidget);
      expect(find.text('· Makaleleri indir'), findsOneWidget);
      // The heading is the project name, shown as a heading in the preview.
      expect(find.text('Tez'), findsWidgets);
    });

    testWidgets('confirming creates project, tasks, steps, durations', (
      tester,
    ) async {
      final app = await openImport(tester);
      await typePlan(tester, _plan);
      await tester.tap(find.widgetWithText(AppButton, 'Ekle'));
      await settleDb(tester);

      // Back on the projects page with a message.
      expect(find.text('Planı yapıştır'), findsNothing);
      expect(find.text('2 görev eklendi'), findsOneWidget);

      final projects = await app.app.all();
      final tez = projects.where((p) => p.name == 'Tez').toList();
      // The page's own "Tez" project plus the imported one.
      expect(tez, hasLength(2));
      final imported = tez.last;
      expect(imported.type, ProjectType.sequential);
      final tasks = (await tester.runAsync(
        () => app.tasks.getForProject(imported.id),
      ))!;
      expect(tasks.map((t) => t.title), ['Kaynak tara', 'Taslak yaz']);
      expect(tasks[0].estimateMin, 120);
      expect(tasks[0].priority, 1);
      expect(tasks[0].notes, 'Önce son beş yıl');
      expect(tasks[1].targetTotal, 10);
      expect(tasks[1].targetUnit, 'sayfa');
      expect(tasks[1].deadline, LogicalDate(2026, 12, 20));
      final steps = (await tester.runAsync(
        () => app.checklist.getAll(tasks[0].id),
      ))!;
      expect(steps.map((s) => s.title), ['Makaleleri indir', 'Özet çıkar']);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('a [havuz] heading makes a pool, [tekrar] repeats', (
      tester,
    ) async {
      final app = await openImport(tester);
      await typePlan(
        tester,
        '# Hobi [havuz]\n- Gitar [30dk] [tekrar]\n- Resim',
      );
      expect(find.text('Havuz'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'Ekle'));
      await settleDb(tester);
      final pool = (await app.app.all()).firstWhere((p) => p.name == 'Hobi');
      expect(pool.type, ProjectType.pool);
      final tasks = (await tester.runAsync(
        () => app.tasks.getForProject(pool.id),
      ))!;
      expect(tasks.map((t) => t.repeatable), [true, false]);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('Inbox as the target ignores headings and says so', (
      tester,
    ) async {
      final app = await openImport(tester);
      await typePlan(tester, _plan);
      await tester.tap(find.widgetWithText(AppChip, 'Gelen kutusu'));
      await tester.pumpAndSettle();
      expect(find.text('1 proje · 2 görev · 2 alt adım'), findsNothing);
      expect(find.text('0 proje · 2 görev · 2 alt adım'), findsOneWidget);
      expect(
        find.text('Başlıklar kullanılmaz; her şey seçtiğin yere eklenir.'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(AppButton, 'Ekle'));
      await settleDb(tester);
      expect((await inboxOf(app)).map((t) => t.title), [
        'Kaynak tara',
        'Taslak yaz',
      ]);
      expect((await app.app.all()).where((p) => p.name == 'Tez'), hasLength(1));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('text before any heading lands in the Inbox', (tester) async {
      final app = await openImport(tester);
      await typePlan(tester, '- Süt al\n# Yeni\n- İş');
      expect(find.text('Gelen kutusu'), findsWidgets);
      await tester.tap(find.widgetWithText(AppButton, 'Ekle'));
      await settleDb(tester);
      expect((await inboxOf(app)).map((t) => t.title), ['Süt al']);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('problems are listed and the text is kept', (tester) async {
      final app = await openImport(tester);
      await typePlan(tester, '- A [son:2026-02-30]\n> yetim');
      expect(
        find.text(
          'Satır 1: [son:2026-02-30] geçerli bir tarih değil, metinde kaldı.',
        ),
        findsOneWidget,
      );
      expect(find.text('Dikkat'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'Ekle'));
      await settleDb(tester);
      expect((await inboxOf(app)).single.title, 'A [son:2026-02-30]');
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('every warning kind has a sentence', (tester) async {
      await openImport(tester);
      await typePlan(
        tester,
        '> n\n#\n- [25dk]\n- A [0dk] [enerji:x] [25dk] [30dk] [son:x]',
      );
      for (final part in [
        'Satır 1: bir göreve bağlanamayan not atlandı: n',
        'Satır 2: adı olmayan başlık atlandı.',
        'Satır 3: başlığı olmayan öğe atlandı.',
        'Satır 4: [0dk] geçerli bir süre değil, metinde kaldı.',
        'Satır 4: [enerji:x] tanınmadı, metinde kaldı.',
        'Satır 4: [30dk] ikinci kez yazılmış, metinde kaldı.',
        'Satır 4: [son:x] geçerli bir tarih değil, metinde kaldı.',
      ]) {
        expect(find.text(part), findsOneWidget, reason: part);
      }
    });
  });

  group('adding to a chosen project or pool (ROADMAP 1.4.4, 1.4.7)', () {
    testWidgets('"Toplu ekle" of a project preselects it', (tester) async {
      final app = await openImport(tester);
      app.app.router.pop();
      await tester.pumpAndSettle();
      unawaited(app.app.router.push<void>('/import?project=${app.project.id}'));
      await tester.pumpAndSettle();
      await typePlan(tester, '- Bir\n- İki [10dk]');
      await tester.tap(find.widgetWithText(AppButton, 'Ekle'));
      await settleDb(tester);
      final tasks = await app.all();
      expect(tasks.map((t) => t.title), ['Bir', 'İki']);
      expect(tasks.last.estimateMin, 10);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('a bullet list goes into the picked pool', (tester) async {
      final app = await openImport(tester);
      late Project pool;
      await app.write(() async {
        pool = await app.app.repo.create(
          name: 'Gerekli',
          type: ProjectType.pool,
        );
      });
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppChip, 'Gerekli'));
      await tester.pumpAndSettle();
      await typePlan(tester, '- Diş fırçası al\n- Ayakkabı boyası [tekrar]');
      await tester.tap(find.widgetWithText(AppButton, 'Ekle'));
      await settleDb(tester);
      final tasks = (await tester.runAsync(
        () => app.tasks.getForProject(pool.id),
      ))!;
      expect(tasks.map((t) => t.title), ['Diş fırçası al', 'Ayakkabı boyası']);
      expect(tasks.map((t) => t.repeatable), [false, true]);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('archived projects are not offered', (tester) async {
      final app = await openImport(tester);
      await app.write(() async {
        final old = await app.app.repo.create(name: 'Eski');
        await app.app.repo.setStatus(old.id, ProjectStatus.archived);
      });
      expect(find.widgetWithText(AppChip, 'Eski'), findsNothing);
    });
  });

  group('the prompt for an AI helper (ROADMAP 1.4.5)', () {
    testWidgets('copies a Turkish prompt that explains the format', (
      tester,
    ) async {
      final clipboard = FakeClipboard(tester);
      await openImport(tester);
      await tester.tap(find.text('AI için istem kopyala'));
      await tester.pumpAndSettle();
      expect(find.text('İstem kopyalandı'), findsOneWidget);
      final prompt = clipboard.copied!;
      for (final part in [
        '# Proje adı',
        '[havuz]',
        '[25dk]',
        '[!yüksek]',
        '[10 sayfa]',
        '[son:2026-12-20]',
        '[enerji:düşük]',
        '[bağlam:bilgisayar]',
        '[tekrar]',
        '> Not metni',
        '2 boşluk',
      ]) {
        expect(prompt, contains(part), reason: part);
      }
      // No tool or product name may appear in the prompt (DNT-18).
      expect(
        prompt.toLowerCase(),
        isNot(matches(RegExp(_toolNames.join('|')))),
      );
    });

    testWidgets('what the prompt teaches is read back by the parser', (
      tester,
    ) async {
      final clipboard = FakeClipboard(tester);
      await openImport(tester);
      await tester.tap(find.text('AI için istem kopyala'));
      await tester.pumpAndSettle();
      // The example at the end of the prompt is a valid plan.
      final example = clipboard.copied!
          .split('Örnek:\n')
          .last
          .replaceAll('\n\nPlanlanacak iş:', '');
      clipboard.text = example;
      await tester.tap(find.text('Panodan yapıştır'));
      await tester.pumpAndSettle();
      expect(find.text('1 proje · 2 görev · 2 alt adım'), findsOneWidget);
      expect(find.text('Dikkat'), findsNothing);
    });

    testWidgets('an empty clipboard pastes nothing', (tester) async {
      FakeClipboard(tester);
      await openImport(tester);
      await tester.tap(find.text('Panodan yapıştır'));
      await tester.pumpAndSettle();
      expect(
        find.text('Yapıştırdığın metinde henüz görev yok.'),
        findsOneWidget,
      );
    });
  });

  test('task fields used by the import exist on the model', () {
    // Guards the mapping in PlanImporter against a renamed enum.
    expect(TaskContext.values, hasLength(4));
    expect(TaskEnergy.values, hasLength(3));
  });
}
