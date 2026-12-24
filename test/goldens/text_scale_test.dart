import 'package:flutter_test/flutter_test.dart';

import '../support/golden.dart';
import '../support/routine_seed.dart';
import '../support/screens_harness.dart';

/// Golden images at text scale 2.0 (ROADMAP 4.7.2); 1.0 and 1.5 are covered
/// by the screen goldens. A pixel overflow would throw here.
void main() {
  for (final (name, path) in [
    ('today', '/today'),
    ('calendar', '/calendar'),
    ('stats', '/stats'),
    ('settings', '/settings'),
    ('projects', '/projects'),
    ('routines', '/routines'),
    ('more', '/more'),
    ('advanced', '/settings/advanced'),
  ]) {
    testWidgets('$name at 2.0x', (tester) async {
      enableBlurredShadows();
      await pumpScreens(
        tester,
        theme: 'sade',
        specs: [ScreenSpec(dark: false, location: (_) => path)],
        columns: 1,
        textScale: 2,
        extraSeed: (db, clock) async {
          await seedRoutines(db, clock);
          await seedTodayExtras(db, clock);
        },
      );
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(screensKey),
        matchesGoldenFile('text_scale/${name}_2_0x.png'),
      );
    });
  }
}
