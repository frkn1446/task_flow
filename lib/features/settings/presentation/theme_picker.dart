import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/settings/presentation/setting_labels.dart';
import 'package:task_flow/features/settings/presentation/theme_gallery_screen.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Opens the theme picker: the five themes as small previews drawn in their
/// own colours and fonts; tapping one applies it.
Future<void> showThemePicker(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showAppBottomSheet<void>(
    context,
    title: l10n.themePickerTitle,
    builder: (context) => const _ThemeList(),
  );
}

class _ThemeList extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final current = ref.watch(selectedThemeIdProvider);
    final brightness = Theme.of(context).brightness;
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: EdgeInsets.only(bottom: tokens.space.xs),
            child: AppButton(
              label: l10n.themeGalleryOpen,
              small: true,
              kind: ButtonKind.soft,
              onPressed: () {
                Navigator.of(context).pop();
                unawaited(context.push(themeGalleryLocation));
              },
            ),
          ),
        ),
        for (final id in AppThemeId.values)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.space.xs),
            child: _ThemePreview(
              preview: resolveTokens(id, brightness),
              selected: id == current,
              onTap: () {
                unawaited(
                  ref
                      .read(settingsStoreProvider)
                      .write<Object>(AppSettings.theme, id.id),
                );
                Navigator.of(context).pop();
              },
            ),
          ),
      ],
    );
  }
}

class _ThemePreview extends StatelessWidget {
  const new({
    required this.preview,
    required this.selected,
    required this.onTap,
  });

  /// The theme to show, in its own colours.
  final ThemeTokens preview;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final host = context.tokens;
    final labels = SettingLabels(AppLocalizations.of(context));
    final colors = preview.colors;
    final name = labels.option(AppSettings.theme, preview.themeId.id);
    return Tappable(
      onTap: onTap,
      semanticLabel: name,
      selected: selected,
      minSize: 56,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(host.space.sm),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(preview.radii.card.clamp(8, 20)),
          border: Border.all(
            color: selected ? host.colors.accentText : colors.controlBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(child: Text(name, style: preview.typography.bodyStrong)),
            for (final accent in colors.accentOptions)
              Container(
                width: 14,
                height: 14,
                margin: const EdgeInsets.only(left: 6),
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
            if (selected) ...[
              SizedBox(width: host.space.sm),
              AppIcon(AppIcons.check, size: 18, color: host.colors.accentText),
            ],
          ],
        ),
      ),
    );
  }
}
