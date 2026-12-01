import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/features/settings/presentation/gallery/kit_sheet.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

import '../support/golden.dart' show enableBlurredShadows;
import '../support/kit_harness.dart';

/// Golden images of the whole component kit — every component, in every one
/// of the 5 themes, light and dark (ROADMAP 0.4.5) — and the overview images
/// for the auditor, one per theme, light | dark side by side
/// (`docs/screenshots/kit/genel_<tema>.png`, width ≤ 1600 px).
void main() {
  group('kit per theme and brightness', () {
    for (final (name, tokens) in allVariants) {
      testWidgets(name, (tester) async {
        await pumpKit(
          tester,
          tokens,
          const KitSheet(),
          height: 2600,
          scroll: true,
        );
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(KitSheet),
          matchesGoldenFile('kit/${name.replaceFirst('/', '_')}.png'),
        );
      });
    }
  });

  group('overview images (docs/screenshots/kit)', () {
    for (final spec in appThemes.values) {
      testWidgets(spec.id.name, (tester) async {
        enableBlurredShadows();
        const columnWidth = 780.0;
        tester.view
          ..physicalSize = const Size(columnWidth * 2, 2600)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        Widget column(ThemeTokens tokens) => SizedBox(
          width: columnWidth,
          child: Theme(data: buildThemeData(tokens), child: const KitSheet()),
        );
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildThemeData(spec.light!),
            locale: const Locale('tr'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: Scaffold(
              body: SingleChildScrollView(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [column(spec.light!), column(spec.dark!)],
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(Row).first,
          matchesGoldenFile(
            '../../docs/screenshots/kit/genel_${spec.id.name}.png',
          ),
        );
      });
    }
  });
}
