import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/db/db_providers.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/planning/presentation/plan_sync_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

part 'notification_permission.g.dart';

/// `ui_state` key: the Bugün strip was closed.
const permissionBannerDismissedKey = 'notification_banner_dismissed';

/// Whether the user closed the Bugün strip.
@riverpod
Stream<bool> permissionBannerDismissed(Ref ref) =>
    ref.watch(uiStateStoreProvider).watchFlag(permissionBannerDismissedKey);

/// Whether the system says notifications are off. `false` while unknown, so
/// nothing flashes at start.
bool _notificationsOff(WidgetRef ref) =>
    ref.watch(notificationStatusProvider).value?.enabled == false;

/// Shows the system dialog. When notifications stay off afterwards (refused,
/// or switched off for the app) and [openSettingsOnRefusal] is set, the
/// system screen opens: the dialog may not appear again.
Future<void> _allow(
  BuildContext context,
  WidgetRef ref, {
  bool openSettingsOnRefusal = true,
}) async {
  final port = ref.read(timerNotificationPortProvider);
  await port.requestPermission();
  final status = await port.status();
  if (!context.mounted) return;
  ref.invalidate(notificationStatusProvider);
  if (!status.enabled && openSettingsOnRefusal) {
    await port.openSettings(SystemSettingsPage.notifications);
  }
}

/// The explained request on the last screen of the introduction. The start
/// buttons below it skip it. Nothing shows where no permission is needed.
class OnboardingPermission extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<OnboardingPermission> createState() =>
      _OnboardingPermissionState();
}

class _OnboardingPermissionState extends ConsumerState<OnboardingPermission> {
  /// Set once the screen showed the request, to confirm a grant.
  bool _wasOff = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final off = _notificationsOff(ref);
    _wasOff = _wasOff || off;
    if (!_wasOff) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: tokens.space.lg),
      child: off
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.notifPermOnbBody, style: tokens.typography.meta),
                SizedBox(height: tokens.space.xs),
                AppButton(
                  label: l10n.timerPermAllow,
                  small: true,
                  kind: ButtonKind.soft,
                  onPressed: () => unawaited(
                    _allow(context, ref, openSettingsOnRefusal: false),
                  ),
                ),
              ],
            )
          : Text(l10n.notifPermGranted, style: tokens.typography.meta),
    );
  }
}

/// Settings → Bildirimler: the "İzin ver" line while notifications are off.
class NotificationPermissionRow extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!_notificationsOff(ref)) return const SizedBox.shrink();
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.space.rowPaddingV),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.notifPermRowTitle,
                  style: tokens.typography.bodyStrong,
                ),
                Text(l10n.notifPermRowBody, style: tokens.typography.caption),
              ],
            ),
          ),
          SizedBox(width: tokens.space.sm),
          AppButton(
            label: l10n.timerPermAllow,
            small: true,
            onPressed: () => unawaited(_allow(context, ref)),
          ),
        ],
      ),
    );
  }
}

/// Bugün: a strip while notifications are off although planning
/// notifications are on; closing it is remembered.
class TodayPermissionBanner extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!_notificationsOff(ref)) return const SizedBox.shrink();
    final dismissed = ref.watch(permissionBannerDismissedProvider).value;
    final s = ref.watch(notificationSettingsProvider);
    final wanted =
        s.evening ||
        s.morning ||
        s.summary ||
        s.weekly ||
        s.reminders ||
        s.nudge;
    if (dismissed != false || !wanted) return const SizedBox.shrink();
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.notifPermBanner, style: tokens.typography.meta),
          SizedBox(height: tokens.space.xs),
          Wrap(
            spacing: tokens.space.xs,
            children: [
              AppButton(
                label: l10n.timerPermAllow,
                small: true,
                onPressed: () => unawaited(_allow(context, ref)),
              ),
              AppButton(
                label: l10n.notifPermDismiss,
                small: true,
                kind: ButtonKind.soft,
                onPressed: () => unawaited(
                  ref
                      .read(uiStateStoreProvider)
                      .setFlag(permissionBannerDismissedKey, value: true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
