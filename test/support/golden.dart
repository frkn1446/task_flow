import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Draws shadows blurred for the rest of the test. flutter_test turns shadows
/// into hard-edged grey blocks by default, which made goldens misleading
/// (DNT-16 item 1). The binding requires the flag restored at the end.
void enableBlurredShadows() {
  debugDisableShadows = false;
  addTearDown(() => debugDisableShadows = true);
}

/// Text scales every golden is rendered at (working guide §5).
const goldenTextScales = [1.0, 1.5];

/// Renders [build] in light and dark at every [goldenTextScales] value and
/// compares each against `<name>/<brightness>_<scale>x.png` next to the
/// calling test file. Surface size and pixel ratio are fixed so the images
/// only depend on the widget tree (ROADMAP 0.2.6).
Future<void> expectGoldenVariants(
  WidgetTester tester,
  String name,
  Widget Function() build, {
  Size size = const Size(400, 640),
  ThemeData Function(Brightness brightness)? theme,
}) async {
  enableBlurredShadows();
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  for (final brightness in Brightness.values) {
    for (final scale in goldenTextScales) {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme?.call(brightness) ?? ThemeData(brightness: brightness),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: build(),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$name/${brightness.name}_${scale}x.png'),
      );
    }
  }
}
