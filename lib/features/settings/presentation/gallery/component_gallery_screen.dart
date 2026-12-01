import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/settings/presentation/gallery/kit_sheet.dart';
import 'package:task_flow/features/settings/presentation/setting_labels.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Developer menu: every kit component in any of the five themes, light or
/// dark, without touching the saved settings (ROADMAP 0.4.5).
class ComponentGalleryScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<ComponentGalleryScreen> createState() => _ComponentGalleryScreenState();
}

class _ComponentGalleryScreenState extends State<ComponentGalleryScreen> {
  AppThemeId? _theme;
  bool? _dark;

  @override
  Widget build(BuildContext context) {
    final host = context.tokens;
    final l10n = AppLocalizations.of(context);
    final labels = SettingLabels(l10n);
    final id = _theme ?? host.themeId;
    final dark = _dark ?? host.isDark;
    final shown = resolveTokens(id, dark ? Brightness.dark : Brightness.light);
    return Scaffold(
      backgroundColor: host.colors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                host.space.pageGutter,
                host.space.sm,
                host.space.pageGutter,
                host.space.xs,
              ),
              child: Wrap(
                spacing: host.space.xs,
                runSpacing: host.space.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final option in AppThemeId.values)
                    AppChip(
                      labels.option(AppSettings.theme, option.id),
                      accent: option == id,
                      onTap: () => setState(() => _theme = option),
                    ),
                  AppChip(
                    l10n.galleryDarkLabel,
                    accent: dark,
                    onTap: () => setState(() => _dark = !dark),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Theme(
                data: buildThemeData(shown),
                child: const SingleChildScrollView(child: KitSheet()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
