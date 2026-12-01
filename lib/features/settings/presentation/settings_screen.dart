import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/settings/domain/settings_search.dart';
import 'package:task_flow/features/settings/presentation/setting_labels.dart';
import 'package:task_flow/features/settings/presentation/setting_row.dart';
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
    final showGallery = matchesSearch([l10n.settingsGallery], _query);

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              tokens.space.pageGutter,
              tokens.space.xl,
              tokens.space.pageGutter,
              tokens.space.sm,
            ),
            child: Text(l10n.settingsTitle, style: tokens.typography.display),
          ),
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
            child: sections.isEmpty && !showGallery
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
                        for (final def in defs)
                          SettingRow(key: ValueKey(def.key), def: def),
                      ],
                      if (showGallery)
                        Padding(
                          padding: EdgeInsets.only(top: tokens.space.lg),
                          child: Tappable(
                            onTap: () => context.push(galleryLocation),
                            semanticLabel: l10n.settingsGallery,
                            child: SizedBox(
                              width: double.infinity,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      l10n.settingsGallery,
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
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
