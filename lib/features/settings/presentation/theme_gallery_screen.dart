import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/settings/presentation/setting_labels.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the theme gallery.
const themeGalleryLocation = '/themes';

/// The theme gallery (ROADMAP 4.2.1): every theme with live sample rows
/// drawn by the real kit in that theme's tokens, in the current light or
/// dark mode; "Uygula" applies it.
class ThemeGalleryScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final host = context.tokens;
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(selectedThemeIdProvider);
    final brightness = Theme.of(context).brightness;
    final labels = SettingLabels(l10n);
    final gutter = host.space.pageGutter;
    return Scaffold(
      backgroundColor: host.colors.background,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(gutter, 0, gutter, host.space.xxl),
          children: [
            Row(
              children: [
                Tappable(
                  onTap: context.closeScreen,
                  semanticLabel: l10n.runClose,
                  minSize: 44,
                  child: AppIcon(AppIcons.close, color: host.colors.text),
                ),
                Expanded(
                  child: Text(
                    l10n.themeGalleryTitle,
                    style: host.typography.heading,
                  ),
                ),
              ],
            ),
            for (final id in AppThemeId.values)
              _ThemeCard(
                key: ValueKey('theme-card-${id.id}'),
                tokens: resolveTokens(id, brightness),
                name: labels.option(AppSettings.theme, id.id),
                selected: id == current,
                onApply: () => unawaited(
                  ref
                      .read(settingsStoreProvider)
                      .write<Object>(AppSettings.theme, id.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const new({
    required this.tokens,
    required this.name,
    required this.selected,
    required this.onApply,
    super.key,
  });

  final ThemeTokens tokens;
  final String name;
  final bool selected;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final host = context.tokens;
    final l10n = AppLocalizations.of(context);
    final data = buildThemeData(tokens);
    return Padding(
      padding: EdgeInsets.only(top: host.space.md),
      child: Theme(
        data: data,
        child: Builder(
          builder: (context) {
            final t = context.tokens;
            return Container(
              padding: EdgeInsets.all(t.space.sm),
              decoration: BoxDecoration(
                color: t.colors.background,
                borderRadius: BorderRadius.circular(t.radii.card),
                border: Border.all(
                  color: selected ? t.colors.accentStrong : t.colors.divider,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(name, style: t.typography.heading)),
                      if (selected)
                        Text(
                          l10n.themeGalleryApplied,
                          style: t.typography.caption,
                        )
                      else
                        AppButton(
                          label: l10n.themeGalleryApply,
                          small: true,
                          onPressed: onApply,
                        ),
                    ],
                  ),
                  SectionHeader(l10n.themeGallerySampleHeader),
                  TaskRow(
                    title: l10n.themeGallerySampleTask1,
                    duration: '30 dk',
                    priority: TaskPriority.high,
                  ),
                  TaskRow(
                    title: l10n.themeGallerySampleTask2,
                    duration: '45 dk',
                    tonalIndex: 1,
                  ),
                  TaskRow(
                    title: l10n.themeGallerySampleTask3,
                    state: TaskRowState.done,
                    tonalIndex: 2,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
