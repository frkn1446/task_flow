import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('tr'),
    Locale('en'),
  ];

  /// Application name shown in the task switcher and window title.
  ///
  /// In tr, this message translates to:
  /// **'task_flow'**
  String get appTitle;

  /// Settings group title.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm'**
  String get settingsGroupAppearance;

  /// Settings group title.
  ///
  /// In tr, this message translates to:
  /// **'Bugün ekranı'**
  String get settingsGroupToday;

  /// Settings group title.
  ///
  /// In tr, this message translates to:
  /// **'Görevler'**
  String get settingsGroupTasks;

  /// Settings group title.
  ///
  /// In tr, this message translates to:
  /// **'Zaman ve bütçe'**
  String get settingsGroupTimeAndBudget;

  /// Settings group title.
  ///
  /// In tr, this message translates to:
  /// **'Zamanlayıcı'**
  String get settingsGroupTimer;

  /// Settings group title.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get settingsGroupNotifications;

  /// Settings group title.
  ///
  /// In tr, this message translates to:
  /// **'Rutinler'**
  String get settingsGroupRoutines;

  /// Settings group title.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlaştırma'**
  String get settingsGroupGamification;

  /// Settings group title.
  ///
  /// In tr, this message translates to:
  /// **'Cihaz'**
  String get settingsGroupDevice;

  /// Settings group title.
  ///
  /// In tr, this message translates to:
  /// **'Veri'**
  String get settingsGroupData;

  /// Settings group title.
  ///
  /// In tr, this message translates to:
  /// **'Masaüstü'**
  String get settingsGroupDesktop;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get settingAppearanceThemeTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamanın görünüm teması'**
  String get settingAppearanceThemeDescription;

  /// Theme option name.
  ///
  /// In tr, this message translates to:
  /// **'Sade'**
  String get settingAppearanceThemeOptionSade;

  /// Theme option name.
  ///
  /// In tr, this message translates to:
  /// **'Belge'**
  String get settingAppearanceThemeOptionBelge;

  /// Theme option name.
  ///
  /// In tr, this message translates to:
  /// **'Gece'**
  String get settingAppearanceThemeOptionGece;

  /// Theme option name.
  ///
  /// In tr, this message translates to:
  /// **'Akış'**
  String get settingAppearanceThemeOptionAkis;

  /// Theme option name.
  ///
  /// In tr, this message translates to:
  /// **'Pastel'**
  String get settingAppearanceThemeOptionPastel;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Açık / koyu'**
  String get settingAppearanceModeTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Sistemi izle ya da elle seç'**
  String get settingAppearanceModeDescription;

  /// Brightness option.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get settingAppearanceModeOptionSystem;

  /// Brightness option.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get settingAppearanceModeOptionLight;

  /// Brightness option.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get settingAppearanceModeOptionDark;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Gün başlangıcı'**
  String get settingTimeDayStartTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Yeni gün bu saatte başlar; öncesi önceki günün sayılır'**
  String get settingTimeDayStartDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılan süre'**
  String get settingTasksDefaultDurationTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Süresi girilmeyen görevlerde kullanılır'**
  String get settingTasksDefaultDurationDescription;

  /// Bottom tab / navigation rail label.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get tabToday;

  /// Bottom tab / navigation rail label.
  ///
  /// In tr, this message translates to:
  /// **'Takvim'**
  String get tabCalendar;

  /// Bottom tab / navigation rail label.
  ///
  /// In tr, this message translates to:
  /// **'Projeler'**
  String get tabProjects;

  /// Bottom tab / navigation rail label.
  ///
  /// In tr, this message translates to:
  /// **'İstatistik'**
  String get tabStats;

  /// Bottom tab / navigation rail label.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get tabSettings;

  /// Text on screens that are not built yet.
  ///
  /// In tr, this message translates to:
  /// **'Bu ekran sonraki aşamalarda gelecek.'**
  String get placeholderComingSoon;

  /// Title of the timer screen.
  ///
  /// In tr, this message translates to:
  /// **'Zamanlayıcı'**
  String get screenTimerTitle;

  /// Title of the suggestion screen.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi ne yapsam?'**
  String get screenSuggestTitle;

  /// Title of the task detail screen.
  ///
  /// In tr, this message translates to:
  /// **'Görev'**
  String get screenTaskTitle;

  /// Accessibility label of the floating add button.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get addButtonLabel;

  /// Label of the undo action in the snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Geri al'**
  String get actionUndo;

  /// Cancel button of dialogs.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get actionCancel;

  /// Default confirm button of dialogs.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get actionConfirm;

  /// Close button / accessibility label of sheets.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get actionClose;

  /// Accessibility label of the sheet drag handle.
  ///
  /// In tr, this message translates to:
  /// **'Sayfayı kapatmak için aşağı kaydır'**
  String get sheetHandleLabel;

  /// Default title of empty states.
  ///
  /// In tr, this message translates to:
  /// **'Burada henüz bir şey yok'**
  String get emptyStateDefaultTitle;

  /// Hint of the settings search field.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlarda ara'**
  String get settingsSearchHint;

  /// Empty state of the settings search.
  ///
  /// In tr, this message translates to:
  /// **'Aramanla eşleşen ayar yok'**
  String get settingsSearchEmpty;

  /// Button that restores a setting default.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılana dön'**
  String get settingsResetToDefault;

  /// Snackbar after resetting one setting.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılana döndü'**
  String get settingsResetDone;

  /// Value text of a switched-on setting.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get settingsOn;

  /// Value text of a switched-off setting.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get settingsOff;

  /// Placeholder text in the quick-add sheet.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı ekleme sonraki aşamalarda gelecek.'**
  String get quickAddComingSoon;

  /// Title of the quick-add sheet.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı ekle'**
  String get quickAddTitle;

  /// Title of the settings screen.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsTitle;

  /// Accessibility label of the minus button in the setting editor.
  ///
  /// In tr, this message translates to:
  /// **'Azalt'**
  String get settingsStepperDecrease;

  /// Accessibility label of the plus button in the setting editor.
  ///
  /// In tr, this message translates to:
  /// **'Artır'**
  String get settingsStepperIncrease;

  /// Accessibility label of the clear button of the search field.
  ///
  /// In tr, this message translates to:
  /// **'Aramayı temizle'**
  String get settingsSearchClear;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
