import 'dart:convert';

import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/features/projects/data/project_repository.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/routines/data/routine_repository.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/trash/data/trash_repository.dart';
import 'package:task_flow/features/trash/domain/trash_entry.dart';

/// The sample data of the first start (ROADMAP 1.10.2): two projects (one
/// sequential, one free), three routines (a single job, a check item, a
/// workout) and a few Inbox tasks. Their ids are kept in
/// `app_meta.sample_data_ids` so one button removes exactly them.
class SampleDataService {
  new(
    this._clock,
    this._today,
    this._meta,
    this._projects,
    this._tasks,
    this._routines,
    this._trash,
  );

  final Clock _clock;

  /// The logical day the app shows (ENGINES §1): before "day starts at" it
  /// is still yesterday, and the sample routines must start on it.
  final LogicalDate Function() _today;
  final AppMetaStore _meta;
  final ProjectRepository _projects;
  final TaskRepository _tasks;
  final RoutineRepository _routines;
  final TrashRepository _trash;

  /// Whether sample data is present.
  Future<bool> exists() async => (await _ids()).isNotEmpty;

  Future<Map<String, List<String>>> _ids() async {
    final raw = await _meta.get(AppMetaKeys.sampleDataIds);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return {
      for (final e in decoded.entries)
        e.key: [for (final id in e.value as List<dynamic>) id as String],
    };
  }

  /// Adds the sample data; does nothing when it is already there.
  Future<void> add() async {
    if (await exists()) return;
    final today = _today();
    final projectIds = <String>[];
    final taskIds = <String>[];
    final routineIds = <String>[];

    final thesis = await _projects.create(
      name: 'Örnek: Bahar projesi',
      description: 'Adım adım ilerleyen örnek proje',
      deadline: today.addDays(14),
    );
    projectIds.add(thesis.id);
    for (final (title, min) in [
      ('Kaynakları topla', 45),
      ('Taslağı yaz', 90),
      ('Düzenle ve gönder', 30),
    ]) {
      final t = await _tasks.create(
        title: title,
        projectId: thesis.id,
        estimateMin: min,
      );
      taskIds.add(t.id);
    }

    final hobby = await _projects.create(
      name: 'Örnek: Evde yapılacaklar',
      type: ProjectType.parallel,
    );
    projectIds.add(hobby.id);
    for (final title in ['Rafları düzenle', 'Bitkileri sula']) {
      final t = await _tasks.create(
        title: title,
        projectId: hobby.id,
        estimateMin: 15,
      );
      taskIds.add(t.id);
    }

    for (final title in ['Fatura öde', 'Bir arkadaşı ara']) {
      final t = await _tasks.create(title: title, estimateMin: 10);
      taskIds.add(t.id);
    }

    final water = await _routines.create(
      title: 'Örnek: Su iç',
      kind: RoutineKind.single,
      startDate: today,
      estimateMin: 2,
    );
    routineIds.add(water.id);
    final check = await _routines.create(
      title: 'Örnek: İlaçlar alındı mı?',
      kind: RoutineKind.check,
      startDate: today,
    );
    routineIds.add(check.id);
    final workout = await _routines.create(
      title: 'Örnek: Antrenman',
      kind: RoutineKind.workout,
      startDate: today,
    );
    routineIds.add(workout.id);
    await _routines.addStep(
      workout.id,
      title: 'Şınav',
      sets: 3,
      reps: 10,
      restSec: 60,
    );
    await _routines.addStep(workout.id, title: 'Plank', durationSec: 60);

    await _meta.set(
      AppMetaKeys.sampleDataIds,
      jsonEncode({
        'projects': projectIds,
        'tasks': taskIds,
        'routines': routineIds,
      }),
    );
  }

  /// Removes exactly the sample data (for good) and forgets the list.
  Future<void> remove() async {
    final ids = await _ids();
    for (final id in ids['projects'] ?? const <String>[]) {
      await _projects.softDelete(id);
      await _trash.purge(
        TrashEntry(
          kind: TrashKind.project,
          id: id,
          title: '',
          deletedAt: _clock.now(),
        ),
      );
    }
    for (final id in ids['tasks'] ?? const <String>[]) {
      await _purgeTask(id);
    }
    for (final id in ids['routines'] ?? const <String>[]) {
      await _routines.softDelete(id);
      await _trash.purge(
        TrashEntry(
          kind: TrashKind.routine,
          id: id,
          title: '',
          deletedAt: _clock.now(),
        ),
      );
    }
    await _meta.remove(AppMetaKeys.sampleDataIds);
  }

  Future<void> _purgeTask(String id) async {
    await _trash.purge(
      TrashEntry(
        kind: TrashKind.task,
        id: id,
        title: '',
        deletedAt: _clock.now(),
      ),
    );
  }
}
