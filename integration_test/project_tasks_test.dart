import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:task_flow/core/widgets/widgets.dart';

import 'app_support.dart';

// ROADMAP 1.2 on a real Android system: a project with tasks is created, the
// first task is finished and brought back with "Geri al", the state survives
// going to the background, and a note written on the task page is still
// there when the page is opened again. The project is deleted at the end so
// the next run starts clean.
void main() {
  patrolTest('project, tasks, undo, background, task page, clean-up', (
    $,
  ) async {
    final name = 'Patrol ${DateTime.now().millisecondsSinceEpoch}';
    await $.pumpWidgetAndSettle(await bootstrapForTest());

    // Create the project from the Projeler tab.
    await $('Projeler').tap();
    await $.pumpAndSettle();
    await $('Yeni proje').tap();
    await $.pumpAndSettle();
    await $(EditableText).enterText(name);
    await $.pumpAndSettle();
    await $('Oluştur').tap();
    await $.pumpAndSettle();
    expect($(name), findsOneWidget);

    // Open it and add three tasks.
    await $(name).tap();
    await $.pumpAndSettle();
    expect($('Henüz görev yok'), findsOneWidget);
    for (final title in ['Birinci', 'İkinci', 'Üçüncü']) {
      await $(EditableText).enterText(title);
      await $('Ekle').tap();
      await $.pumpAndSettle();
    }
    expect($('Birinci'), findsOneWidget);
    expect($('İkinci'), findsOneWidget);

    // Finish the first one: it leaves, the second becomes active.
    await $(AppCheck).first.tap();
    await $.pump(const Duration(milliseconds: 800));
    await $.pumpAndSettle();
    expect($('Birinci'), findsNothing);
    expect($('1 tamamlandı'), findsOneWidget);

    // "Geri al" brings it back exactly where it was.
    await $('Geri al').tap();
    await $.pumpAndSettle();
    expect($('Birinci'), findsOneWidget);
    expect($('1 tamamlandı'), findsNothing);

    // Finish it again, go to the background and come back.
    await $(AppCheck).first.tap();
    await $.pump(const Duration(milliseconds: 800));
    await $.pumpAndSettle();
    await $.platform.mobile.pressHome();
    await $.platform.mobile.openApp();
    await $.pumpAndSettle();
    expect($('1 tamamlandı'), findsOneWidget);
    expect($('İkinci'), findsOneWidget);

    // Write a note on the task page and read it back after reopening.
    await $('İkinci').tap();
    await $.pumpAndSettle();
    await $('Ayrıntılar').tap();
    await $.pumpAndSettle();
    await $(const ValueKey('job-note')).$(EditableText).enterText('Önemli not');
    await $.pump(const Duration(milliseconds: 300));
    // The first icon of a page is its back arrow. (A text cursor keeps
    // blinking, so these steps pump for a fixed time, not until settled.)
    await $(AppIcon).first.tap();
    await $.pump(const Duration(seconds: 1));
    await $('İkinci').tap();
    await $.pump(const Duration(seconds: 1));
    await $('Ayrıntılar').tap();
    await $.pump(const Duration(seconds: 1));
    expect($('Önemli not'), findsOneWidget);
    await $(AppIcon).first.tap();
    await $.pump(const Duration(seconds: 1));

    // Clean up: delete the project from its edit page (press and hold).
    await $(AppIcon).first.tap();
    await $.pumpAndSettle();
    await $.tester.longPress($(name).finder);
    await $.pumpAndSettle();
    await $('Projeyi sil').scrollTo();
    await $('Projeyi sil').tap();
    await $.pumpAndSettle();
    await $('Projeyi sil').last.tap();
    await $.pumpAndSettle();
    expect($(name), findsNothing);
  });
}
