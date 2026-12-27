import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/backup/backup.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/logging/logging_providers.dart';
import 'package:task_flow/features/onboarding/presentation/onboarding_providers.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';

part 'backup_providers.g.dart';

/// The version written into every backup.
const appVersion = '1.1.2';

/// The system save/choose dialogs; tests override it with a fake.
@Riverpod(keepAlive: true)
BackupFiles backupFiles(Ref ref) => const SystemBackupFiles();

@Riverpod(keepAlive: true)
BackupService backupService(Ref ref) => BackupService(
  ref.watch(appDatabaseProvider),
  ref.watch(clockProvider),
  ref.watch(appMetaStoreProvider),
  ref.watch(attachmentsRootProvider),
  appVersion,
);

/// The app's own backup folder (`<documents>/backups`).
@Riverpod(keepAlive: true)
Future<Directory> Function() defaultBackupDir(Ref ref) => () async {
  final docs = await getApplicationDocumentsDirectory();
  return Directory('${docs.path}${Platform.pathSeparator}backups');
};

@Riverpod(keepAlive: true)
AutoBackup autoBackup(Ref ref) => AutoBackup(
  ref.watch(backupServiceProvider),
  ref.watch(appMetaStoreProvider),
  ref.watch(clockProvider),
  ref.watch(appLoggerProvider),
  ref.watch(defaultBackupDirProvider),
);

@Riverpod(keepAlive: true)
CsvExport csvExport(Ref ref) =>
    CsvExport(ref.watch(appDatabaseProvider), ref.watch(clockProvider));

/// The day of the last backup and the folder the user chose for the next one
/// (`null`: the app's own).
@riverpod
Future<(LogicalDate?, String?)> backupStatus(Ref ref) async {
  final auto = ref.watch(autoBackupProvider);
  return (await auto.lastBackupDay(), await auto.chosenFolder());
}

/// Where the log files are (`<support>/logs`); tests override it.
@Riverpod(keepAlive: true)
Future<Directory> Function() logDirectory(Ref ref) => () async {
  final support = await getApplicationSupportDirectory();
  return Directory('${support.path}${Platform.pathSeparator}logs');
};
