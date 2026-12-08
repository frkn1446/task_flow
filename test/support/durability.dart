import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/db/db.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/features/calendar/presentation/calendar_providers.dart';
import 'package:task_flow/features/locked_days/presentation/locked_day_providers.dart';
import 'package:task_flow/features/pace/presentation/pace_providers.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/tasks/data/attachments/attachment_store.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';
import 'package:task_flow/features/weekly_review/presentation/weekly_providers.dart';

/// Durability tests (DNT-33): realistic data in every kind of table and a
/// digest of the database that says whether any of it changed.
///
/// Shared by widget tests and Patrol tests, so it only reads providers.

/// Tables that hold the user's data. Left out: `settings` (what the
/// appearance tests change on purpose), `ui_state` (remembered view state)
/// and `app_meta` (device bookkeeping: last backup, applied notification
/// plan). [databaseDigest] reports them separately.
const notUserData = {'settings', 'ui_state', 'app_meta'};

/// Fills projects, tasks, checklists, tags, routines (plain, check,
/// workout with steps and set logs), routine results, reminders, a locked
/// day, pace progress, a day plan, a weekly note, an attachment and finished
/// timer sessions. [scratch] holds the attachment's source file.
Future<void> seedRealistic(ProviderContainer c, Directory scratch) async {
  final now = c.read(clockProvider).now();
  final today = c.read(todayProvider);
  final projects = c.read(projectRepositoryProvider);
  final tasks = c.read(taskRepositoryProvider);
  final checklist = c.read(checklistRepositoryProvider);
  final tags = c.read(tagRepositoryProvider);
  final routines = c.read(routineRepositoryProvider);
  final routineLogs = c.read(routineLogRepositoryProvider);
  final sets = c.read(workoutSetLogRepositoryProvider);
  final timers = c.read(timerRepositoryProvider);

  final thesis = await projects.create(
    name: 'Tez yazımı',
    description: 'Yüksek lisans tezi; danışman: Ö. Çağlar',
    deadline: today.addDays(40),
    emoji: '🎓',
    targetUnit: 'sayfa',
    targetTotal: 120,
  );
  final hobby = await projects.create(
    name: 'Gitar',
    type: ProjectType.pool,
    poolPick: PoolPick.next,
  );
  await projects.create(name: 'Taşınma', category: 'Ev');

  final draft = await tasks.create(
    title: 'Giriş bölümünü yaz',
    projectId: thesis.id,
    estimateMin: 90,
    priority: 1,
    notes: 'Kaynakça: "Şahin, 2024"\nİkinci satır; ğüşıöç ĞÜŞİÖÇ',
    deadline: today.addDays(7),
    plannedDate: today,
  );
  final method = await tasks.create(
    title: 'Yöntem bölümü',
    projectId: thesis.id,
    estimateMin: 120,
  );
  final done = await tasks.create(
    title: 'Konu onayı',
    projectId: thesis.id,
    estimateMin: 30,
  );
  await tasks.complete(done.id);
  await tasks.setWaiting(method.id, waiting: true);
  await tasks.create(title: 'Akor geçişleri', projectId: hobby.id);
  await tasks.create(title: 'Yeni şarkı', projectId: hobby.id);
  final inbox = await tasks.create(title: 'Fatura öde', estimateMin: 10);
  await tasks.postpone(inbox.id, today.addDays(2));
  final gone = await tasks.create(title: 'Çöpe giden iş');
  await tasks.softDelete(gone.id);

  final step = await checklist.add(draft.id, 'Literatür taraması');
  await checklist.add(draft.id, 'Araştırma sorusu');
  await checklist.setDone(step.id, done: true);
  final tag = await tags.getOrCreate('okul');
  await tags.setTaskTags(draft.id, {
    tag.id,
    (await tags.getOrCreate('yazı')).id,
  });

  final water = await routines.create(
    title: 'Su iç',
    kind: RoutineKind.single,
    startDate: today.addDays(-10),
    timeMode: TimeMode.exact,
    exactTime: 9 * 60,
    remind: true,
  );
  final check = await routines.create(
    title: 'Lastik basıncı',
    kind: RoutineKind.check,
    startDate: today.addDays(-30),
  );
  final workout = await routines.create(
    title: 'Spor',
    kind: RoutineKind.workout,
    startDate: today.addDays(-5),
  );
  final squat = await routines.addStep(
    workout.id,
    title: 'Squat',
    sets: 3,
    reps: 10,
    weight: 40,
    restSec: 90,
  );
  await routines.addStep(workout.id, title: 'Plank', durationSec: 60);
  await routineLogs.setOutcome(
    water.id,
    today.addDays(-1),
    RoutineOutcome.done,
  );
  await routineLogs.setOutcome(
    check.id,
    today.addDays(-3),
    RoutineOutcome.done,
  );
  for (var i = 1; i <= 3; i++) {
    await sets.record(
      routineId: workout.id,
      stepId: squat.id,
      date: today.addDays(-1),
      setIndex: i,
      reps: 10,
      weight: 40,
    );
  }

  await c
      .read(reminderRepositoryProvider)
      .add(date: today.addDays(3), title: 'Diş hekimi', timeMin: 14 * 60);
  await c
      .read(lockedDayRepositoryProvider)
      .add(
        start: today.addDays(10),
        end: today.addDays(11),
        full: true,
        today: today,
        note: 'Bayram',
      );
  await c
      .read(progressLogRepositoryProvider)
      .add(
        ownerType: 'project',
        ownerId: thesis.id,
        date: today.addDays(-1),
        amount: 4,
      );
  await c.read(dayPlanRepositoryProvider).markPlanned(today);
  await c
      .read(weeklyReviewRepositoryProvider)
      .setNote(today.addDays(-7), 'İyi bir haftaydı.');

  final source = File('${scratch.path}/kaynakca.txt')
    ..writeAsStringSync('Şahin, 2024. Örnek kaynak.\n');
  await c
      .read(attachmentRepositoryProvider)
      .add(
        ownerType: AttachmentOwnerType.task,
        ownerId: draft.id,
        sourcePath: source.path,
        fileName: 'kaynakca.txt',
      );

  for (final (minutesAgo, length) in [(300, 45), (180, 25), (60, 30)]) {
    final start = now.subtract(Duration(minutes: minutesAgo));
    await timers.addManual(
      targetType: TimerTargetType.task,
      targetId: draft.id,
      startedAt: start,
      endedAt: start.add(Duration(minutes: length)),
      dayStartMinutes: 240,
    );
  }
}

/// Per table: row count and a SHA-256 of its rows (every column, sorted), so
/// two digests are equal exactly when the stored data is.
class DatabaseDigest {
  const new(this.tables, [this.lines = const {}]);

  /// Table name → "rows:hash".
  final Map<String, String> tables;

  /// Table name → its rows as sorted JSON lines (for [explain]).
  final Map<String, List<String>> lines;

  /// Only the user's data (see [notUserData]).
  Map<String, String> get userData => {
    for (final e in tables.entries)
      if (!notUserData.contains(e.key)) e.key: e.value,
  };

  /// Row count of [table].
  int rows(String table) => int.parse(tables[table]!.split(':').first);

  /// Tables whose entry differs from [other].
  List<String> differences(DatabaseDigest other) => [
    for (final name in {...tables.keys, ...other.tables.keys})
      if (tables[name] != other.tables[name]) name,
  ]..sort();

  /// The rows that differ from [other], table by table, for a failure
  /// message: `-` only in this digest, `+` only in [other].
  String explain(DatabaseDigest other) {
    final out = StringBuffer();
    for (final table in differences(other)) {
      if (notUserData.contains(table)) continue;
      final mine = (lines[table] ?? const <String>[]).toSet();
      final theirs = (other.lines[table] ?? const <String>[]).toSet();
      out.writeln(table);
      for (final l in mine.difference(theirs)) {
        out.writeln('  - $l');
      }
      for (final l in theirs.difference(mine)) {
        out.writeln('  + $l');
      }
    }
    return out.toString();
  }

  @override
  String toString() =>
      [for (final e in tables.entries) '${e.key}=${e.value}'].join('\n');
}

/// Reads [db] into a [DatabaseDigest].
Future<DatabaseDigest> databaseDigest(AppDatabase db) async {
  final out = <String, String>{};
  final all = <String, List<String>>{};
  final names = [for (final t in db.allTables) t.actualTableName]..sort();
  for (final name in names) {
    final rows = await db.customSelect('SELECT * FROM "$name"').get();
    final lines = [for (final r in rows) jsonEncode(_sorted(r.data))]..sort();
    final hash = sha256.convert(utf8.encode(lines.join('\n'))).toString();
    out[name] = '${rows.length}:${hash.substring(0, 16)}';
    all[name] = lines;
  }
  return DatabaseDigest(out, all);
}

Map<String, Object?> _sorted(Map<String, Object?> row) => {
  for (final key in row.keys.toList()..sort()) key: row[key],
};

/// The attachment files below an attachments root. On a device the root is
/// the documents folder, which also holds the database file: only this
/// folder may be compared or deleted.
Directory attachmentFiles(Directory root) =>
    Directory('${root.path}/${AttachmentStore.folder}');

/// SHA-256 of every file under [root], by relative path.
Map<String, String> folderDigest(Directory root) {
  if (!root.existsSync()) return const {};
  final out = <String, String>{};
  for (final entity in root.listSync(recursive: true)) {
    if (entity is! File) continue;
    final rel = entity.path.substring(root.path.length).replaceAll(r'\', '/');
    out[rel] = sha256.convert(entity.readAsBytesSync()).toString();
  }
  return out;
}
