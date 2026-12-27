import 'dart:io';

import 'package:task_flow/core/backup/backup_format.dart';
import 'package:task_flow/core/backup/backup_service.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/logging/logging.dart';

/// How many daily backups are kept (DECISIONS P2).
const autoBackupKeep = 14;

/// `app_meta` key of the chosen backup folder.
const backupDirKey = 'backup_dir';

/// The daily backup (ROADMAP 1.11.3): at most one a day into the backup
/// folder (the one the user chose, else the app's own), the newest
/// [autoBackupKeep] kept.
class AutoBackup {
  new(this._service, this._meta, this._clock, this._logger, this._defaultDir);

  final BackupService _service;
  final AppMetaStore _meta;
  final Clock _clock;
  final AppLogger _logger;
  final Future<Directory> Function() _defaultDir;

  static final _name = RegExp(r'^task_flow_backup_\d{8}_\d{4}\.zip$');

  Future<Directory> folder() async {
    final chosen = await chosenFolder();
    return chosen == null ? await _defaultDir() : Directory(chosen);
  }

  /// The path of the folder the user chose, or `null` for the app's own.
  Future<String?> chosenFolder() async {
    final chosen = await _meta.get(backupDirKey);
    return chosen == null || chosen.isEmpty ? null : chosen;
  }

  /// Remembers the folder the user chose (`null` goes back to the default).
  Future<void> chooseFolder(String? path) =>
      path == null ? _meta.remove(backupDirKey) : _meta.set(backupDirKey, path);

  /// The day of the last backup, or `null`.
  Future<LogicalDate?> lastBackupDay() async {
    final raw = await _meta.get(AppMetaKeys.lastBackupAt);
    final ms = raw == null ? null : int.tryParse(raw);
    return ms == null
        ? null
        : LogicalDate.fromDateTime(DateTime.fromMillisecondsSinceEpoch(ms));
  }

  /// Makes today's backup unless there already is one; returns the file or
  /// `null`. Never throws: a failure is logged.
  Future<File?> runIfDue() async {
    try {
      final today = LogicalDate.fromDateTime(_clock.now());
      if (await lastBackupDay() == today) return null;
      return await backupNow();
    } on Object catch (error, stack) {
      _logger.error(
        'backup',
        'The daily backup failed',
        error: error,
        stackTrace: stack,
      );
      return null;
    }
  }

  /// Writes a backup into the folder now and prunes old ones.
  Future<File> backupNow() async {
    final dir = await folder();
    await dir.create(recursive: true);
    final bytes = await _service.create();
    final file = File(
      '${dir.path}${Platform.pathSeparator}${backupFileName(_clock.now())}',
    );
    await file.writeAsBytes(bytes, flush: true);
    await prune(dir);
    return file;
  }

  /// Keeps the newest [autoBackupKeep] backups of [dir].
  Future<int> prune(Directory dir) async {
    final files = [
      for (final e in dir.listSync())
        if (e is File && _name.hasMatch(e.uri.pathSegments.last)) e,
    ]..sort((a, b) => b.path.compareTo(a.path));
    var removed = 0;
    for (final old in files.skip(autoBackupKeep)) {
      await old.delete();
      removed++;
    }
    return removed;
  }
}

/// SQLite keeps the schema version (`user_version`) as a 4-byte big-endian
/// number at offset 60 of the file header; `null` when there is no database.
int? storedSchemaVersion(File dbFile) {
  if (!dbFile.existsSync() || dbFile.lengthSync() < 64) return null;
  final raf = dbFile.openSync();
  try {
    raf.setPositionSync(60);
    final b = raf.readSync(4);
    return (b[0] << 24) | (b[1] << 16) | (b[2] << 8) | b[3];
  } finally {
    raf.closeSync();
  }
}

/// Before a schema upgrade the database file is copied (ROADMAP 1.11.6):
/// `pre_migration_v6_to_v7_<time>.sqlite` in [dir], the newest [keep] kept.
/// Returns the copy, or `null` when no upgrade is due.
Future<File?> backupBeforeMigration({
  required File dbFile,
  required int targetVersion,
  required Directory dir,
  required Clock clock,
  int keep = 3,
}) async {
  final stored = storedSchemaVersion(dbFile);
  if (stored == null || stored == 0 || stored >= targetVersion) return null;
  await dir.create(recursive: true);
  final at = clock.now();
  String two(int v) => v.toString().padLeft(2, '0');
  final day = '${at.year}${two(at.month)}${two(at.day)}';
  final stamp = '${day}_${two(at.hour)}${two(at.minute)}';
  final copy = File(
    '${dir.path}${Platform.pathSeparator}'
    'pre_migration_v${stored}_to_v${targetVersion}_$stamp.sqlite',
  );
  await dbFile.copy(copy.path);
  final copies = [
    for (final e in dir.listSync())
      if (e is File && e.uri.pathSegments.last.startsWith('pre_migration_')) e,
  ]..sort((a, b) => b.path.compareTo(a.path));
  for (final old in copies.skip(keep)) {
    await old.delete();
  }
  return copy;
}
