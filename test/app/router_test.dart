import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/app/shell/app_tab.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

import '../support/harness.dart';

Future<GoRouter> _pumpApp(WidgetTester tester, AppHarness harness) async {
  await tester.pumpWidget(
    ProviderScope(overrides: harness.overrides(), child: const TaskFlowApp()),
  );
  await tester.pumpAndSettle();
  final container = ProviderScope.containerOf(
    tester.element(find.byType(Scaffold)),
  );
  // The lint misfires on the generic provider read; no Future is returned.
  // ignore: async_return_with_no_await
  return container.read(appRouterProvider);
}

String _location(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.toString();

void _phone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(400, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void _tablet(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1000, 700)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('deepLinkLocation', () {
    test('maps taskflow:// links to locations', () {
      expect(deepLinkLocation(Uri.parse('taskflow://timer')), '/timer');
      expect(deepLinkLocation(Uri.parse('taskflow:///timer')), '/timer');
      expect(deepLinkLocation(Uri.parse('taskflow://suggest')), '/suggest');
      expect(
        deepLinkLocation(Uri.parse('taskflow://task/abc-1')),
        '/task/abc-1',
      );
      expect(deepLinkLocation(Uri.parse('taskflow://timer?x=1')), '/timer?x=1');
      expect(deepLinkLocation(Uri.parse('taskflow://')), '/');
    });

    test('leaves ordinary locations alone', () {
      expect(deepLinkLocation(Uri.parse('/today')), isNull);
      expect(deepLinkLocation(Uri.parse('https://example.com/x')), isNull);
    });
  });

  group('phone shell', () {
    testWidgets('five tabs in a bottom bar, starting on Bugün', (tester) async {
      _phone(tester);
      final router = await _pumpApp(tester, AppHarness(tester));

      expect(find.byType(AppTabBar), findsOneWidget);
      expect(find.byType(AppNavRail), findsNothing);
      final bar = tester.widget<AppTabBar>(find.byType(AppTabBar));
      expect(bar.items, hasLength(5));
      expect(bar.selectedIndex, 0);
      expect(_location(router), '/today');
      for (final label in [
        'Bugün',
        'Takvim',
        'Projeler',
        'İstatistik',
        'Ayarlar',
      ]) {
        expect(
          find.descendant(
            of: find.byType(AppTabBar),
            matching: find.text(label),
          ),
          findsOneWidget,
          reason: label,
        );
      }
    });

    testWidgets('tapping each tab shows its screen', (tester) async {
      _phone(tester);
      final router = await _pumpApp(tester, AppHarness(tester));

      for (final tab in AppTab.values) {
        final label = tab.label(
          AppLocalizations.of(tester.element(find.byType(Scaffold).first)),
        );
        await tester.tap(
          find.descendant(
            of: find.byType(AppTabBar),
            matching: find.text(label),
          ),
        );
        await tester.pumpAndSettle();
        expect(_location(router), tab.path);
        expect(find.text(label), findsWidgets);
        // Bugün, Takvim, Projeler and Ayarlar are real screens; the others are
        // placeholders for now.
        final real =
            tab == AppTab.settings ||
            tab == AppTab.projects ||
            tab == AppTab.calendar ||
            tab == AppTab.today;
        expect(
          find.text('Bu ekran sonraki aşamalarda gelecek.'),
          real ? findsNothing : findsOneWidget,
        );
      }
    });

    testWidgets('each tab keeps its own navigation stack', (tester) async {
      _phone(tester);
      final router = await _pumpApp(tester, AppHarness(tester));

      // Push a screen on top of the Projeler tab, switch away and back.
      await tester.tap(find.text('Projeler').last);
      await tester.pumpAndSettle();
      unawaited(router.push<void>('/projects/detail-x'));
      await tester.pumpAndSettle();
      expect(find.text('Bu proje artık yok'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(_location(router), '/projects');
      await tester.tap(find.text('Takvim').last);
      await tester.pumpAndSettle();
      expect(_location(router), '/calendar');
      await tester.tap(find.text('Projeler').last);
      await tester.pumpAndSettle();
      expect(_location(router), '/projects');
    });

    testWidgets('floating + only on Bugün, Takvim and Projeler', (
      tester,
    ) async {
      _phone(tester);
      await _pumpApp(tester, AppHarness(tester));

      for (final tab in AppTab.values) {
        final label = tab.label(
          AppLocalizations.of(tester.element(find.byType(Scaffold).first)),
        );
        await tester.tap(
          find.descendant(
            of: find.byType(AppTabBar),
            matching: find.text(label),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(AddFab),
          tab.showsAddButton ? findsOneWidget : findsNothing,
          reason: tab.name,
        );
      }
    });
  });

  group('tablet shell', () {
    testWidgets('AppNavRail replaces the bottom bar from 600 dp', (
      tester,
    ) async {
      _tablet(tester);
      final router = await _pumpApp(tester, AppHarness(tester));

      expect(find.byType(AppNavRail), findsOneWidget);
      expect(find.byType(AppTabBar), findsNothing);
      final rail = tester.widget<AppNavRail>(find.byType(AppNavRail));
      expect(rail.items, hasLength(5));

      await tester.tap(
        find.descendant(
          of: find.byType(AppNavRail),
          matching: find.text('İstatistik'),
        ),
      );
      await tester.pumpAndSettle();
      expect(_location(router), '/stats');
      expect(find.byType(AddFab), findsNothing);
    });

    testWidgets('exactly 600 dp already uses the rail', (tester) async {
      tester.view
        ..physicalSize = const Size(600, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpApp(tester, AppHarness(tester));
      expect(find.byType(AppNavRail), findsOneWidget);
    });
  });

  group('deep links', () {
    testWidgets('taskflow://timer, suggest and task/<id> open their screens', (
      tester,
    ) async {
      _phone(tester);
      final router = await _pumpApp(tester, AppHarness(tester));

      router.go('taskflow://timer');
      await tester.pumpAndSettle();
      expect(_location(router), '/timer');
      expect(find.text('Zamanlayıcı'), findsOneWidget);

      router.go('taskflow://suggest');
      await tester.pumpAndSettle();
      expect(_location(router), '/suggest');
      expect(find.text('Şimdi ne yapsam?'), findsOneWidget);

      router.go('taskflow://task/0193-abc');
      await tester.pumpAndSettle();
      expect(_location(router), '/task/0193-abc');
      expect(find.text('Görev'), findsOneWidget);
    });

    testWidgets('an unknown location is logged and goes to Bugün', (
      tester,
    ) async {
      _phone(tester);
      final harness = AppHarness(tester);
      final router = await _pumpApp(tester, harness);

      router.go('/nowhere');
      await tester.pumpAndSettle();
      expect(_location(router), '/today');
      expect(
        harness.logger.atLeast(LogLevel.warning).single.message,
        contains('/nowhere'),
      );
    });
  });

  testWidgets('buildRouter starts at the given location', (tester) async {
    _phone(tester);
    final harness = AppHarness(tester);
    final router = buildRouter(initialLocation: '/stats');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: harness.overrides(),
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(
            routerConfig: router,
            theme: buildThemeData(sadeLight),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_location(router), '/stats');
  });
}
