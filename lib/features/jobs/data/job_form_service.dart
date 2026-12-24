import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/features/calendar/data/reminder_repository.dart';
import 'package:task_flow/features/jobs/domain/job_draft.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_repository.dart';
import 'package:task_flow/features/tasks/data/checklist_repository.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/timer/data/work_service.dart';

/// Saves what the add and edit page holds (DNT-34 E). A draft that repeats
/// is a routine, every other one a task; a job whose answer changed becomes
/// the other one, and the old one goes to the trash. Every save is one
/// database transaction.
class JobFormService {
  const new({
    required this._db,
    required this._tasks,
    required this._checklist,
    required this._routines,
    required this._reminders,
    required this._attachments,
    required this._work,
  });

  final AppDatabase _db;
  final TaskRepository _tasks;
  final ChecklistRepository _checklist;
  final RoutineRepository _routines;
  final ReminderRepository _reminders;
  final AttachmentRepository _attachments;
  final WorkService _work;

  /// Adds the job of [draft]; its undo takes it away again.
  Future<WorkChange> create(
    JobDraft draft, {
    required LogicalDate today,
    AdvanceMode advance = AdvanceMode.manual,
  }) => _db.transaction(() async {
    if (draft.repeats) {
      final id = await _createRoutine(draft, today: today, advance: advance);
      return WorkChange(() => _routines.softDelete(id));
    }
    final id = await _createTask(draft, today: today);
    return WorkChange(() => _tasks.softDelete(id));
  });

  Future<String> _createTask(
    JobDraft draft, {
    required LogicalDate today,
  }) async {
    final date = _dateOf(draft, null, today);
    final task = await _tasks.create(
      title: draft.title,
      projectId: draft.projectId,
      estimateMin: draft.minutes,
      plannedDate: date,
      notes: draft.note,
    );
    for (final step in draft.steps) {
      await _checklist.add(task.id, step);
    }
    await _setTime(task.id, draft, date);
    return task.id;
  }

  Future<String> _createRoutine(
    JobDraft draft, {
    required LogicalDate today,
    AdvanceMode advance = AdvanceMode.manual,
  }) async {
    final routine = await _routines.create(
      title: draft.title,
      kind: draft.steps.isEmpty ? RoutineKind.single : RoutineKind.chain,
      startDate: today,
      rule: draft.rule,
      notes: draft.note,
      projectId: draft.projectId,
      estimateMin: draft.minutes,
      timeMode: draft.timeMin == null ? TimeMode.none : TimeMode.exact,
      exactTime: draft.timeMin,
      // An hour was asked for: say so when it comes.
      remind: draft.timeMin != null,
      advanceMode: advance,
    );
    for (final step in draft.steps) {
      await _routines.addStep(routine.id, title: step);
    }
    return routine.id;
  }

  /// The day a task gets. An older day stays as it is when the answer is
  /// still "Bugün".
  LogicalDate? _dateOf(
    JobDraft draft,
    LogicalDate? before,
    LogicalDate today,
  ) => switch (draft.when) {
    JobWhen.today => before != null && !before.isAfter(today) ? before : today,
    JobWhen.onDate => draft.date,
    JobWhen.later || JobWhen.repeat => null,
  };

  /// The time of a task is a reminder on its day.
  Future<void> _setTime(String taskId, JobDraft draft, LogicalDate? date) =>
      _reminders.setForTask(
        taskId,
        title: draft.title,
        date: date,
        timeMin: draft.timeMin,
      );

  /// Saves [draft] over task [id]. The result is the change to undo when the
  /// task became a routine, else `null`.
  Future<WorkChange?> saveTask(
    String id,
    JobDraft draft, {
    required LogicalDate today,
    AdvanceMode advance = AdvanceMode.manual,
  }) => _db.transaction(() async {
    final task = await _tasks.get(id);
    if (task == null) return null;
    if (draft.repeats) return await _toRoutine(task, draft, today, advance);
    final date = _dateOf(draft, task.plannedDate, today);
    // Out of the plan or a later day closes its timer as well.
    if (date != task.plannedDate) await _tasks.plan(id, date, today: today);
    if (draft.projectId != task.projectId) {
      await _tasks.moveToProject(id, draft.projectId);
    }
    await _tasks.update(
      task.copyWith(
        title: draft.title,
        notes: draft.note,
        estimateMin: draft.minutes,
        plannedDate: date,
      ),
    );
    for (final step in draft.steps) {
      await _checklist.add(id, step);
    }
    await _setTime(id, draft, date);
    await _work.timer.sync();
    return null;
  });

  Future<WorkChange> _toRoutine(
    Task task,
    JobDraft draft,
    LogicalDate today,
    AdvanceMode advance,
  ) async {
    final steps = [
      for (final s in await _checklist.getAll(task.id)) s.title,
      ...draft.steps,
    ];
    final id = await _createRoutine(
      JobDraft(
        title: draft.title,
        when: JobWhen.repeat,
        rule: draft.rule,
        minutes: draft.minutes,
        timeMin: draft.timeMin,
        projectId: draft.projectId,
        steps: steps,
        note: [?draft.note, ?task.url].join('\n'),
      ),
      today: today,
      advance: advance,
    );
    final routine = (await _routines.get(id))!;
    await _routines.update(
      routine.copyWith(
        emoji: task.emoji,
        color: task.color,
        priority: task.priority,
      ),
    );
    await _attachments.moveAll(
      (AttachmentOwnerType.task, task.id),
      (AttachmentOwnerType.routine, id),
    );
    final gone = await _work.deleteTasks({task.id});
    return WorkChange(
      () => _db.transaction(() async {
        await _attachments.moveAll(
          (AttachmentOwnerType.routine, id),
          (AttachmentOwnerType.task, task.id),
        );
        await _routines.softDelete(id);
        await gone.undo();
      }),
    );
  }

  /// Saves [draft] over [edited], a routine with its other fields already
  /// changed. The result is the change to undo when it became a task.
  Future<WorkChange?> saveRoutine(
    Routine edited,
    JobDraft draft, {
    required LogicalDate today,
  }) => _db.transaction(() async {
    final before = await _routines.get(edited.id);
    if (before == null) return null;
    if (!draft.repeats) return await _toTask(edited, draft, today);
    final hasSteps =
        draft.steps.isNotEmpty ||
        (before.kind.hasSteps &&
            (await _routines.getSteps(edited.id)).isNotEmpty);
    final kind = switch (before.kind) {
      RoutineKind.workout => RoutineKind.workout,
      _ when hasSteps => RoutineKind.chain,
      RoutineKind.check => RoutineKind.check,
      _ => RoutineKind.single,
    };
    final timed = draft.timeMin != null;
    await _routines.update(
      edited.copyWith(
        title: draft.title,
        kind: kind,
        rule: draft.rule,
        notes: draft.note,
        projectId: draft.projectId,
        estimateMin: draft.minutes,
        timeMode: timed
            ? TimeMode.exact
            : edited.timeMode == TimeMode.exact
            ? TimeMode.none
            : edited.timeMode,
        exactTime: draft.timeMin,
        remind: edited.remind || (timed && before.timeMode != TimeMode.exact),
      ),
    );
    for (final step in draft.steps) {
      await _routines.addStep(edited.id, title: step);
    }
    await _work.timer.sync();
    return null;
  });

  Future<WorkChange> _toTask(
    Routine routine,
    JobDraft draft,
    LogicalDate today,
  ) async {
    final id = await _createTask(draft, today: today);
    final task = (await _tasks.get(id))!;
    await _tasks.update(
      task.copyWith(
        emoji: routine.emoji,
        color: routine.color,
        priority: routine.priority,
      ),
    );
    if (routine.kind.hasSteps) {
      for (final s in await _routines.getSteps(routine.id)) {
        await _checklist.add(id, s.title);
      }
    }
    await _attachments.moveAll(
      (AttachmentOwnerType.routine, routine.id),
      (AttachmentOwnerType.task, id),
    );
    final gone = await _work.deleteRoutine(routine.id);
    return WorkChange(
      () => _db.transaction(() async {
        await _attachments.moveAll(
          (AttachmentOwnerType.task, id),
          (AttachmentOwnerType.routine, routine.id),
        );
        await _tasks.softDelete(id);
        await gone.undo();
      }),
    );
  }
}
