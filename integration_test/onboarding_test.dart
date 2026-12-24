import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';

import 'app_support.dart';

// ROADMAP 1.10 on a real Android system: a clean install shows the
// introduction, "Örnek verilerle başla" fills Bugün, and Ayarlar → Gelişmiş
// removes the
// sample data with one button.
void main() {
  patrolTest('first start: introduction, samples, removal', ($) async {
    await $.pumpWidgetAndSettle(await bootstrapForTest(showOnboarding: true));
    await $.pump(const Duration(seconds: 1));
    await $.pumpAndSettle();
    expect($('Her gün ne yapacağını bil'), findsOneWidget);
    await $('İleri').tap();
    await $('İleri').tap();
    await $('Örnek verilerle başla').tap();
    await $('Örnek: Su iç')
        .waitUntilVisible(timeout: const Duration(seconds: 20));
    expect($('Örnek: Su iç'), findsOneWidget);
    expect(find.byType(Scaffold), findsWidgets);
    for (final line in ['Diğer', 'Ayarlar', 'Gelişmiş']) {
      await $(line).tap();
      await $.pumpAndSettle();
    }
    // The search brings the row into view.
    await $.tester.enterText(find.byType(EditableText).first, 'örnek veri');
    await $.pumpAndSettle();
    await $('Örnek verileri sil').tap();
    await $.tester.tap(find.text('Örnek verileri sil').last);
    for (
      var i = 0;
      i < 20 && find.text('Örnek verileri sil').evaluate().isNotEmpty;
      i++
    ) {
      await $.pump(const Duration(milliseconds: 500));
    }
    expect(find.text('Örnek verileri sil'), findsNothing);
  });
}
