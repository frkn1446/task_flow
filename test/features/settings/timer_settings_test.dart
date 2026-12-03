import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/core/notifications/timer_notification_port.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import '../../support/fake_timer_port.dart';
import '../../support/harness.dart';

void main() {
  Future<(FakeTimerNotificationPort, ProviderContainer)> open(
    WidgetTester tester, {
    required bool dndGranted,
  }) async {
    tester.view
      ..physicalSize = const Size(400, 3600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final port = FakeTimerNotificationPort()..dndGranted = dndGranted;
    final harness = AppHarness(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...harness.overrides(),
          timerNotificationPortProvider.overrideWithValue(port),
        ],
        child: const TaskFlowApp(),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    container.read(appRouterProvider).go('/settings');
    await tester.pumpAndSettle();
    return (port, container);
  }

  group('timer settings (ROADMAP 1.8.6, 1.8.8, 1.8.11)', () {
    testWidgets('the timer group has its settings, chime on by default', (
      tester,
    ) async {
      await open(tester, dndGranted: true);
      for (final title in [
        'Hatırlatma çanı',
        'Çan aralığı',
        'Süre dolunca ses',
        'Süre dolunca titreşim',
        'Pomodoro',
        'Bitince sıradakini öner',
        'Rahatsız Etme',
        'Canlı bildirim',
      ]) {
        expect(find.text(title), findsOneWidget, reason: title);
      }
      expect(AppSettings.timerChime.defaultValue, isTrue);
      expect(AppSettings.timerChimeInterval.defaultValue, 10);
      expect(AppSettings.timerPomodoro.defaultValue, isFalse);
      expect(AppSettings.timerDnd.defaultValue, isFalse);
    });

    testWidgets('turning Do Not Disturb on without access opens its screen', (
      tester,
    ) async {
      final (port, _) = await open(tester, dndGranted: false);
      await tester.tap(find.text('Rahatsız Etme'));
      await tester.pumpAndSettle();
      expect(port.opened, [SystemSettingsPage.dnd]);
    });

    testWidgets('with access nothing is opened', (tester) async {
      final (port, container) = await open(tester, dndGranted: true);
      await tester.tap(find.text('Rahatsız Etme'));
      await tester.pumpAndSettle();
      expect(port.opened, isEmpty);
      expect(container.read(settingProvider(AppSettings.timerDnd)), isTrue);
    });
  });
}
