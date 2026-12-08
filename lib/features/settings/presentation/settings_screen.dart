import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/backup/presentation/backup_providers.dart';
import 'package:task_flow/features/backup/presentation/backup_screen.dart';
import 'package:task_flow/features/locked_days/presentation/locked_days_screen.dart';
import 'package:task_flow/features/logbook/presentation/logbook_screen.dart';
import 'package:task_flow/features/onboarding/presentation/battery_guide_screen.dart';
import 'package:task_flow/features/onboarding/presentation/onboarding_providers.dart';
import 'package:task_flow/features/planning/presentation/notification_permission.dart';
import 'package:task_flow/features/search/presentation/search_screen.dart';
import 'package:task_flow/features/settings/domain/settings_search.dart';
import 'package:task_flow/features/settings/presentation/setting_labels.dart';
import 'package:task_flow/features/settings/presentation/setting_row.dart';
import 'package:task_flow/features/trash/presentation/trash_screen.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the component gallery (developer menu).
const galleryLocation = '/dev/gallery';

/// The settings tab (DESIGN §3.12): every setting of the registry, grouped,
/// with search and per-row "varsayılana dön". New registry entries show up
/// here without any screen change. The developer menu entry at the bottom
/// opens the component gallery.
class SettingsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _query = '';

  /// Whether [def] matches the search: title, description, group name or any
  /// option label.
  bool _matches(SettingLabels labels, SettingDef<Object> def) => matchesSearch([
    labels.title(def),
    labels.description(def),
    labels.group(def.group),
    for (final option in def.choices) labels.option(def, option),
  ], _query);

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final labels = SettingLabels(l10n);

    final sections = <(SettingGroup, List<SettingDef<Object>>)>[
      for (final group in SettingGroup.values)
        (
          group,
          AppSettings.inGroup(group)
              .where((def) => _matches(labels, def))
              .toList(),
        ),
    ].where((section) => section.$2.isNotEmpty).toList();
    final links = [
      (l10n.settingsSearchLink, searchLocation),
      (l10n.settingsLogbookLink, logbookLocation),
      (l10n.lockedTitle, lockedDaysLocation),
      (l10n.settingsTrashLink, trashLocation),
      (l10n.backupTitle, backupLocation),
      (l10n.batteryGuideLink, batteryGuideLocation),
      (l10n.settingsGallery, galleryLocation),
    ].where((link) => matchesSearch([link.$1], _query)).toList();

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(l10n.settingsTitle),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.space.pageGutter),
            child: AppSearchField(
              hint: l10n.settingsSearchHint,
              clearLabel: l10n.settingsSearchClear,
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          SizedBox(height: tokens.space.xs),
          Expanded(
            child: sections.isEmpty && links.isEmpty
                ? EmptyState(title: l10n.settingsSearchEmpty)
                : ListView(
                    padding: EdgeInsets.fromLTRB(
                      tokens.space.pageGutter,
                      tokens.space.xs,
                      tokens.space.pageGutter,
                      tokens.space.xxl * 3,
                    ),
                    children: [
                      for (final (group, defs) in sections) ...[
                        SectionHeader(labels.group(group)),
                        _GroupCard(
                          children: [
                            if (group == SettingGroup.notifications)
                              const NotificationPermissionRow(),
                            for (final (i, def) in defs.indexed)
                              SettingRow(
                                key: ValueKey(def.key),
                                def: def,
                                divider: i < defs.length - 1,
                              ),
                          ],
                        ),
                      ],
                      if (links.isNotEmpty) ...[
                        SectionHeader(l10n.settingsTools),
                        _GroupCard(
                          children: [
                            for (final (label, location) in links)
                              _LinkRow(label: label, location: location),
                            if (ref.watch(sampleDataExistsProvider).value ??
                                false)
                              _SampleRemoveRow(label: l10n.sampleRemove),
                            const _SettingsTools(),
                          ],
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// The rows of one settings group on a common surface.
class _GroupCard extends StatelessWidget {
  const new({required this.children});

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

/// A line of the tools list that opens another screen.
class _LinkRow extends StatelessWidget {
  const new({required this.label, required this.location});

  final String label;
  final String location;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Tappable(
      onTap: () => unawaited(context.push(location)),
      semanticLabel: label,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.space.sm),
        child: SizedBox(
          width: double.infinity,
          child: Row(
            children: [
              Expanded(child: Text(label, style: tokens.typography.bodyStrong)),
              AppIcon(
                AppIcons.chevronRight,
                size: 18,
                color: tokens.colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Örnek verileri sil": one button that removes exactly the sample data.
class _SampleRemoveRow extends ConsumerWidget {
  const new({required this.label});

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
class _SettingsTools extends ConsumerWidget {
  const new();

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
