import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/theme.dart';

import '../support/harness.dart';

void main() {
  testWidgets('app starts in Turkish and shows the skeleton home', (
    tester,
  ) async {
    final harness = AppHarness(tester);
    await tester.pumpWidget(
      ProviderScope(overrides: harness.overrides(), child: const TaskFlowApp()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('task_flow hazırlanıyor…'), findsOneWidget);

    final context = tester.element(find.byType(Scaffold));
    expect(Localizations.localeOf(context), const Locale('tr'));
    // Material strings come from flutter_localizations in Turkish.
    expect(MaterialLocalizations.of(context).okButtonLabel, 'Tamam');
  });

  testWidgets('the app follows the theme mode setting and persists it', (
    tester,
  ) async {
    final harness = AppHarness(tester);
    await tester.pumpWidget(
      ProviderScope(overrides: harness.overrides(), child: const TaskFlowApp()),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold));
    final container = ProviderScope.containerOf(context);

    // System mode in the test environment is light.
    expect(Theme.of(context).brightness, Brightness.light);
    expect(context.tokens.themeId, AppThemeId.sade);

    // Database work needs real async time inside testWidgets.
    await tester.runAsync(
      () => container
          .read(settingsStoreProvider)
          .write(AppSettings.themeMode, 'dark'),
    );
    await tester.pumpAndSettle();
    final darkContext = tester.element(find.byType(Scaffold));
    expect(Theme.of(darkContext).brightness, Brightness.dark);
    expect(darkContext.tokens.isDark, isTrue);

    // The choice is in the database, so it survives a restart.
    final stored = await tester.runAsync(
      () => container.read(settingsStoreProvider).read(AppSettings.themeMode),
    );
    expect(stored, 'dark');
  });

  testWidgets('stored settings apply from the first frame', (tester) async {
    final harness = AppHarness(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: harness.overrides(
          initialSettings: {'appearance.mode': '"dark"'},
        ),
        child: const TaskFlowApp(),
      ),
    );
    final context = tester.element(find.byType(Scaffold));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
