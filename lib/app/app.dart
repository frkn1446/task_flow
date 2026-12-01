import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/locale.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Root widget: MaterialApp, theme and localization wiring (DESIGN §1.1).
///
/// The theme (chosen theme, light/dark/system) comes from the settings
/// through the theme providers. The router (ROADMAP 0.3.8) replaces the
/// placeholder home.
class TaskFlowApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: ref.watch(lightThemeDataProvider),
      darkTheme: ref.watch(darkThemeDataProvider),
      themeMode: ref.watch(selectedThemeModeProvider),
      locale: appLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      // material_ui ships its own Material/Cupertino/Widgets localizations;
      // the flutter_localizations delegates in
      // AppLocalizations.localizationsDelegates target package:flutter's
      // MaterialLocalizations type and are not found by material_ui widgets.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: const _SkeletonHome(),
    );
  }
}

class _SkeletonHome extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(AppLocalizations.of(context).skeletonHomeMessage),
      ),
    );
  }
}
