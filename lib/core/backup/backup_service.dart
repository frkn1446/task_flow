import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:task_flow/core/backup/backup_format.dart';
import 'package:task_flow/core/clock/clock.dart';
import 'package:task_flow/core/db/app_database.dart';
import 'package:task_flow/core/db/app_meta_store.dart';

/// Makes and reads backup zips (ROADMAP 1.11.1–1.11.2): every table as JSON
/// (deleted rows too) and the attachment files, with a manifest that lets
/// the import check the file before it touches anything.
class BackupService {
  new(
    this._db,
    this._clock,
    this._meta,
    this._attachmentsRoot,
    this._appVersion,
  );

  final AppDatabase _db;
  final Clock _clock;
  final AppMetaStore _meta;
  final Future<Directory> Function() _attachmentsRoot;
  final String _appVersion;

  Iterable<String> get _tables => [
    for (final t in _db.allTables)
      if (!backupSkippedTables.contains(t.actualTableName)) t.actualTableName,
  ];

  /// The whole database and every attachment file as zip bytes.
  Future<Uint8List> create() async {
    final archive = Archive();
    final counts = <String, int>{};
    for (final table in _tables) {
      final rows = await _db.customSelect('SELECT * FROM "$table"').get();
      counts[table] = rows.length;
      final bytes = utf8.encode(jsonEncode([for (final r in rows) r.data]));
      archive.addFile(
        ArchiveFile('$backupDataFolder$table.json', bytes.length, bytes),
      );
    }

    final hashes = <String, String>{};
    final root = await _attachmentsRoot();
    final files = await _db
        .customSelect('SELECT rel_path FROM attachments')
        .get();
    for (final row in files) {
      final rel = row.read<String>('rel_path');
      final file = File('${root.path}${Platform.pathSeparator}$rel');
      if (!file.existsSync()) continue;
      final bytes = await file.readAsBytes();
      hashes[rel] = sha256.convert(bytes).toString();
      archive.addFile(
        ArchiveFile('$backupAttachmentsFolder$rel', bytes.length, bytes),
      );
    }

    final manifest = BackupManifest(
      formatVersion: backupFormatVersion,
      schemaVersion: _db.schemaVersion,
      appVersion: _appVersion,
      deviceId: await _meta.get(AppMetaKeys.deviceId) ?? 'unknown-device',
      createdAt: _clock.now(),
      tableCounts: counts,
      attachmentHashes: hashes,
    );
    final text = utf8.encode(manifest.toJsonText());
    archive.addFile(ArchiveFile(backupManifestPath, text.length, text));
    await _meta.set(
      AppMetaKeys.lastBackupAt,
      _clock.now().toUtc().millisecondsSinceEpoch.toString(),
    );
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  Archive _open(Uint8List bytes) {
    try {
      final archive = ZipDecoder().decodeBytes(bytes);
      if (archive.isEmpty) throw const FormatException('empty');
      return archive;
    } on Object {
      throw const BackupFormatException('This is not a backup zip');
    }
  }

  /// Checks [bytes] and returns its manifest, or throws
  /// [BackupFormatException]: not a zip, no or damaged manifest, a format or
  /// schema newer than this app, a missing table file or a changed
  /// attachment.
  BackupManifest validate(Uint8List bytes) {
    final archive = _open(bytes);
    final manifestFile = archive.findFile(backupManifestPath);
    if (manifestFile == null) {
      throw const BackupFormatException('There is no manifest in the zip');
    }
    final Map<String, dynamic> json;
    try {
      json = jsonDecode(
        utf8.decode(manifestFile.content as List<int>),
      ) as Map<String, dynamic>;
    } on Object {
      throw const BackupFormatException('The manifest is not readable');
    }
    final manifest = BackupManifest.fromJson(json);
    if (manifest.formatVersion > backupFormatVersion) {
      throw const BackupFormatException(
        'The backup is from a newer version of the app',
      );
    }
    if (manifest.schemaVersion > _db.schemaVersion) {
      throw const BackupFormatException(
        'The backup is from a newer version of the app',
      );
    }
    for (final MapEntry(key: table, value: count)
        in manifest.tableCounts.entries) {
      if (_rows(archive, table).length != count) {
        throw BackupFormatException('The data of "$table" is incomplete');
      }
    }
    for (final entry in manifest.attachmentHashes.entries) {
      final file = archive.findFile('$backupAttachmentsFolder${entry.key}');
      if (file == null) {
        throw BackupFormatException('The file ${entry.key} is missing');
      }
      final hash = sha256.convert(file.content as List<int>).toString();
      if (hash != entry.value) {
        throw BackupFormatException('The file ${entry.key} is damaged');
      }
    }
    return manifest;
  }

  /// The rows of [table] in [archive]; throws [BackupFormatException] when
  /// the file is missing or is not a JSON list of rows.
  List<Map<String, dynamic>> _rows(Archive archive, String table) {
    final file = archive.findFile('$backupDataFolder$table.json');
    if (file == null) {
      throw BackupFormatException('The data of "$table" is missing');
    }
    try {
      final decoded = jsonDecode(utf8.decode(file.content as List<int>));
      return (decoded as List<dynamic>).cast<Map<String, dynamic>>().toList();
    } on Object {
      throw BackupFormatException('The data of "$table" is damaged');
    }
  }

  /// Puts the backup in [bytes] into the database and the attachment folder.
  /// An older schema is fine: columns the backup lacks take their defaults and
  /// tables this version no longer has are ignored.
  ///
  /// All rows go in one transaction: when the database refuses one, nothing
  /// changes and a [BackupFormatException] says so (DNT-33).
  Future<ImportResult> restore(Uint8List bytes, ImportMode mode) async {
    final manifest = validate(bytes);
    final archive = _open(bytes);
    var rows = 0;
    try {
      await _db.transaction(() async {
        if (mode == ImportMode.replace) {
          for (final table in _tables) {
            await _db.customStatement('DELETE FROM "$table"');
          }
        }
        for (final table in _tables) {
          // A table newer than the backup has no file.
          if (!manifest.tableCounts.containsKey(table)) continue;
          rows += await _insert(table, _rows(archive, table), mode);
        }
      });
    } on BackupFormatException {
      rethrow;
    } on Object catch (error) {
      throw BackupFormatException('The database refused the backup: $error');
    }

    final root = await _attachmentsRoot();
    var files = 0;
    for (final rel in manifest.attachmentHashes.keys) {
      final target = File('${root.path}${Platform.pathSeparator}$rel');
      if (mode == ImportMode.merge && target.existsSync()) continue;
      final content =
          archive.findFile('$backupAttachmentsFolder$rel')!.content
              as List<int>;
      await target.parent.create(recursive: true);
      await target.writeAsBytes(content, flush: true);
      files++;
    }
    _db.markTablesUpdated(_db.allTables);
    return ImportResult(
      rows: rows,
      files: files,
      fromSchema: manifest.schemaVersion,
    );
  }

  Future<int> _insert(
    String table,
    List<Map<String, dynamic>> rows,
    ImportMode mode,
  ) async {
    if (rows.isEmpty) return 0;
    final info = await _db.customSelect('PRAGMA table_info("$table")').get();
    final columns = [for (final c in info) c.read<String>('name')];
    final keys = [
      for (final c in info)
        if (c.read<int>('pk') > 0) c.read<String>('name'),
    ];
    final hasUpdatedAt = columns.contains('updated_at');
    var count = 0;
    for (final row in rows) {
      final present = [
        for (final c in columns)
          if (row.containsKey(c)) c,
      ];
      final names = present.map((c) => '"$c"').join(', ');
      final marks = List.filled(present.length, '?').join(', ');
      final values = [for (final c in present) _sqlValue(row[c])];
      final String sql;
      if (mode == ImportMode.replace || keys.isEmpty) {
        sql = 'INSERT OR REPLACE INTO "$table" ($names) VALUES ($marks)';
      } else if (hasUpdatedAt && present.contains('updated_at')) {
        final updates = present
            .where((c) => !keys.contains(c))
            .map((c) => '"$c" = excluded."$c"')
            .join(', ');
        sql =
            'INSERT INTO "$table" ($names) VALUES ($marks) '
            'ON CONFLICT(${keys.map((k) => '"$k"').join(', ')}) '
            '${updates.isEmpty ? 'DO NOTHING' : 'DO UPDATE SET $updates '
                      'WHERE excluded."updated_at" > "$table"."updated_at"'}';
      } else {
        sql = 'INSERT OR IGNORE INTO "$table" ($names) VALUES ($marks)';
      }
      await _db.customStatement(sql, values);
      count++;
    }
    return count;
  }

  static Object? _sqlValue(Object? value) =>
      value is bool ? (value ? 1 : 0) : value;
}
