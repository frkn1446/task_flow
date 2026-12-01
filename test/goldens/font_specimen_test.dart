import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/fonts.dart';

import '../support/golden.dart';

/// Golden infrastructure check (ROADMAP 0.2.6): every embedded family with
/// Turkish glyphs, an icon and a button, light/dark, text scale 1.0/1.5.
void main() {
  testWidgets('embedded font specimen', (tester) async {
    await expectGoldenVariants(
      tester,
      'font_specimen',
      () => Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            for (final font in AppFont.values)
              Text(
                '${font.family}: Gün planı ğüşıöç ĞÜŞİÖÇ 0123',
                style: TextStyle(fontFamily: font.family, fontSize: 16),
              ),
            const Row(
              children: [
                Icon(Icons.timer_outlined),
                SizedBox(width: 8),
                Text('Şimdi ne yapsam?'),
              ],
            ),
            FilledButton(onPressed: () {}, child: const Text('Başlat')),
          ],
        ),
      ),
    );
  });
}
