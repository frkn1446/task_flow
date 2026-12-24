import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/planning/presentation/notification_permission.dart';
import 'package:task_flow/features/settings/presentation/advanced_settings_screen.dart';
import 'package:task_flow/features/settings/presentation/setting_row.dart';
import 'package:task_flow/features/settings/presentation/settings_tools.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the settings.
const settingsLocation = '/settings';

/// The settings of the first page (DNT-34 F4): what is changed now and
/// then. With the notification permission and "Gelişmiş" they stay within
/// twelve lines.
final List<SettingDef<Object>> mainSettings = List.unmodifiable([
  AppSettings.theme,
  AppSettings.themeMode,
  AppSettings.textScale,
  AppSettings.wakeEnd,
  AppSettings.notifyReminders,
  AppSettings.notifyMorning,
  AppSettings.notifyEvening,
  AppSettings.timerAlertSound,
  AppSettings.timerVibrate,
]);

/// The settings (DESIGN §3.12): the few everyday ones; the rest is one tap
/// away.
class SettingsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: tokens.colors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(l10n.settingsTitle, onBack: context.closeScreen),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  tokens.space.pageGutter,
                  0,
                  tokens.space.pageGutter,
                  tokens.space.xxl,
                ),
                children: [
                  SettingsCard(
                    children: [
                      const NotificationPermissionRow(),
                      for (final def in mainSettings)
                        SettingRow(key: ValueKey(def.key), def: def),
                      Padding(
                        padding: EdgeInsets.only(right: tokens.space.sm),
                        child: LinkRow(
                          label: l10n.settingsAdvanced,
                          onTap: () =>
                              unawaited(context.push(advancedSettingsLocation)),
                        ),
                      ),
                    ],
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
