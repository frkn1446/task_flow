import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/theme.dart';

import '../support/golden.dart';
import '../support/harness.dart';

/// Golden images of the navigation shell (ROADMAP 0.3.12): phone portrait
/// and tablet landscape, light and dark, at text scale 1.0 and 1.5 — on the
/// Bugün placeholder (bottom bar / rail, floating +) and on the real
/// settings screen.
void main() {
  const phone = Size(400, 800);
  const tablet = Size(1024, 700);

  Future<void> check(
    WidgetTester tester, {
    required String name,
    required Size size,
    required String location,
  }) async {
    enableBlurredShadows();
    for (final brightness in Brightness.values) {
      for (final scale in goldenTextScales) {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        final harness = AppHarness(tester);
        // Store the mode like a real start-up would find it.
        final store = SettingsStore(harness.db, harness.clock, harness.logger);
        await tester.runAsync(
          () => store.write(
            AppSettings.themeMode,
            brightness == Brightness.dark ? 'dark' : 'light',
          ),
        );
        final stored = await tester.runAsync(store.loadRaw);
        await tester.pumpWidget(
          ProviderScope(
            overrides: harness.overrides(initialSettings: stored),
            child: const TaskFlowApp(),
          ),
        );
        await tester.pumpAndSettle();
        final container = ProviderScope.containerOf(
          tester.element(find.byType(Scaffold)),
        );
        container.read(appRouterProvider).go(location);
        await tester.pumpAndSettle();
        expect(
          tester.element(find.byType(Scaffold).first).tokens.brightness,
          brightness,
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('shell/${name}_${brightness.name}_${scale}x.png'),
        );
        // Dispose the app (and its database streams) before the next round.
        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);
      }
    }
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  }

  testWidgets('phone portrait: Bugün', (tester) async {
    await check(tester, name: 'phone_today', size: phone, location: '/today');
  });

  testWidgets('phone portrait: Ayarlar', (tester) async {
    await check(
      tester,
      name: 'phone_settings',
      size: phone,
      location: '/settings',
    );
  });

  testWidgets('tablet landscape: Bugün', (tester) async {
    await check(tester, name: 'tablet_today', size: tablet, location: '/today');
  });
}
