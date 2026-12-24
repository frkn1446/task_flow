import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/settings/domain/settings_search.dart';
import 'package:task_flow/features/settings/presentation/setting_labels.dart';
import 'package:task_flow/features/settings/presentation/setting_row.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

import '../../support/harness.dart';

class _Screen {
  new(this.tester, this.harness, this.container);

  final WidgetTester tester;
  final AppHarness harness;
  final ProviderContainer container;

  SettingsStore get store => container.read(settingsStoreProvider);

  /// Runs database work with real async time.
  Future<T?> db<T>(Future<T> Function() action) => tester.runAsync(action);

  Future<void> settle() => tester.pumpAndSettle();
}

Future<_Screen> _open(
  WidgetTester tester, {
  String location = '/settings/advanced',
}) async {
  tester.view
    // Tall enough for every row: the list builds only what is on screen.
    ..physicalSize = const Size(400, 2400)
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
  return _Screen(tester, harness, container);
}

void main() {
  group('search helpers', () {
    test('normalizeForSearch folds Turkish letters', () {
      expect(normalizeForSearch('İŞİ ÇOK Güzel ıslak'), 'isi cok guzel islak');
      expect(normalizeForSearch('ISIK'), normalizeForSearch('ışık'));
    });

    test('matchesSearch needs every word somewhere', () {
      const fields = ['Gün başlangıcı', 'Yeni gün bu saatte başlar'];
      expect(matchesSearch(fields, ''), isTrue);
      expect(matchesSearch(fields, '   '), isTrue);
      expect(matchesSearch(fields, 'gun'), isTrue);
      expect(matchesSearch(fields, 'GÜN başlangıcı'), isTrue);
      expect(matchesSearch(fields, 'gun saat'), isTrue);
      expect(matchesSearch(fields, 'gun tema'), isFalse);
      expect(matchesSearch(fields, 'zzz'), isFalse);
    });

    test('timeOfDayText in both clocks', () {
      final l10n = lookupAppLocalizations(const Locale('tr'));
      String t(int m, {bool clock12 = false}) =>
          timeOfDayText(l10n, m, clock12: clock12);
      expect(t(0), '00:00');
      expect(t(240), '04:00');
      expect(t(1439), '23:59');
      expect(t(330), '05:30');
      expect(t(0, clock12: true), 'ÖÖ 12:00');
      expect(t(330, clock12: true), 'ÖÖ 5:30');
      expect(t(720, clock12: true), 'ÖS 12:00');
      expect(t(1439, clock12: true), 'ÖS 11:59');
    });
  });

  group('SettingLabels', () {
    test('every ARB key of the registry has a label', () {
      expect(SettingLabels.knownKeys, contains('settingsGroupAppearance'));
      for (final group in SettingGroup.values) {
        expect(SettingLabels.knownKeys, contains(group.arbKey));
      }
      for (final def in AppSettings.all) {
        expect(SettingLabels.knownKeys, contains(def.titleArbKey));
        expect(SettingLabels.knownKeys, contains(def.descriptionArbKey));
        for (final option in def.choices) {
          expect(SettingLabels.knownKeys, contains(def.optionArbKey(option)));
        }
      }
    });

    testWidgets('texts, values and the unknown-key error', (tester) async {
      late SettingLabels labels;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('tr'),
          home: Builder(
            builder: (context) {
              labels = SettingLabels(AppLocalizations.of(context));
              return const SizedBox();
            },
          ),
        ),
      );
      expect(labels.title(AppSettings.theme), 'Tema');
      expect(labels.group(SettingGroup.timeAndBudget), 'Zaman');
      expect(labels.option(AppSettings.theme, 'akis'), 'Akış');
      expect(labels.value(AppSettings.theme, 'gece'), 'Gece');
      expect(labels.value(AppSettings.dayStart, 240), '04:00');
      expect(labels.value(AppSettings.defaultDuration, 100), '1 sa 40 dk');
      final toggle = SettingDef.toggle(
        key: 't',
        group: SettingGroup.tasks,
        scope: SettingScope.device,
        defaultValue: false,
        arbKey: 'x',
      );
      expect(labels.value(toggle, true), 'Açık');
      expect(labels.value(toggle, false), 'Kapalı');
      final integer = SettingDef.integer(
        key: 'i',
        group: SettingGroup.tasks,
        scope: SettingScope.device,
        defaultValue: 3,
        arbKey: 'x',
        min: 1,
        max: 9,
      );
      expect(labels.value(integer, 7), '7');
      expect(() => labels.text('nope'), throwsStateError);
    });
  });

  group('settings screen', () {
    testWidgets('lists the registry grouped, with values', (tester) async {
      await _open(tester);
      expect(find.text('GÖRÜNÜM'), findsOneWidget);
      expect(find.text('GÖREVLER'), findsOneWidget);
      expect(find.text('ZAMAN'), findsOneWidget);
      // Groups without settings are not shown.
      expect(find.text('MASAÜSTÜ'), findsNothing);
      // What the first page has is not repeated here.
      expect(find.text('Tema'), findsNothing);
      expect(find.text('Gün başlangıcı'), findsOneWidget);
      expect(find.text('04:00'), findsOneWidget);
      expect(find.text('25 dk'), findsOneWidget);
    });

    testWidgets('search filters, folds Turkish letters and can be cleared', (
      tester,
    ) async {
      await _open(tester);
      await tester.enterText(find.byType(TextField), 'gun baslangic');
      await tester.pumpAndSettle();
      expect(find.text('Gün başlangıcı'), findsOneWidget);
      expect(find.text('Tema'), findsNothing);
      expect(find.text('GÖRÜNÜM'), findsNothing);

      await tester.enterText(find.byType(TextField), 'koyu');
      await tester.pumpAndSettle();
      // "Açık / koyu" matches by its title and its options.
      expect(find.text('Açık / koyu'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Aramayı temizle'));
      await tester.pumpAndSettle();
      expect(find.text('Açık / koyu'), findsNothing);
      expect(find.text('Gün başlangıcı'), findsOneWidget);
    });

    testWidgets('no match shows the empty state', (tester) async {
      await _open(tester);
      await tester.enterText(find.byType(TextField), 'qqqq');
      await tester.pumpAndSettle();
      expect(find.text('Aramanla eşleşen ayar yok'), findsOneWidget);
      expect(find.text('Tema'), findsNothing);
    });

    testWidgets('choosing a theme mode persists and applies at once', (
      tester,
    ) async {
      final screen = await _open(tester, location: '/settings');
      await tester.tap(find.text('Açık / koyu'));
      await tester.pumpAndSettle();
      expect(find.text('Koyu'), findsOneWidget);
      await tester.tap(find.text('Koyu'));
      await tester.pumpAndSettle();
      await screen.db(() async {});
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(Scaffold).first);
      expect(context.tokens.isDark, isTrue);
      expect(
        await screen.db(() => screen.store.read(AppSettings.themeMode)),
        'dark',
      );
    });

    testWidgets('the stepper edits a duration and the time of day', (
      tester,
    ) async {
      final screen = await _open(tester);

      await tester.tap(find.text('Zamanlayıcı süresi'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Artır'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Artır'));
      await tester.pumpAndSettle();
      expect(find.text('35 dk'), findsWidgets);
      await tester.tap(find.bySemanticsLabel('Azalt'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(200, 20)); // dismiss the sheet
      await tester.pumpAndSettle();
      expect(
        await screen.db(() => screen.store.read(AppSettings.defaultDuration)),
        30,
      );

      await tester.tap(find.text('Gün başlangıcı'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Artır'));
      await tester.pumpAndSettle();
      expect(find.text('04:15'), findsWidgets);
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();
      expect(
        await screen.db(() => screen.store.read(AppSettings.dayStart)),
        255,
      );
    });

    testWidgets('the stepper stops at the bounds', (tester) async {
      final screen = await _open(tester);
      await screen.db(
        () => screen.store.write(AppSettings.defaultDuration, 720),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zamanlayıcı süresi'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Artır'));
      await tester.pumpAndSettle();
      expect(find.text('12 sa'), findsWidgets);
      expect(
        await screen.db(() => screen.store.read(AppSettings.defaultDuration)),
        720,
      );
    });

    testWidgets('reset to default shows only when changed and can be undone', (
      tester,
    ) async {
      final screen = await _open(tester);
      expect(find.bySemanticsLabel('Varsayılana dön'), findsNothing);

      await screen.db(() => screen.store.write(AppSettings.dayStart, 300));
      await tester.pumpAndSettle();
      expect(find.text('05:00'), findsOneWidget);
      expect(find.bySemanticsLabel('Varsayılana dön'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Varsayılana dön'));
      await tester.pumpAndSettle();
      expect(find.text('04:00'), findsOneWidget);
      expect(find.bySemanticsLabel('Varsayılana dön'), findsNothing);
      expect(find.text('Varsayılana döndü'), findsOneWidget);

      // Undo brings the old value back.
      await tester.tap(find.text('Geri al'));
      await tester.pumpAndSettle();
      expect(find.text('05:00'), findsOneWidget);
      expect(
        await screen.db(() => screen.store.read(AppSettings.dayStart)),
        300,
      );
    });
  });

  testWidgets('toggle rows flip on tap', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final harness = AppHarness(tester);
    final toggle = SettingDef.toggle(
      key: 'test.toggle',
      group: SettingGroup.tasks,
      scope: SettingScope.device,
      defaultValue: false,
      arbKey: 'settingTasksDefaultDuration',
    );
    // Rendered through a one-off row so the registry stays untouched.
    await tester.pumpWidget(
      ProviderScope(
        overrides: harness.overrides(),
        child: MaterialApp(
          theme: buildThemeData(sadeLight),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('tr'),
          home: Scaffold(body: SettingRow(def: toggle)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<AppSwitch>(find.byType(AppSwitch)).value, isFalse);
    await tester.tap(find.text('Zamanlayıcı süresi'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<AppSwitch>(find.byType(AppSwitch)).value, isTrue);
  });

  testWidgets('Diğer still reaches the settings', (tester) async {
    final screen = await _open(tester);
    final router = screen.container.read(appRouterProvider)..go('/today');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Diğer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    expect(
      router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/settings',
    );
    expect(find.text('Tema'), findsOneWidget);
  });
}
