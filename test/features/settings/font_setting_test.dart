import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/theme.dart';

import '../today/today_support.dart';

void main() {
  test('a font override keeps the theme default and its mono face', () {
    expect(
      resolveTokens(AppThemeId.akis, Brightness.light).typography.family,
      'Manrope',
    );
    final gece = resolveTokens(
      AppThemeId.gece,
      Brightness.dark,
      fontFamily: 'Manrope',
    ).typography;
    expect(gece.family, 'Manrope');
    expect(gece.body.fontFamily, 'Manrope');
    expect(gece.mono.fontFamily, 'JetBrains Mono');
    expect(
      resolveTokens(
        AppThemeId.sade,
        Brightness.light,
        fontFamily: 'Manrope',
      ).typography.mono.fontFamily,
      'Manrope',
    );
  });

  testWidgets('Ayarlar → Görünüm → Yazı tipi applies and resets', (
    tester,
  ) async {
    final app = await TodayApp.open(
      tester,
      location: '/settings/advanced',
      size: const Size(400, 1400),
    );
    String? family() =>
        tester.widget<Text>(find.text('Gelişmiş').first).style!.fontFamily;
    expect(family(), 'Inter');
    await tester.tap(find.text('Yazı tipi'));
    await tester.pumpAndSettle();
    for (final name in [
      'Tema varsayılanı',
      'Inter',
      'Manrope',
      'Plus Jakarta Sans',
    ]) {
      expect(find.text(name), findsWidgets, reason: name);
    }
    await tester.tap(find.text('Plus Jakarta Sans').last);
    await tester.pumpAndSettle();
    expect(family(), 'Plus Jakarta Sans');
    expect(
      await tester.runAsync(
        () => app.app.container
            .read(settingsStoreProvider)
            .read(AppSettings.font),
      ),
      'jakarta',
    );
    await tester.tap(
      find.descendant(
        of: find.byKey(ValueKey(AppSettings.font.key)),
        matching: find.bySemanticsLabel('Varsayılana dön'),
      ),
    );
    await tester.pumpAndSettle();
    expect(family(), 'Inter');
  });
}
