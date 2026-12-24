// The one add sheet (DNT-34 E): a name and "Kaydet" is a task for today, a
// routine for every day takes three taps.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/calendar/presentation/calendar_providers.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';

import '../features/projects/projects_support.dart';
import '../features/today/today_support.dart';

const Key _name = ValueKey('job-name');
const Key _save = ValueKey('job-save');

Future<TodayApp> _open(WidgetTester tester) => TodayApp.open(
  tester,
  size: const Size(400, 1000),
  seed: (a) async => await a.project('Tez'),
);

Finder _field(Key key) =>
    find.descendant(of: find.byKey(key), matching: find.byType(EditableText));

/// Taps and counts; the keyboard is not a tap.
class _Finger {
  new(this.tester);

  final WidgetTester tester;
  int taps = 0;

  Future<void> tap(Finder finder) async {
    taps++;
    await tester.ensureVisible(finder.first);
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }
}

Future<List<Task>> _tasks(TodayApp app) async =>
    app.app.container.read(allTasksProvider).value!;

Future<List<Routine>> _routines(TodayApp app) =>
    app.app.run(() => app.routines.getAll());

Future<void> _letUndoGo(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a name and Kaydet: a task for today, and nothing else opens', (
    tester,
  ) async {
    final app = await _open(tester);
    final finger = _Finger(tester);
    await finger.tap(find.byType(AddFab));
    // Only three questions are open; nobody asks "task or routine".
    expect(find.text('Ne zaman'), findsOneWidget);
    expect(find.text('Süre'), findsOneWidget);
    expect(find.text('Ayrıntılar'), findsOneWidget);
    for (final hidden in ['Saat', 'Proje', 'Adımlar', 'Not', 'Tür', 'Pzt']) {
      expect(find.text(hidden), findsNothing, reason: hidden);
    }
    await tester.enterText(_field(_name), '  Süt al ');
    await finger.tap(find.byKey(_save));

    expect(finger.taps, 2);
    expect(find.byKey(_name), findsNothing);
    final task = (await _tasks(app)).single;
    expect(task.title, 'Süt al');
    expect(task.plannedDate, testDay);
    expect(task.projectId, isNull);
    expect(task.estimateMin, isNull);
    expect(find.text('Süt al'), findsOneWidget); // on Bugün
    expect(find.text('«Süt al» eklendi'), findsOneWidget);

    await finger.tap(find.text('Geri al'));
    expect(await _tasks(app), isEmpty);
  });

  testWidgets('"done" on the keyboard saves as well', (tester) async {
    final app = await _open(tester);
    await tester.tap(find.byType(AddFab));
    await tester.pumpAndSettle();
    await tester.enterText(_field(_name), 'Ekmek');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect((await _tasks(app)).single.title, 'Ekmek');
    await _letUndoGo(tester);
  });

  testWidgets('a routine for every day takes three taps', (tester) async {
    final app = await _open(tester);
    final finger = _Finger(tester);
    await finger.tap(find.byType(AddFab));
    await tester.enterText(_field(_name), 'Su iç');
    await finger.tap(find.text('Tekrarla'));
    await finger.tap(find.byKey(_save));

    expect(finger.taps, lessThanOrEqualTo(3));
    final routine = (await _routines(app)).single;
    expect(routine.title, 'Su iç');
    expect(routine.rule, const RecurrenceRule.daily());
    expect(routine.kind, RoutineKind.single);
    expect(routine.startDate, testDay);
    expect(await _tasks(app), isEmpty);
    expect(find.text('Su iç'), findsOneWidget); // on Bugün
    await finger.tap(find.text('Geri al'));
    expect(await _routines(app), isEmpty);
  });

  testWidgets('Tekrarla shows the week with every day chosen', (tester) async {
    final app = await _open(tester);
    final finger = _Finger(tester);
    await finger.tap(find.byType(AddFab));
    await tester.enterText(_field(_name), 'Koşu');
    await finger.tap(find.text('Tekrarla'));
    for (final day in ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz']) {
      expect(find.text(day), findsOneWidget);
    }
    // Everything off: it says why it does not save.
    for (var d = 1; d <= 7; d++) {
      await finger.tap(find.byKey(ValueKey('day:$d')));
    }
    await finger.tap(find.byKey(_save));
    expect(find.text('En az bir gün seç'), findsOneWidget);
    await finger.tap(find.byKey(const ValueKey('day:1')));
    await finger.tap(find.byKey(const ValueKey('day:4')));
    expect(find.text('En az bir gün seç'), findsNothing);
    await finger.tap(find.byKey(_save));
    expect((await _routines(app)).single.rule, RecurrenceRule.weekly([1, 4]));
    await _letUndoGo(tester);
  });

  testWidgets('Sonra goes to the Inbox, or to the chosen project', (
    tester,
  ) async {
    final app = await _open(tester);
    final finger = _Finger(tester);
    await finger.tap(find.byType(AddFab));
    await tester.enterText(_field(_name), 'Fikir');
    await finger.tap(find.text('Sonra'));
    await finger.tap(find.byKey(_save));
    var task = (await _tasks(app)).single;
    expect((task.plannedDate, task.projectId), (null, null));
    await _letUndoGo(tester);

    await finger.tap(find.byType(AddFab));
    await tester.enterText(_field(_name), 'Taslak');
    await finger.tap(find.text('Sonra'));
    await finger.tap(find.text('Ayrıntılar'));
    // No day, no hour.
    expect(find.text('Saat'), findsNothing);
    await finger.tap(find.text('Gelen kutusu'));
    await finger.tap(find.text('Tez').last);
    await finger.tap(find.byKey(_save));
    task = (await _tasks(app)).firstWhere((t) => t.title == 'Taslak');
    expect(task.projectId, isNotNull);
    await _letUndoGo(tester);
  });

  testWidgets('duration: none, a quick one, or typed', (tester) async {
    final app = await _open(tester);
    final finger = _Finger(tester);
    await finger.tap(find.byType(AddFab));
    await tester.enterText(_field(_name), 'Rapor');
    for (final chip in ['Yok', '10 dk', '25 dk', '45 dk', '1 sa', 'Özel']) {
      expect(find.text(chip), findsOneWidget, reason: chip);
    }
    await finger.tap(find.text('Özel'));
    await tester.enterText(_field(const ValueKey('job-minutes')), '0');
    await finger.tap(find.text('Tamam'));
    expect(find.text('1 ile 720 arası bir sayı yaz'), findsOneWidget);
    await tester.enterText(_field(const ValueKey('job-minutes')), '35');
    await finger.tap(find.text('Tamam'));
    expect(find.text('35 dk'), findsOneWidget);
    await finger.tap(find.byKey(_save));
    expect((await _tasks(app)).single.estimateMin, 35);
    await _letUndoGo(tester);
  });

  testWidgets('details: hour, steps and note; with repeat it is stepped', (
    tester,
  ) async {
    final app = await _open(tester);
    final finger = _Finger(tester);
    Future<void> fill(String name) async {
      await finger.tap(find.byType(AddFab));
      await tester.enterText(_field(_name), name);
      await finger.tap(find.text('Ayrıntılar'));
      await tester.enterText(_field(const ValueKey('job-time')), '14:30');
      await tester.enterText(
        _field(const ValueKey('job-steps')),
        'bir\n\n iki \nüç',
      );
      await tester.enterText(_field(const ValueKey('job-note')), 'dikkat');
      await tester.pumpAndSettle();
    }

    await fill('Toplantı');
    await finger.tap(find.byKey(_save));
    final task = (await _tasks(app)).single;
    expect(task.notes, 'dikkat');
    final steps = await app.app.run(
      () => app.app.container.read(checklistRepositoryProvider).getAll(task.id),
    );
    expect(steps.map((s) => s.title), ['bir', 'iki', 'üç']);
    expect(app.app.container.read(taskTimesProvider), {task.id: 14 * 60 + 30});
    expect(find.textContaining('14:30'), findsOneWidget);
    await _letUndoGo(tester);

    await fill('Sabah');
    await finger.tap(find.text('Tekrarla'));
    await finger.tap(find.byKey(_save));
    final routine = (await _routines(app)).single;
    expect(routine.kind, RoutineKind.chain);
    expect((routine.timeMode, routine.exactTime), (TimeMode.exact, 870));
    expect(routine.remind, isTrue);
    expect(routine.notes, 'dikkat');
    final chain = await app.app.run(() => app.routines.getSteps(routine.id));
    expect(chain.map((s) => s.title), ['bir', 'iki', 'üç']);
    await _letUndoGo(tester);
  });

  testWidgets('a missing name or a wrong hour is pointed out', (tester) async {
    final app = await _open(tester);
    final finger = _Finger(tester);
    await finger.tap(find.byType(AddFab));
    await finger.tap(find.byKey(_save));
    expect(find.text('Bir ad yaz'), findsOneWidget);
    await tester.enterText(_field(_name), 'x');
    await tester.pumpAndSettle();
    expect(find.text('Bir ad yaz'), findsNothing);
    await finger.tap(find.text('Ayrıntılar'));
    await tester.enterText(_field(const ValueKey('job-time')), '25:00');
    await finger.tap(find.byKey(_save));
    expect(find.text('Saati 14:30 gibi yaz'), findsOneWidget);
    expect(await _tasks(app), isEmpty);
  });

  testWidgets('"Yeni rutin" is the same sheet with Tekrarla chosen', (
    tester,
  ) async {
    await ProjectsApp.launch(tester, location: '/projects?view=routines');
    await tester.tap(find.text('Rutinler').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yeni rutin').first);
    await tester.pumpAndSettle();
    expect(find.byKey(_name), findsOneWidget);
    expect(find.text('Pzt'), findsOneWidget);
  });
}
