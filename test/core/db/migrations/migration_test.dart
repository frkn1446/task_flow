import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/db/db.dart';

import 'generated/schema.dart';

/// Migration test skeleton (ROADMAP 0.3.5, working guide §5).
///
/// When the schema changes (DATA_MODEL first):
///  1. bump `schemaVersion` in `app_database.dart`,
///  2. run `tool/schema.ps1` (dumps `drift_schemas/drift_schema_vN.json`,
///     regenerates `generated/` and `lib/core/db/schema_versions.dart`),
///  3. add `from<N-1>To<N>` to `onUpgrade: stepByStep(...)`,
///  4. add a test below that starts at the old version, inserts sample rows
///     with `schema.newConnection()` + `verifier.startAt`, migrates and checks
///     the data survived (see the drift docs "Testing migrations").
void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('the version constant equals the database class', () {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(currentSchemaVersion, db.schemaVersion);
  });

  test('a fresh database matches the committed latest schema', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, db.schemaVersion);
  });

  test('every committed schema version can be opened as is', () async {
    for (final version in GeneratedHelper.versions) {
      final connection = await verifier.startAt(version);
      final db = AppDatabase(connection);
      addTearDown(db.close);
      await db.customSelect('SELECT 1').get();
    }
  });

  test('schema version in code equals the newest dump', () {
    final newest = GeneratedHelper.versions.reduce((a, b) => a > b ? a : b);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, newest);
  });

  test('1 → 2 adds projects and keeps existing data', () async {
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase.execute(
      'INSERT INTO settings (key, value, updated_at, scope) '
      "VALUES ('time.dayStart', '300', 1000, 'device')",
    );
    schema.rawDatabase.execute(
      "INSERT INTO app_meta (key, value) VALUES ('device_id', 'abc')",
    );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 2);

    expect((await db.select(db.settings).get()).single.value, '300');
    expect((await db.select(db.appMeta).get()).single.value, 'abc');
    expect(await db.select(db.projects).get(), isEmpty);
    await db
        .into(db.projects)
        .insert(
          ProjectsCompanion.insert(
            id: 'p1',
            createdAt: 1,
            updatedAt: 1,
            deviceId: 'abc',
            name: 'Tez',
            sortKey: 'a0',
          ),
        );
    final row = (await db.select(db.projects).get()).single;
    expect(row.type, 'sequential');
    expect(row.status, 'active');
    expect(row.visibleOn, 15);
  });
  test('2 → 3 adds tasks, sub-steps and tags and keeps projects', () async {
    final schema = await verifier.schemaAt(2);
    schema.rawDatabase.execute(
      'INSERT INTO projects (id, created_at, updated_at, device_id, name, '
      "sort_key) VALUES ('p1', 1, 1, 'abc', 'Tez', 'a0')",
    );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 3);

    expect((await db.select(db.projects).get()).single.name, 'Tez');
    expect(await db.select(db.tasks).get(), isEmpty);
    await db
        .into(db.tasks)
        .insert(
          TasksCompanion.insert(
            id: 't1',
            createdAt: 1,
            updatedAt: 1,
            deviceId: 'abc',
            title: 'Kaynak tara',
            sortKey: 'a0',
            projectId: const Value('p1'),
          ),
        );
    final task = (await db.select(db.tasks).get()).single;
    expect(task.status, 'open');
    expect(task.postponeCount, 0);
    expect(task.repeatable, isFalse);
    expect(task.visibleOn, 15);
    await db
        .into(db.checklistItems)
        .insert(
          ChecklistItemsCompanion.insert(
            id: 'c1',
            createdAt: 1,
            updatedAt: 1,
            deviceId: 'abc',
            taskId: 't1',
            title: 'adım',
            sortKey: 'a0',
          ),
        );
    await db
        .into(db.tags)
        .insert(
          TagsCompanion.insert(
            id: 'g1',
            createdAt: 1,
            updatedAt: 1,
            deviceId: 'abc',
            name: 'okul',
          ),
        );
    await db
        .into(db.taskTags)
        .insert(
          TaskTagsCompanion.insert(
            taskId: 't1',
            tagId: 'g1',
            createdAt: 1,
            updatedAt: 1,
          ),
        );
    expect((await db.select(db.checklistItems).get()).single.done, isFalse);
    expect(await db.select(db.taskTags).get(), hasLength(1));
  });
  test('3 → 4 adds attachments and keeps tasks', () async {
    final schema = await verifier.schemaAt(3);
    schema.rawDatabase.execute(
      'INSERT INTO tasks (id, created_at, updated_at, device_id, title, '
      "sort_key) VALUES ('t1', 1, 1, 'abc', 'Kaynak tara', 'a0')",
    );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 4);

    expect((await db.select(db.tasks).get()).single.title, 'Kaynak tara');
    expect(await db.select(db.attachments).get(), isEmpty);
    await db
        .into(db.attachments)
        .insert(
          AttachmentsCompanion.insert(
            id: 'a1',
            createdAt: 1,
            updatedAt: 1,
            deviceId: 'abc',
            ownerType: 'task',
            ownerId: 't1',
            kind: 'file',
            fileName: 'plan.pdf',
            mime: 'application/pdf',
            sizeBytes: 12,
            sha256: 'x',
            relPath: 'attachments/a1.pdf',
            sortKey: 'a0',
          ),
        );
    final row = (await db.select(db.attachments).get()).single;
    expect(row.deletedAt, isNull);
    expect(row.visibleOn, 15);
  });

  test('4 → 5 adds the routine tables and keeps tasks', () async {
    final schema = await verifier.schemaAt(4);
    schema.rawDatabase.execute(
      'INSERT INTO tasks (id, created_at, updated_at, device_id, title, '
      "sort_key) VALUES ('t1', 1, 1, 'abc', 'Kaynak tara', 'a0')",
    );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 5);

    expect((await db.select(db.tasks).get()).single.title, 'Kaynak tara');
    for (final rows in [
      await db.select(db.routines).get(),
      await db.select(db.routineSteps).get(),
      await db.select(db.routineLogs).get(),
      await db.select(db.routinePauses).get(),
      await db.select(db.templates).get(),
    ]) {
      expect(rows, isEmpty);
    }
    await db
        .into(db.routines)
        .insert(
          RoutinesCompanion.insert(
            id: 'r1',
            createdAt: 1,
            updatedAt: 1,
            deviceId: 'abc',
            title: 'Sabah',
            kind: 'chain',
            rule: '{"type":"daily"}',
            startDate: '2026-12-02',
            sortKey: 'a0',
          ),
        );
    final row = (await db.select(db.routines).get()).single;
    expect(row.timeMode, 'none');
    expect(row.advanceMode, 'manual');
    expect(row.active, isTrue);
    expect(row.carryOver, isFalse);

    RoutineLogsCompanion log(String id) => RoutineLogsCompanion.insert(
      id: id,
      createdAt: 1,
      updatedAt: 1,
      deviceId: 'abc',
      routineId: 'r1',
      date: '2026-12-02',
      outcome: 'done',
    );
    await db.into(db.routineLogs).insert(log('l1'));
    // One result per routine and day.
    await expectLater(
      db.into(db.routineLogs).insert(log('l2')),
      throwsA(isA<Exception>()),
    );
  });

  test('5 → 6 adds workout set logs and keeps routines', () async {
    final schema = await verifier.schemaAt(5);
    schema.rawDatabase.execute(
      'INSERT INTO routines (id, created_at, updated_at, device_id, title, '
      "kind, rule, start_date, sort_key) VALUES ('r1', 1, 1, 'abc', 'Spor', "
      "'workout', '{\"type\":\"daily\"}', '2026-12-02', 'a0')",
    );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 6);

    expect((await db.select(db.routines).get()).single.title, 'Spor');
    expect(await db.select(db.workoutSetLogs).get(), isEmpty);
    await db
        .into(db.workoutSetLogs)
        .insert(
          WorkoutSetLogsCompanion.insert(
            id: 's1',
            createdAt: 1,
            updatedAt: 1,
            deviceId: 'abc',
            routineId: 'r1',
            stepId: 'st1',
            date: '2026-12-02',
            setIndex: 1,
            reps: 10,
            doneAt: 5,
          ),
        );
    final row = (await db.select(db.workoutSetLogs).get()).single;
    expect(row.weight, isNull);
    expect(row.reps, 10);
  });

  test('6 → 7 adds day plans and keeps workout sets', () async {
    final schema = await verifier.schemaAt(6);
    schema.rawDatabase.execute(
      'INSERT INTO workout_set_logs (id, created_at, updated_at, device_id, '
      'routine_id, step_id, date, set_index, reps, done_at) VALUES '
      "('s1', 1, 1, 'abc', 'r1', 'st1', '2026-12-02', 1, 10, 5)",
    );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 7);

    expect((await db.select(db.workoutSetLogs).get()).single.reps, 10);
    expect(await db.select(db.dayPlans).get(), isEmpty);
    DayPlansCompanion plan(String id) => DayPlansCompanion.insert(
      id: id,
      createdAt: 1,
      updatedAt: 1,
      deviceId: 'abc',
      date: '2026-12-02',
    );
    await db.into(db.dayPlans).insert(plan('d1'));
    final row = (await db.select(db.dayPlans).get()).single;
    expect(row.closedAt, isNull);
    expect(row.carryoverResolvedAt, isNull);
    // One row per day.
    await expectLater(
      db.into(db.dayPlans).insert(plan('d2')),
      throwsA(isA<Exception>()),
    );
  });

  test('7 → 8 adds timer sessions and keeps day plans', () async {
    final schema = await verifier.schemaAt(7);
    schema.rawDatabase.execute(
      'INSERT INTO day_plans (id, created_at, updated_at, device_id, date) '
      "VALUES ('d1', 1, 1, 'abc', '2026-12-02')",
    );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 8);

    expect((await db.select(db.dayPlans).get()).single.id, 'd1');
    expect(await db.select(db.timerSessions).get(), isEmpty);
    await db
        .into(db.timerSessions)
        .insert(
          TimerSessionsCompanion.insert(
            id: 't1',
            createdAt: 1,
            updatedAt: 1,
            deviceId: 'abc',
            targetType: 'task',
            state: 'running',
            startedAt: 5,
            plannedMs: 60000,
            date: '2026-12-02',
          ),
        );
    final row = (await db.select(db.timerSessions).get()).single;
    expect(row.pausedTotalMs, 0);
    expect(row.mode, 'normal');
    expect(row.manual, isFalse);
    expect(row.targetId, isNull);
  });

  test('8 → 9 adds locked days and keeps timer sessions', () async {
    final schema = await verifier.schemaAt(8);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 9);
    expect(await db.select(db.lockedDays).get(), isEmpty);
    await db
        .into(db.lockedDays)
        .insert(
          LockedDaysCompanion.insert(
            id: 'l1',
            createdAt: 1,
            updatedAt: 1,
            deviceId: 'abc',
            startDate: '2026-12-24',
            endDate: '2026-12-26',
            kind: 'full',
          ),
        );
    final row = (await db.select(db.lockedDays).get()).single;
    expect(row.availableMin, isNull);
    expect(row.note, isNull);
  });

  test('9 → 10 adds progress logs and keeps locked days', () async {
    final schema = await verifier.schemaAt(9);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
    expect(await db.select(db.progressLogs).get(), isEmpty);
    await db
        .into(db.progressLogs)
        .insert(
          ProgressLogsCompanion.insert(
            id: 'p1',
            createdAt: 1,
            updatedAt: 1,
            deviceId: 'abc',
            ownerType: 'project',
            ownerId: 'x',
            date: '2026-12-03',
            amount: 3,
          ),
        );
    expect((await db.select(db.progressLogs).get()).single.sessionId, isNull);
  });

  test('10 → 11 adds the task target start and keeps tasks', () async {
    final schema = await verifier.schemaAt(10);
    schema.rawDatabase.execute(
      'INSERT INTO tasks (id, created_at, updated_at, device_id, title, '
      'status, sort_key, postpone_count, repeatable, local_only, visible_on) '
      "VALUES ('t1', 1, 1, 'abc', 'x', 'open', 'a', 0, 0, 0, 3)",
    );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 11);
    final row = (await db.select(db.tasks).get()).single;
    expect(row.title, 'x');
    expect(row.targetStart, isNull);
  });

  test('11 → 12 adds reminders and keeps tasks', () async {
    final schema = await verifier.schemaAt(11);
    schema.rawDatabase.execute(
      'INSERT INTO tasks (id, created_at, updated_at, device_id, title, '
      'status, sort_key, postpone_count, repeatable, local_only, visible_on) '
      "VALUES ('t1', 1, 1, 'abc', 'x', 'open', 'a', 0, 0, 0, 3)",
    );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 12);
    expect((await db.select(db.tasks).get()).single.title, 'x');
    expect(await db.select(db.reminders).get(), isEmpty);
    await db
        .into(db.reminders)
        .insert(
          RemindersCompanion.insert(
            id: 'r1',
            createdAt: 1,
            updatedAt: 1,
            deviceId: 'abc',
            date: '2026-12-05',
            title: 'Ara',
          ),
        );
    expect((await db.select(db.reminders).get()).single.timeMin, isNull);
  });

  test('12 → 13 adds suggestion snoozes and weekly reviews', () async {
    final schema = await verifier.schemaAt(12);
    schema.rawDatabase.execute(
      'INSERT INTO reminders (id, created_at, updated_at, device_id, date, '
      "title) VALUES ('r1', 1, 1, 'abc', '2026-12-05', 'Ara')",
    );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 13);
    expect((await db.select(db.reminders).get()).single.title, 'Ara');
    expect(await db.select(db.suggestionSnoozes).get(), isEmpty);
    expect(await db.select(db.weeklyReviews).get(), isEmpty);
  });
}
