import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// A quiet strip that says notifications are off, with a shortcut to the
/// system screen (ROADMAP 1.8.12). Nothing shows while they are on.
class NotificationBanner extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(notificationStatusProvider).value;
    if (status == null || status.enabled) return const SizedBox.shrink();
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        0,
        tokens.space.pageGutter,
        tokens.space.xs,
      ),
      padding: EdgeInsets.all(tokens.space.sm),
      decoration: BoxDecoration(
        color: tokens.colors.surfaceMuted,
        borderRadius: BorderRadius.circular(tokens.radii.card),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(l10n.timerPermBanner, style: tokens.typography.meta),
          ),
          SizedBox(width: tokens.space.xs),
          AppButton(
            label: l10n.timerPermOpenSettings,
            small: true,
            kind: ButtonKind.soft,
            onPressed: () => unawaited(
              ref
                  .read(timerNotificationPortProvider)
                  .openSettings(SystemSettingsPage.notifications),
            ),
          ),
        ],
      ),
    );
  }
}
