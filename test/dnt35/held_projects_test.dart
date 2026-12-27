import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/db/db.dart' show ProjectsCompanion;
import 'package:task_flow/core/engines/notification_plan/notification_plan.dart';
import 'package:task_flow/core/engines/today_builder/today_builder.dart';
import 'package:task_flow/features/calendar/presentation/calendar_providers.dart';
import 'package:task_flow/features/calendar/presentation/day_info_provider.dart';
import 'package:task_flow/features/planning/presentation/plan_sync_providers.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/stats/presentation/stats_providers.dart';
import 'package:task_flow/features/suggest/presentation/suggest_providers.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';
import 'package:task_flow/features/widgets/presentation/widget_providers.dart';

import '../dnt34/work_support.dart';

/// Where a task may be that nobody is asked to work on (DNT-35 (1)).
enum Resting {
  onHold(ProjectStatus.onHold),
  someday(ProjectStatus.someday),
  archived(ProjectStatus.archived),

  /// The project is in the trash, the task is not.
  deleted(null);

  new(this.status);

  final ProjectStatus? status;
}

/// A project that rests asks for nothing: its tasks are not late, not
/// planned and not reminded of, on no surface. Those of active projects and
/// of the Inbox are.
void main() {
  late WorkApp app;

  setUp(() => app = WorkApp());

  /// A project with a pace target whose tasks are late, due soon and
  /// planned for yesterday, today and tomorrow.
  Future<void> seed(Resting? rest) async {
    final repo = app.container.read(projectRepositoryProvider);
    final project = await repo.create(
      name: 'Proje',
      deadline: workDay.addDays(-1),
      targetUnit: 'sayfa',
      targetTotal: 30,
    );
    final id = project.id;
    await app.tasks.create(
      title: 'geciken',
      projectId: id,
      deadline: workDay.addDays(-3),
      estimateMin: 20,
    );
    await app.tasks.create(
      title: 'yakında bitecek',
      projectId: id,
      deadline: workDay.addDays(2),
    );
    await app.tasks.create(
      title: 'dünden',
      projectId: id,
      plannedDate: workDay.addDays(-1),
      estimateMin: 20,
    );
    final timed = await app.tasks.create(
      title: 'saatli',
      projectId: id,
      plannedDate: workDay,
      estimateMin: 20,
    );
    await app.container
        .read(reminderRepositoryProvider)
        .setForTask(timed.id, title: 'saatli', date: workDay, timeMin: 15 * 60);
    final later = await app.tasks.create(title: 'yarın', projectId: id);
    await app.tasks.postpone(later.id, workDay.addDays(1));
    if (rest == null) return;
    if (rest.status case final status?) {
      await repo.setStatus(id, status);
      return;
    }
    // Only the project goes; its tasks are left without one.
    await (app.harness.db.update(app.harness.db.projects)
          ..where((p) => p.id.equals(id)))
        .write(const ProjectsCompanion(deletedAt: Value(1)));
  }

  Future<void> load() async {
    app.container
      ..listen(widgetSnapshotProvider, (_, _) {})
      ..listen(plannedNotificationsProvider, (_, _) {})
      ..listen(suggestionsProvider(phoneVisibleBit, 240, null), (_, _) {})
      ..listen(carryOverTasksProvider, (_, _) {})
      ..listen(statsPostponedProvider, (_, _) {})
      ..listen(statsPaceProjectsProvider, (_, _) {})
      ..listen(taskTimesProvider, (_, _) {});
    await app.settle();
  }

  for (final rest in Resting.values) {
    group('a project that is ${rest.name}', () {
      setUp(() async {
        await seed(rest);
        await load();
      });

      test('Bugün', () {
        final view = app.container
            .read(todayDataProvider(phoneVisibleBit))
            .view;
        expect(view.next, isEmpty);
        expect(view.tasks, isEmpty);
        expect(view.overdue, isEmpty);
        expect(app.container.read(carryOverTasksProvider), isEmpty);
      });

      test('widget and status icon', () {
        final s = app.container.read(widgetSnapshotProvider)!;
        expect(s.jobs, isEmpty);
        expect(s.next, isNull);
        expect(s.overdueElsewhere, isFalse);
        expect(s.statusAt(app.now), 'done');
      });

      test('suggestions', () {
        final result = app.container.read(
          suggestionsProvider(phoneVisibleBit, 240, null),
        );
        expect(result.ranked, isEmpty);
      });

      test('notifications', () {
        final planned = app.container.read(plannedNotificationsProvider);
        expect([
          for (final n in planned)
            if (n.kind == NotifKind.deadline || n.kind == NotifKind.reminder)
              n.title,
        ], isEmpty);
      });

      test('calendar', () {
        for (final day in [for (var i = 0; i < 3; i++) workDay.addDays(i)]) {
          final info = app.container.read(dayInfoProvider(day));
          expect(info.planned, isEmpty, reason: '$day');
          expect(info.taskDeadlines, isEmpty, reason: '$day');
          expect(info.budget.remainingWork, 0, reason: '$day');
        }
        expect(app.container.read(taskTimesProvider), isEmpty);
      });

      test('statistics', () {
        expect(app.container.read(statsPostponedProvider), isEmpty);
        expect(app.container.read(statsPaceProjectsProvider), isEmpty);
      });
    });
  }

  // The same seed without a rest: the filter takes away nothing else.
  test('an active project asks on every surface', () async {
    await seed(null);
    await load();
    final c = app.container;
    final view = c.read(todayDataProvider(phoneVisibleBit)).view;
    expect(view.next, hasLength(1));
    expect(view.tasks, hasLength(2));
    expect(view.overdue, hasLength(1));
    expect(c.read(carryOverTasksProvider), hasLength(1));
    final s = c.read(widgetSnapshotProvider)!;
    expect(s.statusAt(app.now), 'tight');
    expect(
      c.read(suggestionsProvider(phoneVisibleBit, 240, null)).ranked,
      hasLength(3),
    );
    final kinds = [
      for (final n in c.read(plannedNotificationsProvider)) n.kind,
    ];
    expect(kinds, contains(NotifKind.deadline));
    expect(kinds, contains(NotifKind.reminder));
    final tomorrow = c.read(dayInfoProvider(workDay.addDays(1)));
    expect(tomorrow.planned.single.title, 'yarın');
    final due = c.read(dayInfoProvider(workDay.addDays(2))).taskDeadlines;
    expect(due.single.title, 'yakında bitecek');
    expect(c.read(taskTimesProvider), hasLength(1));
    expect(c.read(statsPostponedProvider).single.title, 'yarın');
    expect(c.read(statsPaceProjectsProvider), hasLength(1));
  });

  test('a late job of the Inbox is late', () async {
    await app.tasks.create(title: 'fatura', deadline: workDay.addDays(-1));
    await load();
    final view = app.container.read(todayDataProvider(phoneVisibleBit)).view;
    expect(view.next, hasLength(1));
    expect(view.overdue, hasLength(1));
    expect(
      app.container.read(widgetSnapshotProvider)!.statusAt(app.now),
      'tight',
    );
  });
}
