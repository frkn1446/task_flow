import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/app/bootstrap.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';

// The notification permission on a real Android system, from a clean install:
// refused in the introduction, the strip on Bugün, then granted under
// Ayarlar → Bildirimler.
void main() {
  const banner = 'Bildirim izni yok: plan bildirimleri gelmeyecek.';
  const port = ChannelTimerNotificationPort();

  patrolTest('permission: introduction, Bugün strip, settings', ($) async {
    Future<void> waitFor(Finder finder, {bool gone = false}) async {
      for (var i = 0; i < 40; i++) {
        if (finder.evaluate().isEmpty == gone) return;
        await $.pump(const Duration(milliseconds: 500));
      }
      fail('Timed out (gone: $gone) waiting for $finder');
    }

    Future<void> answer({required bool grant}) async {
      expect(
        await $.platform.mobile.isPermissionDialogVisible(
          timeout: const Duration(seconds: 10),
        ),
        isTrue,
      );
      if (grant) {
        await $.platform.mobile.grantPermissionWhenInUse();
      } else {
        await $.platform.mobile.denyPermission();
      }
    }

    await $.pumpWidgetAndSettle(await bootstrapApp(showOnboarding: true));
    await waitFor(find.text('Atla'));
    expect((await port.status()).enabled, isFalse);
    await $('Atla').tap();

    await $('İzin ver').tap(settlePolicy: SettlePolicy.noSettle);
    await answer(grant: false);
    await $.pumpAndSettle();
    expect((await port.status()).enabled, isFalse);

    await $('Boş başla').tap();
    await waitFor(find.text(banner));

    await $('Ayarlar').tap();
    await $.pumpAndSettle();
    await $.tester.enterText(find.byType(EditableText).first, 'Bildirim');
    await $.pumpAndSettle();
    await waitFor(find.text('Bildirim izni'));
    await $('İzin ver').tap(settlePolicy: SettlePolicy.noSettle);
    await answer(grant: true);
    await waitFor(find.text('Bildirim izni'), gone: true);
    expect((await port.status()).enabled, isTrue);

    await $('Bugün').tap();
    await $.pumpAndSettle();
    expect(find.text(banner), findsNothing);
  });
}
