import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/locale.dart';
import 'package:task_flow/app/router.dart';
import 'package:task_flow/core/theme/theme.dart';
import 'package:task_flow/core/widgets/undo_snackbar.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Root widget: MaterialApp.router, theme and localization wiring
/// (DESIGN §1.1). The theme (chosen theme, light/dark/system) comes from the
/// settings through the theme providers.
class TaskFlowApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      routerConfig: ref.watch(appRouterProvider),
      scaffoldMessengerKey: ref.watch(rootMessengerKeyProvider),
      builder: (context, child) {
        // The in-app text size multiplies the system font scale.
        final media = MediaQuery.of(context);
        final factor = ref.watch(appTextScaleProvider);
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(media.textScaler.scale(1) * factor),
          ),
          child: KeyedSubtree(
            key: ref.watch(rootContextKeyProvider),
            child: child!,
          ),
        );
      },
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
    );
  }
}
