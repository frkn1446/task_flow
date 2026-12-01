import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

import 'golden.dart' show enableBlurredShadows;

/// Every theme × brightness the kit must render in.
final allVariants = <(String, ThemeTokens)>[
  for (final spec in appThemes.values) ...[
    ('${spec.id.name}/light', spec.light!),
    ('${spec.id.name}/dark', spec.dark!),
  ],
];

/// Pumps [child] under [tokens] with Turkish strings at [textScale] and a
/// 400 × [height] surface.
Future<void> pumpKit(
  WidgetTester tester,
  ThemeTokens tokens,
  Widget child, {
  double textScale = 1,
  double width = 400,
  double height = 800,
  bool scroll = false,
}) async {
  enableBlurredShadows();
  tester.view
    ..physicalSize = Size(width, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildThemeData(tokens),
      locale: const Locale('tr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        backgroundColor: tokens.colors.background,
        body: scroll
            ? SingleChildScrollView(child: child)
            : Padding(
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(child: child),
              ),
      ),
    ),
  );
  // Let a theme change finish animating (tokens swap at its midpoint).
  await tester.pump(const Duration(seconds: 1));
}
