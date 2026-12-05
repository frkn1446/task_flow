import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden.dart';
import '../support/routine_seed.dart';
import '../support/screens_harness.dart';

/// Golden images of the tablet layouts in portrait and landscape (ROADMAP
/// 4.5.3): Bugün, Takvim and Projeler.
void main() {
  Future<void> check(
    WidgetTester tester,
    String screen,
    String path,
    String mode,
    Size size,
  ) async {
    enableBlurredShadows();
    await pumpScreens(
      tester,
      theme: 'sade',
      specs: [ScreenSpec(dark: false, location: (_) => path)],
      columns: 1,
      cellSize: size,
      extraSeed: (db, clock) async {
        await seedRoutines(db, clock);
        await seedTodayExtras(db, clock);
      },
    );
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(screensKey),
      matchesGoldenFile('tablet/${screen}_$mode.png'),
    );
  }

  const modes = {'portrait': Size(800, 1100), 'landscape': Size(1180, 760)};
  group('Tablet', () {
    for (final MapEntry(key: mode, value: size) in modes.entries) {
      for (final (screen, path) in [
        ('today', '/today'),
        ('calendar', '/calendar'),
        ('projects', '/projects'),
      ]) {
        testWidgets('$screen $mode', (tester) async {
          await check(tester, screen, path, mode, size);
        });
      }
    }
  });
}
