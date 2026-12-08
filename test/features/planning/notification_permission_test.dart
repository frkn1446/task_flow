import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/core/engines/notification_plan/notification_plan.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/planning/presentation/plan_sync_providers.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import '../../support/fake_timer_port.dart';
import '../today/today_support.dart';

const _off = TimerNotificationStatus(enabled: false);

/// A port whose dialog turns notifications on when [grants] is set.
class _Port extends FakeTimerNotificationPort {
  new({this.grants = true}) {
    current = _off;
  }

  final bool grants;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    if (grants) current = const TimerNotificationStatus();
    return grants;
  }
}

void main() {
  Future<TodayApp> open(
    WidgetTester tester,
    _Port port, {
    String location = '/today',
    List<Override> extra = const [],
  }) => TodayApp.open(
    tester,
    location: location,
    size: const Size(400, 7000),
    extraOverrides: [
      timerNotificationPortProvider.overrideWithValue(port),
      ...extra,
    ],
  );

  const banner = 'Bildirim izni yok: plan bildirimleri gelmeyecek.';

  group('introduction', () {
    testWidgets('the last screen asks and confirms the grant', (tester) async {
      final port = _Port();
      await open(tester, port, location: '/onboarding');
      expect(find.text('İzin ver'), findsNothing);
      await tester.tap(find.text('Atla'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('İzin ver'));
      await tester.pumpAndSettle();
      expect(port.permissionRequests, 1);
      expect(find.text('Bildirimler açık.'), findsOneWidget);
      expect(find.text('İzin ver'), findsNothing);
    });

    testWidgets('a refusal stays on the screen and can be skipped', (
      tester,
    ) async {
      final port = _Port(grants: false);
      final app = await open(tester, port, location: '/onboarding');
      await tester.tap(find.text('Atla'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('İzin ver'));
      await tester.pumpAndSettle();
      expect(port.opened, isEmpty);
      await tester.tap(find.text('Boş başla'));
      await tester.pumpAndSettle();
      expect(app.topLocation, '/today');
    });
  });

  group('settings', () {
    testWidgets('the row asks and goes away', (tester) async {
      final port = _Port();
      await open(tester, port, location: '/settings');
      expect(find.text('Bildirim izni'), findsOneWidget);
      await tester.tap(find.text('İzin ver'));
      await tester.pumpAndSettle();
      expect(find.text('Bildirim izni'), findsNothing);
      expect(port.opened, isEmpty);
    });

    testWidgets('a refusal opens the system screen', (tester) async {
      final port = _Port(grants: false);
      await open(tester, port, location: '/settings');
      await tester.tap(find.text('İzin ver'));
      await tester.pumpAndSettle();
      expect(port.opened, [SystemSettingsPage.notifications]);
      expect(find.text('Bildirim izni'), findsOneWidget);
    });
  });

  group('Bugün', () {
    testWidgets('the strip asks and goes away', (tester) async {
      final port = _Port();
      await open(tester, port);
      expect(find.text(banner), findsOneWidget);
      await tester.tap(find.text('İzin ver'));
      await tester.pumpAndSettle();
      expect(find.text(banner), findsNothing);
    });

    testWidgets('closing the strip is remembered', (tester) async {
      final app = await open(tester, _Port());
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is Tappable && w.semanticLabel == 'Kapat',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(banner), findsNothing);
      app.app.container.read(appRouterProvider).go('/settings');
      await tester.pumpAndSettle();
      app.app.container.read(appRouterProvider).go('/today');
      await tester.pumpAndSettle();
      expect(find.text(banner), findsNothing);
    });

    testWidgets('no strip while every planning notification is off', (
      tester,
    ) async {
      await open(
        tester,
        _Port(),
        extra: [
          notificationSettingsProvider.overrideWithValue(
            const NotificationSettings(
              evening: false,
              morning: false,
              summary: false,
              weekly: false,
              reminders: false,
            ),
          ),
        ],
      );
      expect(find.text(banner), findsNothing);
    });
  });
}
