import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';

import '../features/today/today_support.dart';
import '../support/fake_timer_port.dart';

/// Overtime shows in the warning colour in every theme, on the timer page
/// and on the card of Bugün (DNT-36 (3)).
void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(seconds: 1));
    }
  }

  /// [location] with a job of 25 minutes that runs since [worked].
  Future<TodayApp> open(
    WidgetTester tester,
    String location,
    int worked, {
    AppThemeId theme = AppThemeId.sade,
    bool dark = false,
  }) async {
    late String id;
    final app = await TodayApp.open(
      tester,
      location: location,
      theme: theme.name,
      dark: dark,
      extraOverrides: [
        timerNotificationPortProvider.overrideWithValue(
          FakeTimerNotificationPort(),
        ),
      ],
      seed: (a) async =>
          id = (await a.tasks.create(title: 'Oku', plannedDate: testDay)).id,
    );
    unawaited(
      app.app.container
          .read(timerServiceProvider)
          .start(TimerTargetType.task, targetId: id, plannedMin: 25),
    );
    await settle(tester);
    app.app.harness.clock.jumpTo(
      app.app.harness.clock.now().add(Duration(minutes: worked)),
    );
    await settle(tester);
    return app;
  }

  Color ring(WidgetTester tester) {
    final widget = tester.widget<TimerRing>(find.byType(TimerRing).first);
    final tokens = tester.element(find.byType(TimerRing).first).tokens;
    return widget.color ?? tokens.colors.accentGraphic;
  }

  Color colorOf(WidgetTester tester, Finder text) =>
      tester.widget<Text>(text).style!.color!;

  for (final theme in AppThemeId.values) {
    for (final dark in [false, true]) {
      final name = '${theme.name} ${dark ? 'dark' : 'light'}';
      testWidgets('timer page, $name', (tester) async {
        await open(tester, '/timer', 40, theme: theme, dark: dark);
        final tokens = tester.element(find.byType(TimerRing)).tokens;
        final colors = tokens.colors;
        final over = find.text('süre aştı');
        expect(ring(tester), colors.danger);
        expect(ring(tester), isNot(colors.accentGraphic));
        expect(colorOf(tester, over), colors.danger);
        expect(
          contrastRatio(colors.danger, colors.background),
          greaterThanOrEqualTo(Contrast.text),
        );
      });

      testWidgets('card of Bugün, $name', (tester) async {
        await open(tester, '/today', 40, theme: theme, dark: dark);
        final colors = tester.element(find.byType(TimerCard)).tokens.colors;
        final over = find.descendant(
          of: find.byType(TimerCard),
          matching: find.textContaining('süre aştı'),
        );
        expect(over, findsOneWidget);
        expect(find.textContaining('+15:'), findsOneWidget);
        // "+15:00 kaldı" would say the opposite.
        expect(find.textContaining('kaldı'), findsNothing);
        final color = colorOf(tester, over);
        expect(color, colors.timerAlert);
        expect(
          contrastRatio(color, colors.timerCard),
          greaterThanOrEqualTo(Contrast.text),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('in time nothing warns, and the number stands once', (
    tester,
  ) async {
    await open(tester, '/timer', 10);
    final colors = tester.element(find.byType(TimerRing)).tokens.colors;
    expect(ring(tester), colors.accentGraphic);
    expect(find.text('süre aştı'), findsNothing);
    expect(find.text('kaldı'), findsOneWidget);
    expect(find.textContaining('dk kaldı'), findsNothing);
  });

  testWidgets('a paused timer that is over says both', (tester) async {
    final app = await open(tester, '/today', 40);
    final open_ = app.app.container.read(activeTimerProvider).value!;
    unawaited(app.app.container.read(timerServiceProvider).pause(open_.id));
    await settle(tester);
    expect(find.textContaining('Duraklatıldı'), findsOneWidget);
    expect(find.textContaining('süre aştı'), findsOneWidget);
  });

  testWidgets('the card of a job without a project says only its state', (
    tester,
  ) async {
    await open(tester, '/today', 5);
    expect(find.text('Çalışıyor'), findsOneWidget);
    expect(find.text('Zamanlayıcı'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Duraklat').first);
    await settle(tester);
    expect(find.text('Duraklatıldı'), findsOneWidget);
  });
}
