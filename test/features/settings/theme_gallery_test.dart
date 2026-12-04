import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/theme.dart';

import '../today/today_support.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 80)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('every theme has a card with sample rows; Uygula applies', (
    tester,
  ) async {
    final app = await TodayApp.open(
      tester,
      location: '/themes',
      size: const Size(400, 2600),
    );
    await _settle(tester);
    for (final id in AppThemeId.values) {
      expect(find.byKey(ValueKey('theme-card-${id.id}')), findsOneWidget);
    }
    expect(find.text('Raporu yaz'), findsNWidgets(5));
    expect(find.text('Uygulandı'), findsOneWidget);
    await tester.tap(find.text('Uygula').first);
    await _settle(tester);
    await _settle(tester);
    final chosen = app.app.container.read(settingProvider(AppSettings.theme));
    expect(chosen, isNot('sade'));
  });

  testWidgets('the picker offers the gallery', (tester) async {
    final app = await TodayApp.open(tester, location: '/settings');
    await _settle(tester);
    await tester.tap(find.text('Tema').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tema galerisi'));
    await tester.pumpAndSettle();
    expect(app.topLocation, '/themes');
  });

  testWidgets('settings: export, import and reset all (4.3.2, 4.3.3)', (
    tester,
  ) async {
    final app = await TodayApp.open(tester, location: '/settings');
    final store = app.app.container.read(settingsStoreProvider);
    // Written in the test zone: a screen with live queries is open.
    var done = false;
    unawaited(store.write(AppSettings.amoled, true).then((_) => done = true));
    for (var i = 0; i < 20 && !done; i++) {
      await _settle(tester);
    }
    String? text;
    unawaited(store.exportJson().then((t) => text = t));
    for (var i = 0; i < 20 && text == null; i++) {
      await _settle(tester);
    }
    expect(text, contains('appearance.amoled'));
    int? count;
    unawaited(
      store
          .resetAll()
          .then((_) => store.importJson(text!))
          .then((c) => count = c),
    );
    for (var i = 0; i < 20 && count == null; i++) {
      await _settle(tester);
    }
    expect(count, greaterThanOrEqualTo(1));
    expect(app.app.container.read(settingProvider(AppSettings.amoled)), isTrue);
    int? bad;
    unawaited(store.importJson('nope').then((c) => bad = c));
    for (var i = 0; i < 20 && bad == null; i++) {
      await _settle(tester);
    }
    expect(bad, -1);
    final unknown = await (() async {
      int? c;
      unawaited(
        store
            .importJson('{"format":1,"settings":{"x.y":1}}')
            .then((v) => c = v),
      );
      for (var i = 0; i < 20 && c == null; i++) {
        await _settle(tester);
      }
      return c;
    })();
    expect(unknown, 0);
  });
}
