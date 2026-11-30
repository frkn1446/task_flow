import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// The UI language is Turkish (DECISIONS R10). `app_en.arb` is only a
/// skeleton, so the locale is fixed instead of following the device.
const appLocale = Locale('tr');

/// Locale used by `intl` date and number formatting.
const appIntlLocale = 'tr_TR';

/// Sets the default `intl` locale and loads Turkish date symbols from the
/// bundled `intl` data (no network).
Future<void> initializeAppLocale() async {
  Intl.defaultLocale = appIntlLocale;
  await initializeDateFormatting(appIntlLocale);
}
