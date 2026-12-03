import 'dart:convert';

/// The backup layout (DATA_MODEL §10).
const backupFormatVersion = 1;
const backupManifestPath = 'manifest.json';
const backupDataFolder = 'data/';
const backupAttachmentsFolder = 'attachments/';

/// Tables a backup leaves out: `app_meta` is about this installation (device
/// id and class, last backup) and must not travel between devices.
const backupSkippedTables = {'app_meta'};

/// `task_flow_backup_20261203_0930.zip`.
String backupFileName(DateTime at) => 'task_flow_backup_${_stamp(at)}.zip';

String _stamp(DateTime at) {
  String two(int v) => v.toString().padLeft(2, '0');
  final day = '${at.year}${two(at.month)}${two(at.day)}';
  return '${day}_${two(at.hour)}${two(at.minute)}';
}

/// A file that is not a usable backup.
class BackupFormatException implements Exception {
  const new(this.message);

  final String message;

  @override
  String toString() => 'BackupFormatException: $message';
}

/// The `manifest.json` of a backup.
class BackupManifest {
  const new({
    required this.formatVersion,
    required this.schemaVersion,
    required this.appVersion,
    required this.deviceId,
    required this.createdAt,
    required this.tableCounts,
    required this.attachmentHashes,
  });

  factory fromJson(Map<String, dynamic> json) {
    try {
      return BackupManifest(
        formatVersion: json['format_version'] as int,
        schemaVersion: json['schema_version'] as int,
        appVersion: json['app_version'] as String,
        deviceId: json['device_id'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
        tableCounts: (json['tables'] as Map<String, dynamic>).map(
          (k, v) => MapEntry(k, v as int),
        ),
        attachmentHashes: (json['attachments'] as Map<String, dynamic>).map(
          (k, v) => MapEntry(k, v as String),
        ),
      );
    } on Object catch (error) {
      throw BackupFormatException('The manifest is damaged: $error');
    }
  }

  final int formatVersion;
  final int schemaVersion;
  final String appVersion;
  final String deviceId;
  final DateTime createdAt;

  /// Table name → number of rows (deleted ones included).
  final Map<String, int> tableCounts;

  /// Zip path of an attachment → sha256.
  final Map<String, String> attachmentHashes;

  String toJsonText() => const JsonEncoder.withIndent('  ').convert({
    'format_version': formatVersion,
    'schema_version': schemaVersion,
    'app_version': appVersion,
    'device_id': deviceId,
    'created_at': createdAt.toUtc().toIso8601String(),
    'tables': tableCounts,
    'attachments': attachmentHashes,
  });
}

/// What an import does with the data already there.
enum ImportMode {
  /// Everything on this device is replaced by the backup.
  replace,

  /// The backup is merged in: per record the newer `updated_at` wins.
  merge,
}

/// What an import did.
class ImportResult {
  const new({
    required this.rows,
    required this.files,
    required this.fromSchema,
  });

  final int rows;
  final int files;
  final int fromSchema;
}
