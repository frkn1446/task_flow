import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/fonts.dart';

/// flutter_test draws unknown families with Ahem, where every glyph is a
/// square as wide as the font size. A narrow-glyph string must be far
/// narrower than that once the real font is loaded by flutter_test_config.
void main() {
  for (final font in AppFont.values) {
    testWidgets('${font.family} is loaded, not Ahem', (tester) async {
      const size = 20.0;
      final painter = TextPainter(
        text: TextSpan(
          text: 'iiiiiiiiii',
          style: TextStyle(fontFamily: font.family, fontSize: size),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      addTearDown(painter.dispose);
      expect(painter.width, lessThan(10 * size * 0.75));
    });
  }
}
