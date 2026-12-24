import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/settings/presentation/gallery/component_gallery_screen.dart';

import '../../support/harness.dart';

class _App {
  new(this.tester, this.container);

  final WidgetTester tester;
  final ProviderContainer container;

  GoRouter get router => container.read(appRouterProvider);

  ThemeTokens get tokens => tester.element(find.byType(Scaffold).first).tokens;

  Future<T?> db<T>(Future<T> Function() action) => tester.runAsync(action);

  Future<T?> read<T extends Object>(SettingDef<T> def) =>
      db(() => container.read(settingsStoreProvider).read(def));
}

Future<_App> _open(WidgetTester tester, {String location = '/settings'}) async {
  tester.view
    ..physicalSize = const Size(400, 1400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final harness = AppHarness(tester);
  await tester.pumpWidget(
    ProviderScope(overrides: harness.overrides(), child: const TaskFlowApp()),
  );
  await tester.pumpAndSettle();
  final container = ProviderScope.containerOf(
    tester.element(find.byType(Scaffold)),
  );
  container.read(appRouterProvider).go(location);
  await tester.pumpAndSettle();
  return _App(tester, container);
}

void main() {
  group('appearance settings (ROADMAP 0.4.4)', () {
    testWidgets('the theme picker lists the five themes and applies one', (
      tester,
    ) async {
      final app = await _open(tester);
      expect(app.tokens.themeId, AppThemeId.sade);
      await tester.tap(find.text('Tema'));
      await tester.pumpAndSettle();
      expect(find.text('Tema seç'), findsOneWidget);
      for (final name in ['Sade', 'Belge', 'Gece', 'Akış', 'Pastel']) {
        expect(find.text(name), findsWidgets, reason: name);
      }
      await tester.tap(find.text('Pastel').last);
      await tester.pumpAndSettle();
      expect(await app.read(AppSettings.theme), 'pastel');
      expect(app.tokens.themeId, AppThemeId.pastel);
      expect(app.tokens.structure.rowLayout, RowLayout.card);
      // The new theme's own font is in use on the screen.
      expect(
        tester.widget<Text>(find.text('Ayarlar').first).style!.fontFamily,
        'Plus Jakarta Sans',
      );
    });

    testWidgets('the accent swatches pick one of the four colours', (
      tester,
    ) async {
      final app = await _open(tester, location: '/settings/advanced');
      expect(app.tokens.colors.accent, const Color(0xFF3B6FF5));
      await tester.tap(find.bySemanticsLabel('Vurgu rengi 3'));
      await tester.pumpAndSettle();
      expect(await app.read(AppSettings.accent), 2);
      expect(app.tokens.colors.accent, const Color(0xFF7C3AED));
      await tester.tap(find.bySemanticsLabel('Varsayılana dön').first);
      await tester.pumpAndSettle();
      expect(await app.read(AppSettings.accent), 0);
      expect(app.tokens.colors.accent, const Color(0xFF3B6FF5));
    });

    testWidgets('high contrast makes text black and borders firm', (
      tester,
    ) async {
      final app = await _open(tester, location: '/settings/advanced');
      expect(app.tokens.colors.text, sadeLight.colors.text);
      await tester.tap(find.text('Yüksek kontrast'));
      await tester.pumpAndSettle();
      await app.db(() async {});
      await tester.pumpAndSettle();
      expect(await app.read(AppSettings.highContrast), isTrue);
      expect(app.tokens.colors.text, const Color(0xFF000000));
      expect(app.tokens.borders.hairline, greaterThan(1));
    });

    testWidgets('text size multiplies the system scale', (tester) async {
      final app = await _open(tester);
      double scaleOf() =>
          MediaQuery.textScalerOf(tester.element(find.byType(Scaffold).first))
              .scale(10);
      expect(scaleOf(), 10);
      await tester.tap(find.text('Metin boyutu'));
      await tester.pumpAndSettle();
      expect(find.text('100 %'), findsWidgets);
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.bySemanticsLabel('Artır'));
        await tester.pumpAndSettle();
      }
      expect(find.text('120 %'), findsWidgets);
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();
      expect(await app.read(AppSettings.textScale), 120);
      expect(scaleOf(), closeTo(12, 0.01));
    });

    testWidgets('settings screen has no stock Material widgets', (
      tester,
    ) async {
      await _open(tester);
      for (final type in [Switch, IconButton, ListTile, Card, Chip]) {
        expect(
          find.byType(type, skipOffstage: false),
          findsNothing,
          reason: '$type',
        );
      }
    });
  });

  group('component gallery (ROADMAP 0.4.5)', () {
    testWidgets('opens from the settings screen', (tester) async {
      await _open(tester, location: '/settings/advanced');
      await tester.scrollUntilVisible(
        find.text('Bileşen galerisi'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bileşen galerisi'));
      await tester.pumpAndSettle();
      expect(find.byType(ComponentGalleryScreen), findsOneWidget);
      expect(find.byType(TaskRow), findsWidgets);
    });

    testWidgets('switches theme and brightness without saving settings', (
      tester,
    ) async {
      final app = await _open(tester, location: '/dev/gallery');
      // The sheet starts in the saved theme (Sade light).
      ThemeTokens sheet() => tester.element(find.byType(TimerCard)).tokens;
      expect(sheet().themeId, AppThemeId.sade);
      await tester.tap(find.text('Gece').first);
      await tester.pumpAndSettle();
      expect(sheet().themeId, AppThemeId.gece);
      await tester.tap(find.text('Koyu').first);
      await tester.pumpAndSettle();
      expect(sheet().isDark, isTrue);
      expect(await app.read(AppSettings.theme), 'sade');
      expect(await app.read(AppSettings.themeMode), 'system');
    });

    testWidgets('the settings entry is searchable', (tester) async {
      await _open(tester, location: '/settings/advanced');
      await tester.enterText(find.byType(TextField), 'galeri');
      await tester.pumpAndSettle();
      expect(find.text('Bileşen galerisi'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'qqqq');
      await tester.pumpAndSettle();
      expect(find.text('Bileşen galerisi'), findsNothing);
    });
  });
}
