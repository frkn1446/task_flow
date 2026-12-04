import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/plan_import/plan_import.dart';
import 'package:task_flow/core/ids/ids.dart';
import 'package:task_flow/features/import/data/plan_importer.dart';
import 'package:task_flow/features/import/domain/import_target.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/tasks/data/checklist_repository.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/tasks/domain/task.dart';

import '../../support/harness.dart';

void main() {
  late AppHarness harness;
  late TaskRepository tasks;
  late ProjectRepository projects;
  late ChecklistRepository checklist;
  late PlanImporter importer;

  setUp(() {
    harness = AppHarness();
    final ids = UuidV7Generator(harness.clock);
    Future<String> device() async => 'device-1';
    tasks = TaskRepository(harness.db, harness.clock, ids, device);
    projects = ProjectRepository(harness.db, harness.clock, ids, device);
    checklist = ChecklistRepository(harness.db, harness.clock, ids, device);
    importer = PlanImporter(harness.db, projects, tasks, checklist);
  });

  const text = '''
- Önce süt al
# Tez
- Kaynak tara [2sa] [!yüksek] [enerji:orta] [bağlam:bilgisayar,ev]
  - Makaleleri indir
  - Özet çıkar
  > Önce son beş yıl
- Taslak yaz [10 sayfa] [son:2026-12-20]
# Hobi [havuz]
- Gitar [30dk] [tekrar]
''';

  test('by headings: a project per heading, the rest in the Inbox', () async {
    final summary = await importer.apply(
      parsePlan(text),
      const ImportByHeadings(),
    );
    expect(summary.projects, 2);
    expect(summary.tasks, 4);
    expect(summary.steps, 2);

    final all = await projects.getAll();
    expect(all.map((p) => (p.name, p.type)), [
      ('Tez', ProjectType.sequential),
      ('Hobi', ProjectType.pool),
    ]);
    expect((await tasks.watchInbox().first).map((t) => t.title), [
      'Önce süt al',
    ]);

    final tez = await tasks.getForProject(all.first.id);
    expect(tez.map((t) => t.title), ['Kaynak tara', 'Taslak yaz']);
    final first = tez.first;
    expect(first.estimateMin, 120);
    expect(first.priority, 1);
    expect(first.energy, TaskEnergy.medium);
    expect(first.contexts, {TaskContext.computer, TaskContext.home});
    expect(first.notes, 'Önce son beş yıl');
    expect((await checklist.getAll(first.id)).map((s) => s.title), [
      'Makaleleri indir',
      'Özet çıkar',
    ]);
    expect(tez.last.targetTotal, 10);
    expect(tez.last.targetUnit, 'sayfa');
    expect(tez.last.deadline, LogicalDate(2026, 12, 20));

    final hobi = await tasks.getForProject(all.last.id);
    expect(hobi.single.repeatable, isTrue);
    expect(hobi.single.estimateMin, 30);
  });

  test('to the Inbox: headings are not used', () async {
    final summary = await importer.apply(
      parsePlan(text),
      const ImportToInbox(),
    );
    expect(summary.projects, 0);
    expect(summary.tasks, 4);
    expect(await projects.getAll(), isEmpty);
    expect((await tasks.watchInbox().first).map((t) => t.title), [
      'Önce süt al',
      'Kaynak tara',
      'Taslak yaz',
      'Gitar',
    ]);
  });

  test('to a project: every task goes there, in order', () async {
    final target = await projects.create(name: 'Hedef');
    await tasks.create(title: 'Var', projectId: target.id);
    final summary = await importer.apply(
      parsePlan(text),
      ImportToProject(target.id),
    );
    expect(summary.projects, 0);
    expect((await tasks.getForProject(target.id)).map((t) => t.title), [
      'Var',
      'Önce süt al',
      'Kaynak tara',
      'Taslak yaz',
      'Gitar',
    ]);
    expect(await tasks.watchInbox().first, isEmpty);
  });

  test('a pool keeps repeatable items repeatable', () async {
    final pool = await projects.create(name: 'Hobi', type: ProjectType.pool);
    await importer.apply(
      parsePlan('- Gitar [tekrar]'),
      ImportToProject(pool.id),
    );
    expect((await tasks.getForProject(pool.id)).single.repeatable, isTrue);
  });

  test('an empty plan creates nothing', () async {
    final summary = await importer.apply(
      parsePlan(''),
      const ImportByHeadings(),
    );
    expect((summary.projects, summary.tasks, summary.steps), (0, 0, 0));
  });

  test('a failure half way leaves nothing behind', () async {
    final plan = parsePlan('- Bir\n- İki');
    var calls = 0;
    final failing = PlanImporter(
      harness.db,
      projects,
      _FailingTasks(tasks, () => ++calls == 2),
      checklist,
    );
    await expectLater(
      failing.apply(plan, const ImportToInbox()),
      throwsStateError,
    );
    expect(await tasks.watchInbox().first, isEmpty);
  });
}

/// A task repository whose second `create` breaks.
class _FailingTasks implements TaskRepository {
  new(this._real, this._shouldFail);

  final TaskRepository _real;
  final bool Function() _shouldFail;

  @override
  Future<Task> create({
    required String title,
    String? projectId,
    int? estimateMin,
    int? priority,
    LogicalDate? deadline,
    LogicalDate? plannedDate,
    String? notes,
    bool repeatable = false,
    TaskEnergy? energy,
    int? contextMask,
    String? targetUnit,
    double? targetTotal,
    LogicalDate? targetStart,
  }) {
    if (_shouldFail()) return Future.error(StateError('boom'));
    return _real.create(title: title, projectId: projectId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
