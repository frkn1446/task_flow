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
}
