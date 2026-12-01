import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

import '../../support/harness.dart';

/// Pumps [child] in the app theme with Turkish strings.
Future<void> _pump(WidgetTester tester, Widget child, {bool dark = false}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: buildThemeData(dark ? sadeDark : sadeLight),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('tr'),
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('EmptyState', () {
    testWidgets('default title, optional message and action', (tester) async {
      await _pump(tester, const EmptyState());
      expect(find.text('Burada henüz bir şey yok'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);

      await _pump(
        tester,
        const EmptyState(
          title: 'Görev yok',
          message: 'Yeni bir görev ekleyebilirsin.',
          action: Text('Ekle'),
        ),
      );
      expect(find.text('Görev yok'), findsOneWidget);
      expect(find.text('Yeni bir görev ekleyebilirsin.'), findsOneWidget);
      expect(find.text('Ekle'), findsOneWidget);
      expect(find.text('Burada henüz bir şey yok'), findsNothing);
    });

    testWidgets('works in dark and repaints on theme change', (tester) async {
      await _pump(tester, const EmptyState(), dark: true);
      expect(find.byType(EmptyState), findsOneWidget);
      await _pump(tester, const EmptyState());
      expect(find.byType(EmptyState), findsOneWidget);
    });
  });

  group('showConfirmDialog', () {
    Future<void> open(
      WidgetTester tester,
      void Function(Future<bool> result) onResult, {
      bool destructive = false,
    }) async {
      await _pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => onResult(
              showConfirmDialog(
                context,
                title: 'Silinsin mi?',
                message: 'Bu işlem geri alınabilir.',
                confirmLabel: 'Sil',
                destructive: destructive,
              ),
            ),
            child: const Text('aç'),
          ),
        ),
      );
      await tester.tap(find.text('aç'));
      await tester.pumpAndSettle();
    }

    testWidgets('confirm resolves true', (tester) async {
      late Future<bool> result;
      await open(tester, (r) => result = r);
      expect(find.text('Silinsin mi?'), findsOneWidget);
      expect(find.text('Bu işlem geri alınabilir.'), findsOneWidget);
      await tester.tap(find.text('Sil'));
      await tester.pumpAndSettle();
      expect(await result, isTrue);
      expect(find.text('Silinsin mi?'), findsNothing);
    });

    testWidgets('cancel resolves false with the default label', (tester) async {
      late Future<bool> result;
      await open(tester, (r) => result = r);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(await result, isFalse);
    });

    testWidgets('tapping outside counts as no', (tester) async {
      late Future<bool> result;
      await open(tester, (r) => result = r);
      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();
      expect(await result, isFalse);
    });

    testWidgets('destructive confirm uses the danger colour', (tester) async {
      late Future<bool> result;
      await open(tester, (r) => result = r, destructive: true);
      final text = tester.widget<Text>(find.text('Sil'));
      expect(text.style!.color, sadeLight.colors.danger);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      await result;
    });

    testWidgets('buttons meet the minimum touch size', (tester) async {
      late Future<bool> result;
      await open(tester, (r) => result = r);
      for (final label in ['Sil', 'Vazgeç']) {
        final size = tester.getSize(
          find
              .ancestor(
                of: find.text(label),
                matching: find.byType(ConstrainedBox),
              )
              .first,
        );
        expect(size.height, greaterThanOrEqualTo(44), reason: label);
        expect(size.width, greaterThanOrEqualTo(44), reason: label);
      }
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      await result;
    });
  });

  group('showAppBottomSheet', () {
    testWidgets('shows title and content, closes with a value', (tester) async {
      late Future<String?> result;
      await _pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => result = showAppBottomSheet<String>(
              context,
              title: 'Seç',
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).pop('a'),
                child: const Text('Seçenek A'),
              ),
            ),
            child: const Text('aç'),
          ),
        ),
      );
      await tester.tap(find.text('aç'));
      await tester.pumpAndSettle();
      expect(find.text('Seç'), findsOneWidget);
      expect(find.byType(AppBottomSheetScaffold), findsOneWidget);
      expect(
        find.bySemanticsLabel('Sayfayı kapatmak için aşağı kaydır'),
        findsOneWidget,
      );
      await tester.tap(find.text('Seçenek A'));
      await tester.pumpAndSettle();
      expect(await result, 'a');
      expect(find.text('Seç'), findsNothing);
    });

    testWidgets('title is optional and a drag down dismisses', (tester) async {
      late Future<String?> result;
      await _pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => result = showAppBottomSheet<String>(
              context,
              builder: (context) => const Text('içerik'),
            ),
            child: const Text('aç'),
          ),
        ),
      );
      await tester.tap(find.text('aç'));
      await tester.pumpAndSettle();
      expect(find.text('içerik'), findsOneWidget);
      await tester.drag(find.text('içerik'), const Offset(0, 600));
      await tester.pumpAndSettle();
      expect(find.text('içerik'), findsNothing);
      expect(await result, isNull);
    });

    testWidgets('scrolls long content within 90% of the height', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(400, 600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showAppBottomSheet<void>(
              context,
              title: 'Uzun',
              builder: (context) => Column(
                children: [for (var i = 0; i < 40; i++) Text('satır $i')],
              ),
            ),
            child: const Text('aç'),
          ),
        ),
      );
      await tester.tap(find.text('aç'));
      await tester.pumpAndSettle();
      final sheet = tester.getRect(find.byType(AppBottomSheetScaffold));
      expect(sheet.height, lessThanOrEqualTo(600 * 0.9 + 0.5));
      // Below the visible sheet until scrolled into view.
      expect(tester.getRect(find.text('satır 39')).top, greaterThan(600));
      await tester.drag(find.text('satır 3'), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('satır 39')).top, lessThan(600));
    });
  });

  group('UndoSnackbarService', () {
    Future<ProviderContainer> pumpApp(
      WidgetTester tester,
      AppHarness harness,
    ) async {
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: harness.overrides(),
          child: const TaskFlowApp(),
        ),
      );
      await tester.pumpAndSettle();
      return ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
    }

    testWidgets('undo runs the callback and reports undone', (tester) async {
      final container = await pumpApp(tester, AppHarness(tester));
      final service = container.read(undoSnackbarServiceProvider);
      var undone = 0;
      late Future<UndoOutcome> outcome;
      outcome = service.show('Görev silindi', onUndo: () => undone++);
      await tester.pumpAndSettle();
      expect(find.text('Görev silindi'), findsOneWidget);
      await tester.tap(find.text('Geri al'));
      await tester.pumpAndSettle();
      expect(await outcome, UndoOutcome.undone);
      expect(undone, 1);
    });

    testWidgets('the bar disappears after 4 seconds and the change stays', (
      tester,
    ) async {
      final container = await pumpApp(tester, AppHarness(tester));
      final service = container.read(undoSnackbarServiceProvider);
      var undone = 0;
      final outcome = service.show('Silindi', onUndo: () => undone++);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));
      expect(find.text('Silindi'), findsOneWidget);
      // The 4 s timer starts once the bar has slid in.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Silindi'), findsNothing);
      expect(await outcome, UndoOutcome.dismissed);
      expect(undone, 0);
    });

    testWidgets('a new message replaces the old one', (tester) async {
      final container = await pumpApp(tester, AppHarness(tester));
      final service = container.read(undoSnackbarServiceProvider);
      final first = service.show('Birinci', onUndo: () {});
      await tester.pump();
      final second = service.show('İkinci', onUndo: () {});
      await tester.pumpAndSettle();
      expect(find.text('İkinci'), findsOneWidget);
      expect(await first, UndoOutcome.dismissed);
      await tester.tap(find.text('Geri al'));
      await tester.pumpAndSettle();
      expect(await second, UndoOutcome.undone);
    });

    testWidgets('without an undo callback there is no action', (tester) async {
      final container = await pumpApp(tester, AppHarness(tester));
      final service = container.read(undoSnackbarServiceProvider);
      unawaited(service.show('Bilgi'));
      await tester.pumpAndSettle();
      expect(find.text('Bilgi'), findsOneWidget);
      expect(find.text('Geri al'), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    test('does nothing while the app is not mounted', () async {
      final service = UndoSnackbarService(GlobalKey(), GlobalKey());
      expect(await service.show('x'), UndoOutcome.dismissed);
    });
  });

  testWidgets('the floating + opens the quick-add placeholder sheet', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final harness = AppHarness(tester);
    await tester.pumpWidget(
      ProviderScope(overrides: harness.overrides(), child: const TaskFlowApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Hızlı ekle'), findsOneWidget);
    expect(
      find.text('Hızlı ekleme sonraki aşamalarda gelecek.'),
      findsOneWidget,
    );
  });
}
