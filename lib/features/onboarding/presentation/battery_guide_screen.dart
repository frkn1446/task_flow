import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the Samsung battery guide.
const batteryGuideLocation = '/battery-guide';

/// Step-by-step Samsung battery guide (ROADMAP 1.10.3). The buttons only
/// open the system screens; nothing is changed by the app (DNT-26).
class BatteryGuideScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final port = ref.read(timerNotificationPortProvider);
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
                      l10n.batteryGuideTitle,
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
                  0,
                  tokens.space.pageGutter,
                  tokens.space.xxl,
                ),
                children: [
                  Text(l10n.batteryGuideIntro, style: tokens.typography.body),
                  SizedBox(height: tokens.space.md),
                  Text(l10n.batteryStep1, style: tokens.typography.body),
                  SizedBox(height: tokens.space.xs),
                  AppButton(
                    label: l10n.batteryOpenApp,
                    kind: ButtonKind.soft,
                    small: true,
                    onPressed: () => unawaited(
                      port.openSettings(SystemSettingsPage.battery),
                    ),
                  ),
                  SizedBox(height: tokens.space.md),
                  Text(l10n.batteryStep2, style: tokens.typography.body),
                  SizedBox(height: tokens.space.md),
                  Text(l10n.batteryStep3, style: tokens.typography.body),
                  SizedBox(height: tokens.space.xs),
                  AppButton(
                    label: l10n.batteryOpenNotifications,
                    kind: ButtonKind.soft,
                    small: true,
                    onPressed: () => unawaited(
                      port.openSettings(SystemSettingsPage.notifications),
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
