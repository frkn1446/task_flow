import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/backup/presentation/backup_providers.dart';
import 'package:task_flow/features/onboarding/presentation/onboarding_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The rows of one settings group on a common surface.
class SettingsCard extends StatelessWidget {
  const new({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // The rows keep room for their reset button at the right end.
    return AppCard(
      padding: EdgeInsets.only(left: context.tokens.space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// "Örnek verileri sil": one button that removes exactly the sample data.
class SampleRemoveRow extends ConsumerWidget {
  const new({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Tappable(
      onTap: () => unawaited(_remove(context, ref, l10n)),
      semanticLabel: label,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.space.sm),
        child: SizedBox(
          width: double.infinity,
          child: Text(
            label,
            style: tokens.typography.bodyStrong.copyWith(
              color: tokens.colors.danger,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final ok = await showConfirmDialog(
      context,
      title: l10n.sampleRemoveConfirmTitle,
      message: l10n.sampleRemoveConfirmMessage,
      confirmLabel: l10n.sampleRemove,
      destructive: true,
    );
    if (!ok) return;
    await ref.read(sampleDataServiceProvider).remove();
    ref.invalidate(sampleDataExistsProvider);
    unawaited(ref.read(undoSnackbarServiceProvider).show(l10n.sampleRemoved));
  }
}

/// Reset everything, export and import the settings (ROADMAP 4.3.2–4.3.3).
class SettingsTools extends ConsumerWidget {
  const new({super.key});

  void _say(WidgetRef ref, String text) =>
      unawaited(ref.read(undoSnackbarServiceProvider).show(text));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    Widget row(String label, Future<void> Function() action) => Tappable(
      onTap: () => unawaited(action()),
      semanticLabel: label,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.space.sm),
        child: SizedBox(
          width: double.infinity,
          child: Text(label, style: tokens.typography.bodyStrong),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row(l10n.settingsExport, () async {
          final text = await ref.read(settingsStoreProvider).exportJson();
          final saved = await ref
              .read(backupFilesProvider)
              .save(
                'task_flow_settings.json',
                Uint8List.fromList(utf8.encode(text)),
                mimeType: 'application/json',
              );
          if (saved) _say(ref, l10n.settingsExported);
        }),
        row(l10n.settingsImport, () async {
          final bytes = await ref.read(backupFilesProvider).pickBackup();
          if (bytes == null) return;
          final count = await ref
              .read(settingsStoreProvider)
              .importJson(utf8.decode(bytes, allowMalformed: true));
          _say(
            ref,
            count < 0
                ? l10n.settingsImportInvalid
                : l10n.settingsImported('$count'),
          );
        }),
        row(l10n.settingsResetAll, () async {
          final ok = await showConfirmDialog(
            context,
            title: l10n.settingsResetAllConfirmTitle,
            message: l10n.settingsResetAllConfirmMessage,
            confirmLabel: l10n.settingsResetAll,
            destructive: true,
          );
          if (!ok) return;
          await ref.read(settingsStoreProvider).resetAll();
          _say(ref, l10n.settingsResetAllDone);
        }),
      ],
    );
  }
}
