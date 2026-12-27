import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/backup/backup.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/backup/presentation/backup_providers.dart';
import 'package:task_flow/features/backup/presentation/logs_screen.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/features/today/presentation/today_header.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the backup screen.
const backupLocation = '/backup';

/// Backup and export (ROADMAP 1.11): a zip of everything, restore with
/// "Tam değiştir" or "Birleştir", the daily backup, CSV and the error log.
class BackupScreen extends ConsumerWidget {
  const new({super.key});

  void _say(WidgetRef ref, String message) =>
      unawaited(ref.read(undoSnackbarServiceProvider).show(message));

  Future<void> _export(WidgetRef ref, AppLocalizations l10n) async {
    final service = ref.read(backupServiceProvider);
    final bytes = await service.create();
    final saved = await ref
        .read(backupFilesProvider)
        .save(backupFileName(ref.read(clockProvider).now()), bytes);
    ref.invalidate(backupStatusProvider);
    if (saved) _say(ref, l10n.backupSaved);
  }

  Future<void> _import(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final bytes = await ref.read(backupFilesProvider).pickBackup();
    if (bytes == null || !context.mounted) return;
    final service = ref.read(backupServiceProvider);
    final BackupManifest manifest;
    try {
      manifest = service.validate(bytes);
    } on BackupFormatException catch (e) {
      ref
          .read(appLoggerProvider)
          .warning('backup', 'A chosen file was refused', error: e);
      _say(
        ref,
        e.message.contains('newer') ? l10n.backupNewer : l10n.backupInvalid,
      );
      return;
    }
    final total = manifest.tableCounts.values.fold(0, (a, b) => a + b);
    final date = todayDateText(
      l10n,
      LogicalDate.fromDateTime(manifest.createdAt.toLocal()),
    );
    final mode = await showAppBottomSheet<ImportMode>(
      context,
      title: l10n.backupImportTitle,
      builder: (sheet) {
        final tokens = sheet.tokens;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            tokens.space.pageGutter,
            0,
            tokens.space.pageGutter,
            tokens.space.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.backupImportInfo(date, total),
                style: tokens.typography.body,
              ),
              SizedBox(height: tokens.space.md),
              AppButton(
                label: l10n.backupModeMerge,
                expand: true,
                onPressed: () => Navigator.of(sheet).pop(ImportMode.merge),
              ),
              Text(l10n.backupModeMergeHint, style: tokens.typography.meta),
              SizedBox(height: tokens.space.sm),
              AppButton(
                label: l10n.backupModeReplace,
                expand: true,
                kind: ButtonKind.soft,
                onPressed: () => Navigator.of(sheet).pop(ImportMode.replace),
              ),
              Text(l10n.backupModeReplaceHint, style: tokens.typography.meta),
            ],
          ),
        );
      },
    );
    if (mode == null || !context.mounted) return;
    if (mode == ImportMode.replace) {
      final ok = await showConfirmDialog(
        context,
        title: l10n.backupModeReplace,
        message: l10n.backupReplaceConfirm,
        confirmLabel: l10n.backupModeReplace,
        destructive: true,
      );
      if (!ok) return;
    }
    final ImportResult result;
    try {
      result = await service.restore(bytes, mode);
    } on BackupFormatException catch (e, stack) {
      // Nothing was written: the restore is one transaction (DNT-33).
      ref
          .read(appLoggerProvider)
          .error(
            'backup',
            'The restore was refused',
            error: e,
            stackTrace: stack,
          );
      _say(ref, l10n.backupInvalid);
      return;
    }
    await _settleTimers(ref);
    ref.invalidate(backupStatusProvider);
    _say(ref, l10n.backupImported(result.rows, result.files));
  }

  /// The timers are other ones now: leftovers of an old version end as they
  /// do at the start of the app, and the notification shows what runs.
  Future<void> _settleTimers(WidgetRef ref) async {
    final work = ref.read(workServiceProvider);
    try {
      await work.cleanUp();
      await work.closeStale(ref.read(todayProvider));
      await work.timer.sync();
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'backup',
            'Settling the timers after a restore failed',
            error: error,
            stackTrace: stack,
          );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(backupStatusProvider).value;
    final auto = ref.read(autoBackupProvider);

    Widget block(String title, String hint, List<Widget> buttons) => AppCard(
      margin: EdgeInsets.only(bottom: tokens.space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: tokens.typography.bodyStrong),
          SizedBox(height: tokens.space.xxs),
          Text(hint, style: tokens.typography.meta),
          SizedBox(height: tokens.space.xs),
          Wrap(
            spacing: tokens.space.xs,
            runSpacing: tokens.space.xs,
            children: buttons,
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: tokens.colors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.space.xs,
                tokens.space.xs,
                tokens.space.pageGutter,
                tokens.space.xs,
              ),
              child: Row(
                children: [
                  Tappable(
                    onTap: context.closeScreen,
                    semanticLabel: l10n.runClose,
                    child: AppIcon(AppIcons.close, color: tokens.colors.text),
                  ),
                  Expanded(
                    child: Text(
                      l10n.backupTitle,
                      style: tokens.typography.heading,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  tokens.space.pageGutter,
                  tokens.space.xs,
                  tokens.space.pageGutter,
                  tokens.space.xxl,
                ),
                children: [
                  block(l10n.backupExport, l10n.backupExportHint, [
                    AppButton(
                      label: l10n.backupExport,
                      onPressed: () => unawaited(_export(ref, l10n)),
                    ),
                  ]),
                  block(l10n.backupImport, l10n.backupImportHint, [
                    AppButton(
                      label: l10n.backupImport,
                      kind: ButtonKind.soft,
                      onPressed: () => unawaited(_import(context, ref, l10n)),
                    ),
                  ]),
                  block(
                    l10n.backupAutoTitle,
                    [
                      if (status?.$1 case final day?)
                        l10n.backupAutoLast(todayDateText(l10n, day))
                      else
                        l10n.backupAutoNever,
                      if (status != null)
                        l10n.backupAutoFolder(
                          status.$2 ?? l10n.backupAutoOwnFolder,
                        ),
                    ].join('\n'),
                    [
                      AppButton(
                        label: l10n.backupAutoNow,
                        small: true,
                        kind: ButtonKind.soft,
                        onPressed: () => unawaited(() async {
                          await auto.backupNow();
                          ref.invalidate(backupStatusProvider);
                          _say(ref, l10n.backupSaved);
                        }()),
                      ),
                      AppButton(
                        label: l10n.backupAutoChoose,
                        small: true,
                        kind: ButtonKind.soft,
                        onPressed: () => unawaited(() async {
                          final dir = await ref
                              .read(backupFilesProvider)
                              .pickDirectory();
                          if (dir == null) return;
                          await auto.chooseFolder(dir);
                          ref.invalidate(backupStatusProvider);
                        }()),
                      ),
                      if (status?.$2 != null)
                        AppButton(
                          label: l10n.backupAutoDefault,
                          small: true,
                          kind: ButtonKind.soft,
                          onPressed: () => unawaited(() async {
                            await auto.chooseFolder(null);
                            ref.invalidate(backupStatusProvider);
                          }()),
                        ),
                    ],
                  ),
                  block(l10n.backupCsv, l10n.backupCsvHint, [
                    AppButton(
                      label: l10n.backupCsv,
                      kind: ButtonKind.soft,
                      onPressed: () => unawaited(() async {
                        final csv = ref.read(csvExportProvider);
                        final saved = await ref
                            .read(backupFilesProvider)
                            .save(csv.fileName, await csv.zip());
                        if (saved) _say(ref, l10n.backupSaved);
                      }()),
                    ),
                  ]),
                  Tappable(
                    onTap: () => unawaited(context.push(logsLocation)),
                    semanticLabel: l10n.backupLogs,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: tokens.space.sm),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.backupLogs,
                              style: tokens.typography.bodyStrong,
                            ),
                          ),
                          AppIcon(
                            AppIcons.chevronRight,
                            size: 18,
                            color: tokens.colors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
