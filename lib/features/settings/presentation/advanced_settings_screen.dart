import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/locked_days/presentation/locked_days_screen.dart';
import 'package:task_flow/features/logbook/presentation/logbook_screen.dart';
import 'package:task_flow/features/onboarding/presentation/battery_guide_screen.dart';
import 'package:task_flow/features/onboarding/presentation/onboarding_providers.dart';
import 'package:task_flow/features/search/presentation/search_screen.dart';
import 'package:task_flow/features/settings/domain/settings_search.dart';
import 'package:task_flow/features/settings/presentation/setting_labels.dart';
import 'package:task_flow/features/settings/presentation/setting_row.dart';
import 'package:task_flow/features/settings/presentation/settings_screen.dart';
import 'package:task_flow/features/settings/presentation/settings_tools.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the component gallery (developer menu).
const galleryLocation = '/dev/gallery';

/// Location of the settings that are rarely changed.
const advancedSettingsLocation = '/settings/advanced';

/// "Gelişmiş" of the settings (DNT-34 F4): every setting of the registry
/// that is not on the first page, grouped, and the tools. The search looks
/// through all of them. New registry entries show up here by themselves.
class AdvancedSettingsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<AdvancedSettingsScreen> createState() =>
      _AdvancedSettingsScreenState();
}

class _AdvancedSettingsScreenState
    extends ConsumerState<AdvancedSettingsScreen> {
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
              .where(
                (def) => _query.trim().isEmpty
                    ? !mainSettings.contains(def)
                    : _matches(labels, def),
              )
              .toList(),
        ),
    ].where((section) => section.$2.isNotEmpty).toList();
    final links = [
      (l10n.settingsSearchLink, searchLocation),
      (l10n.settingsLogbookLink, logbookLocation),
      (l10n.lockedTitle, lockedDaysLocation),
      (l10n.batteryGuideLink, batteryGuideLocation),
      (l10n.settingsGallery, galleryLocation),
    ].where((link) => matchesSearch([link.$1], _query)).toList();
    final samples =
        (ref.watch(sampleDataExistsProvider).value ?? false) &&
        matchesSearch([l10n.sampleRemove], _query);

    return Scaffold(
      backgroundColor: tokens.colors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(l10n.settingsAdvanced, onBack: context.closeScreen),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.space.pageGutter,
              ),
              child: AppSearchField(
                hint: l10n.settingsSearchHint,
                clearLabel: l10n.settingsSearchClear,
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            SizedBox(height: tokens.space.xs),
            Expanded(
              child: sections.isEmpty && links.isEmpty && !samples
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
                          SettingsCard(
                            children: [
                              for (final (i, def) in defs.indexed)
                                SettingRow(
                                  key: ValueKey(def.key),
                                  def: def,
                                  divider: i < defs.length - 1,
                                ),
                            ],
                          ),
                        ],
                        if (links.isNotEmpty || samples) ...[
                          SectionHeader(l10n.settingsTools),
                          SettingsCard(
                            children: [
                              for (final (label, location) in links)
                                LinkRow(
                                  label: label,
                                  onTap: () =>
                                      unawaited(context.push(location)),
                                ),
                              if (samples)
                                SampleRemoveRow(label: l10n.sampleRemove),
                              if (links.isNotEmpty) const SettingsTools(),
                            ],
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
