import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

/// Spike database (ROADMAP 0.2.3). Hand-written schema so the spike needs no
/// code generation; the question here is only cross-isolate access.
///
/// `shareAcrossIsolates: true` makes every isolate of the process (the UI
/// isolate and the notification-action isolate started by
/// flutter_local_notifications) talk to one drift server isolate, found
/// through `IsolateNameServer`. When the UI is dead, the first isolate that
/// opens the database spawns the server.
class SpikeDb extends GeneratedDatabase {
  SpikeDb()
    : super(
        driftDatabase(
          name: 'spike',
          native: const DriftNativeOptions(shareAcrossIsolates: true),
        ),
      );

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await customStatement(
        'CREATE TABLE events (id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'kind TEXT NOT NULL, origin TEXT NOT NULL, at INTEGER NOT NULL)',
      );
      await customStatement('CREATE TABLE kv (k TEXT PRIMARY KEY, v INTEGER)');
    },
  );

  Future<void> addEvent(String kind, String origin) => customStatement(
    'INSERT INTO events (kind, origin, at) VALUES (?, ?, ?)',
    [kind, origin, DateTime.now().millisecondsSinceEpoch],
  );

  /// Events as `kind@origin`, oldest first.
  Future<List<String>> events() async {
    final rows = await customSelect(
      'SELECT kind, origin FROM events ORDER BY id',
    ).get();
    return [
      for (final r in rows)
        '${r.read<String>('kind')}@${r.read<String>('origin')}',
    ];
  }

  Future<int?> getInt(String key) async {
    final row = await customSelect(
      'SELECT v FROM kv WHERE k = ?',
      variables: [Variable.withString(key)],
    ).getSingleOrNull();
    return row?.read<int?>('v');
  }

  Future<void> setInt(String key, int? value) => customStatement(
    'INSERT OR REPLACE INTO kv (k, v) VALUES (?, ?)',
    [key, value],
  );
}
