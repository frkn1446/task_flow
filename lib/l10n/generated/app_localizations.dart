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

  /// Appearance setting: settingAppearanceDensityTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yoğunluk'**
  String get settingAppearanceDensityTitle;

  /// Appearance setting: settingAppearanceDensityDescription.
  ///
  /// In tr, this message translates to:
  /// **'Listelerdeki boşluk miktarı'**
  String get settingAppearanceDensityDescription;

  /// Appearance setting: settingAppearanceDensityOptionComfortable.
  ///
  /// In tr, this message translates to:
  /// **'Rahat'**
  String get settingAppearanceDensityOptionComfortable;

  /// Appearance setting: settingAppearanceDensityOptionCompact.
  ///
  /// In tr, this message translates to:
  /// **'Sıkı'**
  String get settingAppearanceDensityOptionCompact;

  /// Appearance setting: settingAppearanceCornersTitle.
  ///
  /// In tr, this message translates to:
  /// **'Köşe yuvarlaklığı'**
  String get settingAppearanceCornersTitle;

  /// Appearance setting: settingAppearanceCornersDescription.
  ///
  /// In tr, this message translates to:
  /// **'Kartların ve düğmelerin köşeleri'**
  String get settingAppearanceCornersDescription;

  /// Appearance setting: settingAppearanceCornersOptionTheme.
  ///
  /// In tr, this message translates to:
  /// **'Tema varsayılanı'**
  String get settingAppearanceCornersOptionTheme;

  /// Appearance setting: settingAppearanceCornersOptionSharp.
  ///
  /// In tr, this message translates to:
  /// **'Keskin'**
  String get settingAppearanceCornersOptionSharp;

  /// Appearance setting: settingAppearanceCornersOptionRound.
  ///
  /// In tr, this message translates to:
  /// **'Yuvarlak'**
  String get settingAppearanceCornersOptionRound;

  /// Appearance setting: settingAppearanceListStyleTitle.
  ///
  /// In tr, this message translates to:
  /// **'Liste stili'**
  String get settingAppearanceListStyleTitle;

  /// Appearance setting: settingAppearanceListStyleDescription.
  ///
  /// In tr, this message translates to:
  /// **'Satırlar çizgiyle mi, kartla mı ayrılsın'**
  String get settingAppearanceListStyleDescription;

  /// Appearance setting: settingAppearanceListStyleOptionTheme.
  ///
  /// In tr, this message translates to:
  /// **'Tema varsayılanı'**
  String get settingAppearanceListStyleOptionTheme;

  /// Appearance setting: settingAppearanceListStyleOptionLines.
  ///
  /// In tr, this message translates to:
  /// **'Çizgili'**
  String get settingAppearanceListStyleOptionLines;

  /// Appearance setting: settingAppearanceListStyleOptionCards.
  ///
  /// In tr, this message translates to:
  /// **'Kartlı'**
  String get settingAppearanceListStyleOptionCards;

  /// Appearance setting: settingTimeWeekStartTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hafta başlangıcı'**
  String get settingTimeWeekStartTitle;

  /// Appearance setting: settingTimeWeekStartDescription.
  ///
  /// In tr, this message translates to:
  /// **'Takvimin ilk sütunu; haftalık hesaplar pazartesiden sayılır'**
  String get settingTimeWeekStartDescription;

  /// Appearance setting: settingTimeWeekStartOptionMonday.
  ///
  /// In tr, this message translates to:
  /// **'Pazartesi'**
  String get settingTimeWeekStartOptionMonday;

  /// Appearance setting: settingTimeWeekStartOptionSunday.
  ///
  /// In tr, this message translates to:
  /// **'Pazar'**
  String get settingTimeWeekStartOptionSunday;

  /// Appearance setting: settingTimeClockTitle.
  ///
  /// In tr, this message translates to:
  /// **'Saat biçimi'**
  String get settingTimeClockTitle;

  /// Appearance setting: settingTimeClockDescription.
  ///
  /// In tr, this message translates to:
  /// **'Saatlerin yazılışı'**
  String get settingTimeClockDescription;

  /// Appearance setting: settingTimeClockOptionH24.
  ///
  /// In tr, this message translates to:
  /// **'24 saat'**
  String get settingTimeClockOptionH24;

  /// Appearance setting: settingTimeClockOptionH12.
  ///
  /// In tr, this message translates to:
  /// **'12 saat'**
  String get settingTimeClockOptionH12;

  /// Time of day before noon (12-hour clock).
  ///
  /// In tr, this message translates to:
  /// **'ÖÖ {time}'**
  String timeAm(String time);

  /// Time of day after noon (12-hour clock).
  ///
  /// In tr, this message translates to:
  /// **'ÖS {time}'**
  String timePm(String time);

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

  /// Task priority label.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek'**
  String get priorityHigh;

  /// Task priority label.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get priorityMedium;

  /// Task priority label.
  ///
  /// In tr, this message translates to:
  /// **'Düşük'**
  String get priorityLow;

  /// Status of a skipped task.
  ///
  /// In tr, this message translates to:
  /// **'Atlandı'**
  String get taskStatusSkipped;

  /// Status of a task that waits.
  ///
  /// In tr, this message translates to:
  /// **'Beklemede'**
  String get taskStatusWaiting;

  /// Start button label.
  ///
  /// In tr, this message translates to:
  /// **'Başlat'**
  String get actionStart;

  /// Pause button label.
  ///
  /// In tr, this message translates to:
  /// **'Duraklat'**
  String get actionPause;

  /// Resume button label.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get actionResume;

  /// Check item: did it.
  ///
  /// In tr, this message translates to:
  /// **'Yaptım'**
  String get checklistDone;

  /// Check item: not needed today.
  ///
  /// In tr, this message translates to:
  /// **'Gerek yok'**
  String get checklistNotNeeded;

  /// Button that suggests the next task.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi ne yapsam?'**
  String get nowWhatLabel;

  /// Remaining time of a timer.
  ///
  /// In tr, this message translates to:
  /// **'{time} kaldı'**
  String timerRemaining(String time);

  /// Planned time of the day.
  ///
  /// In tr, this message translates to:
  /// **'{duration} planlandı'**
  String budgetPlanned(String duration);

  /// Available time of the day.
  ///
  /// In tr, this message translates to:
  /// **'{duration} kullanılabilir'**
  String budgetAvailable(String duration);

  /// Routine part of the day budget.
  ///
  /// In tr, this message translates to:
  /// **'Rutinler {duration}'**
  String budgetRoutines(String duration);

  /// Task part of the day budget.
  ///
  /// In tr, this message translates to:
  /// **'İşler {duration}'**
  String budgetTasks(String duration);

  /// Free part of the day budget.
  ///
  /// In tr, this message translates to:
  /// **'Boşta {duration}'**
  String budgetFree(String duration);

  /// Label of the planned time.
  ///
  /// In tr, this message translates to:
  /// **'Planlanan'**
  String get budgetPlannedLabel;

  /// Label of the available time.
  ///
  /// In tr, this message translates to:
  /// **'Kullanılabilir'**
  String get budgetAvailableLabel;

  /// Label of the free time.
  ///
  /// In tr, this message translates to:
  /// **'Boşta'**
  String get budgetFreeLabel;

  /// Short planned time (ring card).
  ///
  /// In tr, this message translates to:
  /// **'{duration} planlı'**
  String budgetPlannedShort(String duration);

  /// Available and free time.
  ///
  /// In tr, this message translates to:
  /// **'{available} kullanılabilir · {free} boşta'**
  String budgetAvailableFree(String available, String free);

  /// Compact budget line.
  ///
  /// In tr, this message translates to:
  /// **'{planned} / {available} · {free} boşta'**
  String budgetBarLine(String planned, String available, String free);

  /// Accessibility label of a project header that is open.
  ///
  /// In tr, this message translates to:
  /// **'Daralt'**
  String get projectCollapse;

  /// Accessibility label of a project header that is collapsed.
  ///
  /// In tr, this message translates to:
  /// **'Aç'**
  String get projectExpand;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Metin boyutu'**
  String get settingAppearanceTextScaleTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Sistem yazı boyutunun üstüne uygulanır'**
  String get settingAppearanceTextScaleDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Vurgu rengi'**
  String get settingAppearanceAccentTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Temanın dört rengi arasından seç'**
  String get settingAppearanceAccentDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek kontrast'**
  String get settingAppearanceHighContrastTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Daha koyu metin ve belirgin çizgiler'**
  String get settingAppearanceHighContrastDescription;

  /// Title of the theme picker sheet.
  ///
  /// In tr, this message translates to:
  /// **'Tema seç'**
  String get themePickerTitle;

  /// Developer menu entry that opens the component gallery.
  ///
  /// In tr, this message translates to:
  /// **'Bileşen galerisi'**
  String get settingsGallery;

  /// Title of the component gallery screen.
  ///
  /// In tr, this message translates to:
  /// **'Bileşen galerisi'**
  String get galleryTitle;

  /// Sample task title in the gallery.
  ///
  /// In tr, this message translates to:
  /// **'Literatür tablosunu doldur'**
  String get gallerySampleTask1;

  /// Sample task title in the gallery.
  ///
  /// In tr, this message translates to:
  /// **'Spor — Göğüs günü'**
  String get gallerySampleTask2;

  /// Sample task title in the gallery.
  ///
  /// In tr, this message translates to:
  /// **'Yöntem bölümü taslağı'**
  String get gallerySampleTask3;

  /// Sample task title in the gallery.
  ///
  /// In tr, this message translates to:
  /// **'Sınıflandırmayı doğrula'**
  String get gallerySampleTask4;

  /// Sample routine title in the gallery.
  ///
  /// In tr, this message translates to:
  /// **'Sabah rutini'**
  String get gallerySampleRoutine;

  /// Sample check item in the gallery.
  ///
  /// In tr, this message translates to:
  /// **'Tıraş'**
  String get gallerySampleChecklist;

  /// Sample project name in the gallery.
  ///
  /// In tr, this message translates to:
  /// **'Tez'**
  String get gallerySampleProject1;

  /// Sample project name in the gallery.
  ///
  /// In tr, this message translates to:
  /// **'Gold AI'**
  String get gallerySampleProject2;

  /// Sample project meta line in the gallery.
  ///
  /// In tr, this message translates to:
  /// **'Bugün 3 / 10 sayfa · 12 gün'**
  String get gallerySampleProjectMeta;

  /// Caption of the running timer in the gallery.
  ///
  /// In tr, this message translates to:
  /// **'{project} · çalışıyor'**
  String gallerySampleRunning(String project);

  /// Gallery section title.
  ///
  /// In tr, this message translates to:
  /// **'Görev satırları'**
  String get gallerySectionTasks;

  /// Gallery section title.
  ///
  /// In tr, this message translates to:
  /// **'Proje başlıkları'**
  String get gallerySectionProjects;

  /// Gallery section title.
  ///
  /// In tr, this message translates to:
  /// **'Kontrol maddeleri'**
  String get gallerySectionChecks;

  /// Gallery section title.
  ///
  /// In tr, this message translates to:
  /// **'Zamanlayıcı'**
  String get gallerySectionTimer;

  /// Gallery section title.
  ///
  /// In tr, this message translates to:
  /// **'Günlük bütçe'**
  String get gallerySectionBudget;

  /// Gallery section title.
  ///
  /// In tr, this message translates to:
  /// **'Düğmeler ve çipler'**
  String get gallerySectionButtons;

  /// Gallery section title.
  ///
  /// In tr, this message translates to:
  /// **'Gezinme'**
  String get gallerySectionNavigation;

  /// Gallery section title.
  ///
  /// In tr, this message translates to:
  /// **'İkonlar'**
  String get gallerySectionIcons;

  /// Gallery section title.
  ///
  /// In tr, this message translates to:
  /// **'Boş durum'**
  String get gallerySectionEmpty;

  /// Label of the theme switch in the gallery.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get galleryThemeLabel;

  /// Label of the dark switch in the gallery.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get galleryDarkLabel;

  /// Button that creates a project.
  ///
  /// In tr, this message translates to:
  /// **'Yeni proje'**
  String get projectsNew;

  /// Button that turns on reorder mode.
  ///
  /// In tr, this message translates to:
  /// **'Sırala'**
  String get projectsSort;

  /// Button that leaves reorder mode.
  ///
  /// In tr, this message translates to:
  /// **'Bitti'**
  String get projectsSortDone;

  /// Empty Projeler tab title.
  ///
  /// In tr, this message translates to:
  /// **'Henüz proje yok'**
  String get projectsEmptyTitle;

  /// Empty Projeler tab message.
  ///
  /// In tr, this message translates to:
  /// **'Bir proje ekle; adımlarını sonra eklersin.'**
  String get projectsEmptyMessage;

  /// Projeler group: active projects.
  ///
  /// In tr, this message translates to:
  /// **'Aktif'**
  String get projectGroupActive;

  /// Projeler group: projects on hold.
  ///
  /// In tr, this message translates to:
  /// **'Beklemede'**
  String get projectGroupOnHold;

  /// Projeler group: someday projects.
  ///
  /// In tr, this message translates to:
  /// **'Bir gün'**
  String get projectGroupSomeday;

  /// Projeler group: pools of things to do when there is time.
  ///
  /// In tr, this message translates to:
  /// **'Vakit kalırsa'**
  String get projectGroupPool;

  /// Projeler group: archived projects.
  ///
  /// In tr, this message translates to:
  /// **'Arşiv'**
  String get projectGroupArchived;

  /// Deadline is today.
  ///
  /// In tr, this message translates to:
  /// **'Bugün bitiyor'**
  String get projectDueToday;

  /// Days left until the deadline.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün kaldı'**
  String projectDueIn(int count);

  /// Days past the deadline.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün gecikti'**
  String projectOverdue(int count);

  /// Short date, e.g. 15 Aralık.
  ///
  /// In tr, this message translates to:
  /// **'{day} {month}'**
  String projectDateShort(int day, String month);

  /// Pool pick mode: the next item in order.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki'**
  String get projectPickNext;

  /// Pool pick mode: a random item.
  ///
  /// In tr, this message translates to:
  /// **'Rastgele'**
  String get projectPickRandom;

  /// Project type: steps are done one after another.
  ///
  /// In tr, this message translates to:
  /// **'Sıralı'**
  String get projectTypeSequential;

  /// Project type: steps can be done in any order.
  ///
  /// In tr, this message translates to:
  /// **'Serbest'**
  String get projectTypeParallel;

  /// Project type: a pool of things to do some day.
  ///
  /// In tr, this message translates to:
  /// **'Havuz'**
  String get projectTypePool;

  /// Project card of a project without tasks.
  ///
  /// In tr, this message translates to:
  /// **'Henüz görev yok'**
  String get projectNoTasks;

  /// Button that brings an archived project back.
  ///
  /// In tr, this message translates to:
  /// **'Arşivden çıkar'**
  String get projectRestoreFromArchive;

  /// Accessibility label of the reorder handle.
  ///
  /// In tr, this message translates to:
  /// **'Sürükleyerek sırala'**
  String get projectDragHandle;

  /// Title of the create-project sheet.
  ///
  /// In tr, this message translates to:
  /// **'Yeni proje'**
  String get projectCreateTitle;

  /// Label of the project name field.
  ///
  /// In tr, this message translates to:
  /// **'Ad'**
  String get projectNameLabel;

  /// Hint of the project name field.
  ///
  /// In tr, this message translates to:
  /// **'Proje adı'**
  String get projectNameHint;

  /// Error shown when the project name is empty.
  ///
  /// In tr, this message translates to:
  /// **'Bir ad yazman gerekiyor'**
  String get projectNameRequired;

  /// Button that creates the project.
  ///
  /// In tr, this message translates to:
  /// **'Oluştur'**
  String get projectCreateAction;

  /// Label of the project type selector.
  ///
  /// In tr, this message translates to:
  /// **'Tür'**
  String get projectTypeLabel;

  /// Title of the edit-project screen.
  ///
  /// In tr, this message translates to:
  /// **'Projeyi düzenle'**
  String get projectEditTitle;

  /// Label of the description field.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama'**
  String get projectDescriptionLabel;

  /// Label of the category field.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get projectCategoryLabel;

  /// Label of the colour selector.
  ///
  /// In tr, this message translates to:
  /// **'Renk'**
  String get projectColorLabel;

  /// Accessibility name of a colour.
  ///
  /// In tr, this message translates to:
  /// **'Renk {number}'**
  String projectColorOption(int number);

  /// Label of the emoji field.
  ///
  /// In tr, this message translates to:
  /// **'Emoji'**
  String get projectEmojiLabel;

  /// Label of the status selector.
  ///
  /// In tr, this message translates to:
  /// **'Durum'**
  String get projectStatusLabel;

  /// Label of the deadline row.
  ///
  /// In tr, this message translates to:
  /// **'Son tarih'**
  String get projectDeadlineLabel;

  /// Shown when a project has no deadline.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get projectDeadlineNone;

  /// Title of the pace target section.
  ///
  /// In tr, this message translates to:
  /// **'Tempo hedefi'**
  String get projectTargetTitle;

  /// Label of the target unit field.
  ///
  /// In tr, this message translates to:
  /// **'Birim (sayfa, soru…)'**
  String get projectTargetUnitLabel;

  /// Label of the target amount field.
  ///
  /// In tr, this message translates to:
  /// **'Toplam miktar'**
  String get projectTargetTotalLabel;

  /// Error shown for an invalid target amount.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir sayı yaz'**
  String get projectTargetInvalid;

  /// Label of the pool pick-mode selector.
  ///
  /// In tr, this message translates to:
  /// **'Seçim'**
  String get projectPoolPickLabel;

  /// Button that saves the project.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get projectSave;

  /// Button that deletes the project.
  ///
  /// In tr, this message translates to:
  /// **'Projeyi sil'**
  String get projectDelete;

  /// Title of the delete confirmation.
  ///
  /// In tr, this message translates to:
  /// **'Proje silinsin mi?'**
  String get projectDeleteConfirmTitle;

  /// Message of the delete confirmation.
  ///
  /// In tr, this message translates to:
  /// **'Çöp kutusuna taşınır; 30 gün içinde geri alabilirsin.'**
  String get projectDeleteConfirmMessage;

  /// Shown after a project was deleted.
  ///
  /// In tr, this message translates to:
  /// **'Proje silindi'**
  String get projectDeleted;

  /// Shown when a project is gone.
  ///
  /// In tr, this message translates to:
  /// **'Bu proje artık yok'**
  String get projectNotFound;

  /// Title of the date picker.
  ///
  /// In tr, this message translates to:
  /// **'Tarih seç'**
  String get datePickerTitle;

  /// Button that clears the chosen date.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get datePickerClear;

  /// Button that picks today.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get datePickerToday;

  /// Accessibility label: previous month.
  ///
  /// In tr, this message translates to:
  /// **'Önceki ay'**
  String get datePickerPrevMonth;

  /// Accessibility label: next month.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki ay'**
  String get datePickerNextMonth;

  /// Month name (1 = Ocak).
  ///
  /// In tr, this message translates to:
  /// **'{month, select, 1{Ocak} 2{Şubat} 3{Mart} 4{Nisan} 5{Mayıs} 6{Haziran} 7{Temmuz} 8{Ağustos} 9{Eylül} 10{Ekim} 11{Kasım} 12{Aralık} other{}}'**
  String monthName(String month);

  /// Short weekday name (1 = Pzt).
  ///
  /// In tr, this message translates to:
  /// **'{day, select, 1{Pzt} 2{Sal} 3{Çar} 4{Per} 5{Cum} 6{Cmt} 7{Paz} other{}}'**
  String weekdayShort(String day);

  /// Accessibility label of a back button.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get actionBack;

  /// Gallery section title.
  ///
  /// In tr, this message translates to:
  /// **'Form alanları'**
  String get gallerySectionForm;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Sıradakilerin görünümü'**
  String get settingTodayUpcomingModeTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Sıralı projede aktif işten sonrakiler'**
  String get settingTodayUpcomingModeDescription;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'Aktif + soluk + N'**
  String get settingTodayUpcomingModeOptionFaded;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız aktif + N'**
  String get settingTodayUpcomingModeOptionCompact;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'Hepsi soluk'**
  String get settingTodayUpcomingModeOptionAll;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Soluk iş sayısı'**
  String get settingTodayDimmedCountTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Aktif işten sonra kaç iş soluk görünür'**
  String get settingTodayDimmedCountDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Satıra dokunma'**
  String get settingTodayRowTapTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Bir göreve dokununca ne olsun'**
  String get settingTodayRowTapDescription;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntıyı aç'**
  String get settingTodayRowTapOptionDetail;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'Doğrudan başlat'**
  String get settingTodayRowTapOptionStart;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Sağa kaydır'**
  String get settingTodaySwipeRightTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Bir görevi sağa kaydırınca'**
  String get settingTodaySwipeRightDescription;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'Tamamla'**
  String get settingTodaySwipeRightOptionComplete;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'Ertele'**
  String get settingTodaySwipeRightOptionPostpone;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'Hiçbir şey'**
  String get settingTodaySwipeRightOptionNone;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Sola kaydır'**
  String get settingTodaySwipeLeftTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Bir görevi sola kaydırınca'**
  String get settingTodaySwipeLeftDescription;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'Tamamla'**
  String get settingTodaySwipeLeftOptionComplete;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'Ertele'**
  String get settingTodaySwipeLeftOptionPostpone;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'Hiçbir şey'**
  String get settingTodaySwipeLeftOptionNone;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Titreşim'**
  String get settingAppearanceHapticsTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Bir görevi bitirince kısa titreşim'**
  String get settingAppearanceHapticsDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafları küçült'**
  String get settingTasksShrinkPhotosTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Eklenen fotoğrafların uzun kenarı 1920 pikseli geçmesin'**
  String get settingTasksShrinkPhotosDescription;

  /// Field chip and card title for attachments.
  ///
  /// In tr, this message translates to:
  /// **'Ek'**
  String get fieldAttachments;

  /// Button that opens the attachment source sheet.
  ///
  /// In tr, this message translates to:
  /// **'Ek ekle'**
  String get attachmentAdd;

  /// Attachment source.
  ///
  /// In tr, this message translates to:
  /// **'Kamera'**
  String get attachmentCamera;

  /// Attachment source.
  ///
  /// In tr, this message translates to:
  /// **'Galeri'**
  String get attachmentGallery;

  /// Attachment source.
  ///
  /// In tr, this message translates to:
  /// **'Dosya seç'**
  String get attachmentFile;

  /// Shown when attaching a file failed.
  ///
  /// In tr, this message translates to:
  /// **'Ek eklenemedi'**
  String get attachmentAddFailed;

  /// Shown after an attachment was deleted; has an undo action.
  ///
  /// In tr, this message translates to:
  /// **'Ek silindi'**
  String get attachmentDeleted;

  /// Button in the attachment viewer.
  ///
  /// In tr, this message translates to:
  /// **'Başka uygulamada aç'**
  String get attachmentOpenExternal;

  /// Shown when no app can open the file.
  ///
  /// In tr, this message translates to:
  /// **'Bu dosyayı açabilecek bir uygulama yok'**
  String get attachmentOpenFailed;

  /// Button in the attachment viewer.
  ///
  /// In tr, this message translates to:
  /// **'Eki sil'**
  String get attachmentDelete;

  /// Viewer text when the file is gone from the device.
  ///
  /// In tr, this message translates to:
  /// **'Dosya bulunamadı'**
  String get attachmentMissingTitle;

  /// Viewer hint when the file is gone.
  ///
  /// In tr, this message translates to:
  /// **'Dosya cihazda yok. Yeniden ekleyebilirsin.'**
  String get attachmentMissingHint;

  /// Button that replaces a lost file.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden ekle'**
  String get attachmentReattach;

  /// Accessibility label of one attachment tile.
  ///
  /// In tr, this message translates to:
  /// **'Ek: {name}'**
  String attachmentTileLabel(String name);

  /// Title of the attachment viewer page.
  ///
  /// In tr, this message translates to:
  /// **'Ek'**
  String get attachmentViewerTitle;

  /// Viewer text when the attachment does not exist.
  ///
  /// In tr, this message translates to:
  /// **'Bu ek bulunamadı'**
  String get attachmentNotFound;

  /// Shown when a link could not be opened and was copied instead.
  ///
  /// In tr, this message translates to:
  /// **'Tarayıcı bulunamadı, bağlantı kopyalandı'**
  String get linkCopiedNoBrowser;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Öncelik sistemi'**
  String get settingTasksPrioritySystemTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Önceliğin nasıl gösterileceği'**
  String get settingTasksPrioritySystemDescription;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'3 seviye'**
  String get settingTasksPrioritySystemOptionThree;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'4 seviye'**
  String get settingTasksPrioritySystemOptionFour;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'Eisenhower'**
  String get settingTasksPrioritySystemOptionEisenhower;

  /// Accessibility label of the project page menu button.
  ///
  /// In tr, this message translates to:
  /// **'Proje menüsü'**
  String get projectMenu;

  /// Menu entry.
  ///
  /// In tr, this message translates to:
  /// **'Projeyi düzenle'**
  String get projectMenuEdit;

  /// Menu entry that turns on the task edit mode.
  ///
  /// In tr, this message translates to:
  /// **'Görevleri düzenle'**
  String get projectMenuEditTasks;

  /// Progress of a project: finished and total tasks.
  ///
  /// In tr, this message translates to:
  /// **'{done}/{total} görev'**
  String projectFlowFacts(int done, int total);

  /// Progress of a project with the time that is left.
  ///
  /// In tr, this message translates to:
  /// **'{done}/{total} görev · {remaining} kalan'**
  String projectFlowFactsLeft(int done, int total, String remaining);

  /// Number of later steps that are not shown.
  ///
  /// In tr, this message translates to:
  /// **'+{count} daha'**
  String flowMoreCount(int count);

  /// Group of tasks put on hold.
  ///
  /// In tr, this message translates to:
  /// **'Beklemede'**
  String get flowWaitingTitle;

  /// Folded row of finished tasks.
  ///
  /// In tr, this message translates to:
  /// **'{count} tamamlandı'**
  String flowCompletedCount(int count);

  /// Empty project.
  ///
  /// In tr, this message translates to:
  /// **'Henüz görev yok'**
  String get taskListEmpty;

  /// Label of the add-task field.
  ///
  /// In tr, this message translates to:
  /// **'Yeni görev'**
  String get taskAddLabel;

  /// Hint of the add-task field.
  ///
  /// In tr, this message translates to:
  /// **'Görev adı yaz, Enter\'a bas'**
  String get taskAddHint;

  /// Button that adds the typed task.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get taskAddAction;

  /// Undo bar message.
  ///
  /// In tr, this message translates to:
  /// **'Görev tamamlandı'**
  String get taskCompleted;

  /// Undo bar message.
  ///
  /// In tr, this message translates to:
  /// **'Görev atlandı'**
  String get taskSkipped;

  /// Undo bar message.
  ///
  /// In tr, this message translates to:
  /// **'Ertelendi: {date}'**
  String taskPostponed(String date);

  /// Undo bar message.
  ///
  /// In tr, this message translates to:
  /// **'Görev silindi'**
  String get taskDeleted;

  /// Undo bar message.
  ///
  /// In tr, this message translates to:
  /// **'{count} görev silindi'**
  String tasksDeleted(int count);

  /// Message of the placeholder start button.
  ///
  /// In tr, this message translates to:
  /// **'Zamanlayıcı yakında bağlanacak'**
  String get taskStartSoon;

  /// Task action.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntıyı aç'**
  String get taskActionOpen;

  /// Task action.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get taskActionSkip;

  /// Task action.
  ///
  /// In tr, this message translates to:
  /// **'Beklemeye al'**
  String get taskActionWait;

  /// Task action.
  ///
  /// In tr, this message translates to:
  /// **'Devam ettir'**
  String get taskActionResume;

  /// Task action.
  ///
  /// In tr, this message translates to:
  /// **'Ertele…'**
  String get taskActionPostpone;

  /// Task action.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get taskActionDelete;

  /// Swipe action label.
  ///
  /// In tr, this message translates to:
  /// **'Tamamla'**
  String get actionComplete;

  /// Swipe action label.
  ///
  /// In tr, this message translates to:
  /// **'Ertele'**
  String get actionPostpone;

  /// Postpone sheet title.
  ///
  /// In tr, this message translates to:
  /// **'Ne zamana ertelensin?'**
  String get postponeTitle;

  /// Postpone choice.
  ///
  /// In tr, this message translates to:
  /// **'Yarın'**
  String get postponeTomorrow;

  /// Postpone choice.
  ///
  /// In tr, this message translates to:
  /// **'Hafta sonu'**
  String get postponeWeekend;

  /// Postpone choice.
  ///
  /// In tr, this message translates to:
  /// **'Haftaya (Pazartesi)'**
  String get postponeNextWeek;

  /// Postpone choice.
  ///
  /// In tr, this message translates to:
  /// **'Tarih seç…'**
  String get postponePick;

  /// Duration sheet title.
  ///
  /// In tr, this message translates to:
  /// **'Süre'**
  String get durationSheetTitle;

  /// Button in the duration sheet.
  ///
  /// In tr, this message translates to:
  /// **'Süreyi kaldır'**
  String get durationClear;

  /// Shown for a task without its own duration.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılan ({minutes} dk)'**
  String durationDefault(int minutes);

  /// Button that leaves the edit mode.
  ///
  /// In tr, this message translates to:
  /// **'Bitti'**
  String get editDone;

  /// Number of selected tasks in the edit mode.
  ///
  /// In tr, this message translates to:
  /// **'{count} seçili'**
  String editSelectedCount(int count);

  /// Bulk action in the edit mode.
  ///
  /// In tr, this message translates to:
  /// **'Süre'**
  String get editDuration;

  /// Bulk action in the edit mode.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get editDelete;

  /// Shown when the task was deleted.
  ///
  /// In tr, this message translates to:
  /// **'Bu görev artık yok'**
  String get taskNotFound;

  /// Title of the task page.
  ///
  /// In tr, this message translates to:
  /// **'Görev'**
  String get taskDetailTitle;

  /// Accessibility label of the task page menu button.
  ///
  /// In tr, this message translates to:
  /// **'Görev menüsü'**
  String get taskMenu;

  /// Accessibility label of the check on the task page.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı olarak işaretle'**
  String get taskToggleDone;

  /// Label of the task title field.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get taskTitleLabel;

  /// Error under the task title.
  ///
  /// In tr, this message translates to:
  /// **'Başlık boş olamaz'**
  String get taskTitleRequired;

  /// Switch for repeatable pool items.
  ///
  /// In tr, this message translates to:
  /// **'Yapılınca havuzun sonuna git'**
  String get taskRepeatable;

  /// Caption of the row of field chips.
  ///
  /// In tr, this message translates to:
  /// **'Alan ekle'**
  String get addFieldTitle;

  /// Task field.
  ///
  /// In tr, this message translates to:
  /// **'Süre'**
  String get fieldDuration;

  /// Task field.
  ///
  /// In tr, this message translates to:
  /// **'Not'**
  String get fieldNotes;

  /// Task field.
  ///
  /// In tr, this message translates to:
  /// **'Alt adımlar'**
  String get fieldChecklist;

  /// Task field.
  ///
  /// In tr, this message translates to:
  /// **'Öncelik'**
  String get fieldPriority;

  /// Task field.
  ///
  /// In tr, this message translates to:
  /// **'Son tarih'**
  String get fieldDeadline;

  /// Task field.
  ///
  /// In tr, this message translates to:
  /// **'Planlanan gün'**
  String get fieldPlanned;

  /// Task field.
  ///
  /// In tr, this message translates to:
  /// **'Etiket'**
  String get fieldTags;

  /// Task field.
  ///
  /// In tr, this message translates to:
  /// **'Enerji'**
  String get fieldEnergy;

  /// Task field.
  ///
  /// In tr, this message translates to:
  /// **'Bağlam'**
  String get fieldContext;

  /// Task field.
  ///
  /// In tr, this message translates to:
  /// **'Renk / emoji'**
  String get fieldAppearance;

  /// Task field.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı'**
  String get fieldUrl;

  /// Task field.
  ///
  /// In tr, this message translates to:
  /// **'Cihazlar'**
  String get fieldDevices;

  /// Label of the emoji field.
  ///
  /// In tr, this message translates to:
  /// **'Emoji'**
  String get fieldEmoji;

  /// Accessibility label of the clear button of a field card.
  ///
  /// In tr, this message translates to:
  /// **'{field} alanını kaldır'**
  String fieldClear(String field);

  /// Label of the notes field.
  ///
  /// In tr, this message translates to:
  /// **'Not yaz…'**
  String get notesHint;

  /// Label of the link field.
  ///
  /// In tr, this message translates to:
  /// **'https://…'**
  String get urlHint;

  /// Message after tapping a link.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı kopyalandı'**
  String get linkCopied;

  /// Label of the add sub-step field.
  ///
  /// In tr, this message translates to:
  /// **'Alt adım ekle'**
  String get checklistAddHint;

  /// Accessibility label.
  ///
  /// In tr, this message translates to:
  /// **'Alt adımı sil'**
  String get checklistDeleteStep;

  /// Label of the add tag field.
  ///
  /// In tr, this message translates to:
  /// **'Etiket ekle'**
  String get tagsAddHint;

  /// Eisenhower quadrant.
  ///
  /// In tr, this message translates to:
  /// **'Acil + önemli'**
  String get priorityUrgentImportant;

  /// Eisenhower quadrant.
  ///
  /// In tr, this message translates to:
  /// **'Önemli, acil değil'**
  String get priorityImportantOnly;

  /// Eisenhower quadrant.
  ///
  /// In tr, this message translates to:
  /// **'Acil, önemli değil'**
  String get priorityUrgentOnly;

  /// Eisenhower quadrant.
  ///
  /// In tr, this message translates to:
  /// **'İkisi de değil'**
  String get priorityNeither;

  /// Energy level.
  ///
  /// In tr, this message translates to:
  /// **'Düşük'**
  String get energyLow;

  /// Energy level.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get energyMedium;

  /// Energy level.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek'**
  String get energyHigh;

  /// Context.
  ///
  /// In tr, this message translates to:
  /// **'Telefon'**
  String get contextPhone;

  /// Context.
  ///
  /// In tr, this message translates to:
  /// **'Bilgisayar'**
  String get contextComputer;

  /// Context.
  ///
  /// In tr, this message translates to:
  /// **'Ev'**
  String get contextHome;

  /// Context.
  ///
  /// In tr, this message translates to:
  /// **'Dışarı'**
  String get contextOutside;

  /// Device.
  ///
  /// In tr, this message translates to:
  /// **'Telefon'**
  String get devicePhone;

  /// Device.
  ///
  /// In tr, this message translates to:
  /// **'Tablet'**
  String get deviceTablet;

  /// Device.
  ///
  /// In tr, this message translates to:
  /// **'Masaüstü'**
  String get deviceDesktop;

  /// Device.
  ///
  /// In tr, this message translates to:
  /// **'Web'**
  String get deviceWeb;

  /// Switch.
  ///
  /// In tr, this message translates to:
  /// **'Sadece bu cihaz'**
  String get deviceLocalOnly;

  /// Explanation under the switch.
  ///
  /// In tr, this message translates to:
  /// **'Senkron edilmez; yalnız bu cihazda kalır'**
  String get deviceLocalOnlyHint;

  /// Name of the Inbox view (tasks without a project).
  ///
  /// In tr, this message translates to:
  /// **'Inbox'**
  String get inboxTitle;

  /// Inbox switch chip with the number of open tasks.
  ///
  /// In tr, this message translates to:
  /// **'Inbox · {count}'**
  String inboxChip(int count);

  /// Empty Inbox title.
  ///
  /// In tr, this message translates to:
  /// **'Inbox boş'**
  String get inboxEmptyTitle;

  /// Empty Inbox hint.
  ///
  /// In tr, this message translates to:
  /// **'Aklına gelen işi + ile ekle; sonra bir projeye taşırsın.'**
  String get inboxEmptyMessage;

  /// Action: move an Inbox task into a project.
  ///
  /// In tr, this message translates to:
  /// **'Projeye taşı'**
  String get inboxMove;

  /// Title of the project picker for moving tasks.
  ///
  /// In tr, this message translates to:
  /// **'Hangi projeye?'**
  String get inboxMoveTitle;

  /// Shown in the picker when no project exists.
  ///
  /// In tr, this message translates to:
  /// **'Önce bir proje oluştur.'**
  String get inboxMoveEmpty;

  /// Undo bar after moving a task.
  ///
  /// In tr, this message translates to:
  /// **'{project} projesine taşındı'**
  String inboxMoved(String project);

  /// Button in the Inbox: paste many tasks at once.
  ///
  /// In tr, this message translates to:
  /// **'Toplu ekle'**
  String get inboxBulkAdd;

  /// Label of the quick-add title field.
  ///
  /// In tr, this message translates to:
  /// **'Ne yapılacak?'**
  String get quickAddFieldLabel;

  /// Hint of the quick-add title field.
  ///
  /// In tr, this message translates to:
  /// **'Görev adı yaz'**
  String get quickAddFieldHint;

  /// Error when the quick-add title is empty.
  ///
  /// In tr, this message translates to:
  /// **'Bir ad yaz'**
  String get quickAddNameRequired;

  /// Quick-add chip: duration.
  ///
  /// In tr, this message translates to:
  /// **'Süre'**
  String get quickAddDuration;

  /// Quick-add chip: target project.
  ///
  /// In tr, this message translates to:
  /// **'Proje'**
  String get quickAddProject;

  /// Quick-add chip: planned day.
  ///
  /// In tr, this message translates to:
  /// **'Tarih'**
  String get quickAddDate;

  /// Quick-add chip: priority.
  ///
  /// In tr, this message translates to:
  /// **'Öncelik'**
  String get quickAddPriority;

  /// Quick-add chip: add the task and open its page.
  ///
  /// In tr, this message translates to:
  /// **'Daha fazla'**
  String get quickAddMore;

  /// Quick-add switch to the bulk paste page.
  ///
  /// In tr, this message translates to:
  /// **'Toplu'**
  String get quickAddBulk;

  /// Quick-add confirm button.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get quickAddAction;

  /// Title of the quick-add project picker.
  ///
  /// In tr, this message translates to:
  /// **'Nereye eklensin?'**
  String get quickAddProjectTitle;

  /// Title of the quick-add day picker.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman?'**
  String get quickAddDateTitle;

  /// Quick-add day choice.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get quickAddDateToday;

  /// Title of the quick-add priority picker.
  ///
  /// In tr, this message translates to:
  /// **'Öncelik'**
  String get quickAddPriorityTitle;

  /// Quick-add priority choice: none.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get quickAddPriorityNone;

  /// Undo bar after a quick add to the Inbox.
  ///
  /// In tr, this message translates to:
  /// **'Inbox\'a eklendi'**
  String get quickAddAddedInbox;

  /// Undo bar after a quick add to a project.
  ///
  /// In tr, this message translates to:
  /// **'{project} projesine eklendi'**
  String quickAddAddedTo(String project);

  /// Title of the bulk import page.
  ///
  /// In tr, this message translates to:
  /// **'Toplu ekle'**
  String get importTitle;

  /// Label of the big paste field.
  ///
  /// In tr, this message translates to:
  /// **'Planı yapıştır'**
  String get importPasteLabel;

  /// Example shown in the empty paste field.
  ///
  /// In tr, this message translates to:
  /// **'# Proje adı\n- Görev [25dk]\n  - Alt adım'**
  String get importPasteHint;

  /// Button: paste the clipboard into the field.
  ///
  /// In tr, this message translates to:
  /// **'Panodan yapıştır'**
  String get importPasteFromClipboard;

  /// Button: copy the prompt that explains the format.
  ///
  /// In tr, this message translates to:
  /// **'AI için istem kopyala'**
  String get importCopyPrompt;

  /// Confirmation after copying the prompt.
  ///
  /// In tr, this message translates to:
  /// **'İstem kopyalandı'**
  String get importPromptCopied;

  /// The prompt a person gives to an AI helper; explains the plan format (ENGINES 13).
  ///
  /// In tr, this message translates to:
  /// **'Aşağıda anlatacağım işi, görev planlayıcıma yapıştırabileceğim bir liste olarak yaz. Yalnızca listeyi ver; açıklama, başlık veya kod bloğu ekleme.\n\nBiçim kuralları:\n- Her satır bir öğedir. Girinti 2 boşluktur.\n- Proje için satırın başına # koy: # Proje adı\n- Vakit kalırsa yapılacak maddelerin listesi (havuz) için başlığın sonuna [havuz] ekle: # Hobiler [havuz]\n- Görev: - Görev başlığı\n- Alt adım: görevin altına 2 boşluk girintili - Alt adım\n- Not: görevin altına 2 boşluk girintili > Not metni\n\nGörev başlığının sonuna, gerekiyorsa köşeli parantezli etiketler ekleyebilirsin:\n- Süre: [25dk] veya [1sa30dk]\n- Öncelik: [!yüksek], [!orta] veya [!düşük]\n- Miktar: [10 sayfa], [3 bölüm] gibi sayı ve birim\n- Son gün: [son:2026-12-20] (yıl-ay-gün)\n- Enerji: [enerji:düşük], [enerji:orta] veya [enerji:yüksek]\n- Bağlam: [bağlam:telefon], [bağlam:bilgisayar], [bağlam:ev] veya [bağlam:dışarı]\n- Tekrar eden havuz maddesi: [tekrar]\n\nHer göreve gerçekçi bir süre tahmini yaz. Görevleri yapılacakları sıraya diz. Alt adımları yalnızca gerçekten gerekliyse ekle.\n\nÖrnek:\n# Tez\n- Kaynakları tara [2sa] [!yüksek]\n  - Makaleleri indir\n  - Özet çıkar\n  > Önce son beş yıla bak\n- Giriş bölümünü yaz [10 sayfa] [son:2026-12-20]\n\nPlanlanacak iş:'**
  String get importPrompt;

  /// Caption of the import target chips.
  ///
  /// In tr, this message translates to:
  /// **'Nereye eklensin?'**
  String get importTargetLabel;

  /// Import target: each heading becomes a project.
  ///
  /// In tr, this message translates to:
  /// **'Metne göre'**
  String get importTargetHeadings;

  /// Import target: the Inbox.
  ///
  /// In tr, this message translates to:
  /// **'Inbox'**
  String get importTargetInbox;

  /// Heading of the import preview.
  ///
  /// In tr, this message translates to:
  /// **'Önizleme'**
  String get importPreviewTitle;

  /// Preview when nothing was parsed.
  ///
  /// In tr, this message translates to:
  /// **'Yapıştırdığın metinde henüz görev yok.'**
  String get importPreviewEmpty;

  /// Preview totals.
  ///
  /// In tr, this message translates to:
  /// **'{projects} proje · {tasks} görev · {steps} alt adım'**
  String importSummary(int projects, int tasks, int steps);

  /// Preview group name for tasks without a heading.
  ///
  /// In tr, this message translates to:
  /// **'Inbox'**
  String get importGroupInbox;

  /// Preview badge of a pool project.
  ///
  /// In tr, this message translates to:
  /// **'Havuz'**
  String get importGroupPool;

  /// Preview note when a fixed target is chosen.
  ///
  /// In tr, this message translates to:
  /// **'Başlıklar kullanılmaz; her şey seçtiğin yere eklenir.'**
  String get importHeadingsIgnored;

  /// Preview chip with the number of sub-steps.
  ///
  /// In tr, this message translates to:
  /// **'{count} alt adım'**
  String importStepCount(int count);

  /// Heading of the import warnings.
  ///
  /// In tr, this message translates to:
  /// **'Dikkat'**
  String get importWarningsTitle;

  /// Import warning.
  ///
  /// In tr, this message translates to:
  /// **'Satır {line}: {text} geçerli bir tarih değil, metinde kaldı.'**
  String importWarnBadDate(int line, String text);

  /// Import warning.
  ///
  /// In tr, this message translates to:
  /// **'Satır {line}: {text} geçerli bir süre değil, metinde kaldı.'**
  String importWarnBadDuration(int line, String text);

  /// Import warning.
  ///
  /// In tr, this message translates to:
  /// **'Satır {line}: {text} tanınmadı, metinde kaldı.'**
  String importWarnUnknownValue(int line, String text);

  /// Import warning.
  ///
  /// In tr, this message translates to:
  /// **'Satır {line}: {text} ikinci kez yazılmış, metinde kaldı.'**
  String importWarnDuplicateTag(int line, String text);

  /// Import warning.
  ///
  /// In tr, this message translates to:
  /// **'Satır {line}: başlığı olmayan öğe atlandı.'**
  String importWarnEmptyTitle(int line);

  /// Import warning.
  ///
  /// In tr, this message translates to:
  /// **'Satır {line}: bir göreve bağlanamayan not atlandı: {text}'**
  String importWarnOrphanNote(int line, String text);

  /// Import warning.
  ///
  /// In tr, this message translates to:
  /// **'Satır {line}: adı olmayan başlık atlandı.'**
  String importWarnEmptyHeading(int line);

  /// Import confirm button.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get importConfirm;

  /// Undo bar after an import.
  ///
  /// In tr, this message translates to:
  /// **'{tasks} görev eklendi'**
  String importDone(int tasks);

  /// Project menu: paste many tasks into this project.
  ///
  /// In tr, this message translates to:
  /// **'Toplu ekle'**
  String get projectMenuBulkAdd;

  /// Button that starts a new routine.
  ///
  /// In tr, this message translates to:
  /// **'Yeni rutin'**
  String get routinesNew;

  /// Label of the routine name field.
  ///
  /// In tr, this message translates to:
  /// **'Ad'**
  String get routineNameLabel;

  /// Hint of the routine name field.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Sabah rutini'**
  String get routineNameHint;

  /// Error when the routine name is empty.
  ///
  /// In tr, this message translates to:
  /// **'Ad boş olamaz'**
  String get routineNameRequired;

  /// Label of the routine kind choice.
  ///
  /// In tr, this message translates to:
  /// **'Tür'**
  String get routineKindLabel;

  /// Routine kind: one repeating job.
  ///
  /// In tr, this message translates to:
  /// **'Tekil iş'**
  String get routineKindSingle;

  /// Routine kind: steps one after the other.
  ///
  /// In tr, this message translates to:
  /// **'Zincir'**
  String get routineKindChain;

  /// Routine kind: a check item.
  ///
  /// In tr, this message translates to:
  /// **'Kontrol'**
  String get routineKindCheck;

  /// Routine kind: a workout.
  ///
  /// In tr, this message translates to:
  /// **'Spor'**
  String get routineKindWorkout;

  /// Explains the single routine kind.
  ///
  /// In tr, this message translates to:
  /// **'Her tekrarda tek bir iş'**
  String get routineKindHintSingle;

  /// Explains the chain routine kind.
  ///
  /// In tr, this message translates to:
  /// **'Adım adım yapılan iş'**
  String get routineKindHintChain;

  /// Explains the check routine kind.
  ///
  /// In tr, this message translates to:
  /// **'«Yaptım» ya da «Gerek yok» demekle kapanan madde'**
  String get routineKindHintCheck;

  /// Explains the workout routine kind.
  ///
  /// In tr, this message translates to:
  /// **'Hareketler ve setlerle spor programı'**
  String get routineKindHintWorkout;

  /// Button that creates the routine.
  ///
  /// In tr, this message translates to:
  /// **'Oluştur'**
  String get routineCreate;

  /// Title of the edit-routine screen.
  ///
  /// In tr, this message translates to:
  /// **'Rutini düzenle'**
  String get routineEditTitle;

  /// Shown when the routine does not exist.
  ///
  /// In tr, this message translates to:
  /// **'Rutin bulunamadı'**
  String get routineNotFound;

  /// Label of the emoji field.
  ///
  /// In tr, this message translates to:
  /// **'Emoji'**
  String get routineEmojiLabel;

  /// Label of the colour choice.
  ///
  /// In tr, this message translates to:
  /// **'Renk'**
  String get routineColorLabel;

  /// Accessibility label of a colour swatch.
  ///
  /// In tr, this message translates to:
  /// **'{number}. renk'**
  String routineColorOption(int number);

  /// Label of the notes field.
  ///
  /// In tr, this message translates to:
  /// **'Not'**
  String get routineNotesLabel;

  /// Section title: repeat rule and dates.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar'**
  String get routineRepeatTitle;

  /// Label of the repeat rule choice.
  ///
  /// In tr, this message translates to:
  /// **'Kural'**
  String get routineRuleLabel;

  /// Repeat rule: every day.
  ///
  /// In tr, this message translates to:
  /// **'Her gün'**
  String get ruleDaily;

  /// Repeat rule: Monday to Friday.
  ///
  /// In tr, this message translates to:
  /// **'Hafta içi'**
  String get ruleWeekdays;

  /// Repeat rule: Saturday and Sunday.
  ///
  /// In tr, this message translates to:
  /// **'Hafta sonu'**
  String get ruleWeekends;

  /// Repeat rule: chosen weekdays.
  ///
  /// In tr, this message translates to:
  /// **'Belirli günler'**
  String get ruleWeekly;

  /// Repeat rule: every N days.
  ///
  /// In tr, this message translates to:
  /// **'N günde bir'**
  String get ruleEveryNDays;

  /// Repeat rule: a day of the month.
  ///
  /// In tr, this message translates to:
  /// **'Ayın günü'**
  String get ruleMonthlyDay;

  /// Repeat rule: N times a week.
  ///
  /// In tr, this message translates to:
  /// **'Haftada N kez'**
  String get ruleTimesPerWeek;

  /// Label of the weekday toggles.
  ///
  /// In tr, this message translates to:
  /// **'Günler'**
  String get ruleDaysLabel;

  /// Label of the every-N-days field.
  ///
  /// In tr, this message translates to:
  /// **'Kaç günde bir?'**
  String get ruleEveryNLabel;

  /// Label of the day-of-month field.
  ///
  /// In tr, this message translates to:
  /// **'Ayın kaçı? (kısa aylarda ayın son günü)'**
  String get ruleMonthDayLabel;

  /// Label of the times-per-week field.
  ///
  /// In tr, this message translates to:
  /// **'Haftada kaç kez?'**
  String get ruleCountLabel;

  /// Error for a bad rule number.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir sayı yaz'**
  String get ruleNumberInvalid;

  /// Error when no weekday is chosen.
  ///
  /// In tr, this message translates to:
  /// **'En az bir gün seç'**
  String get ruleWeeklyNeedsDay;

  /// Short rule summary.
  ///
  /// In tr, this message translates to:
  /// **'{n} günde bir'**
  String ruleSummaryEveryNDays(int n);

  /// Short rule summary.
  ///
  /// In tr, this message translates to:
  /// **'Her ayın {day}. günü'**
  String ruleSummaryMonthlyDay(int day);

  /// Short rule summary.
  ///
  /// In tr, this message translates to:
  /// **'Her ayın son günü'**
  String get ruleSummaryMonthlyLast;

  /// Short rule summary.
  ///
  /// In tr, this message translates to:
  /// **'Haftada {count} kez'**
  String ruleSummaryTimesPerWeek(int count);

  /// Label of the start date.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç'**
  String get routineStartLabel;

  /// Label of the end date.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş'**
  String get routineEndLabel;

  /// Shown when a routine has no end date.
  ///
  /// In tr, this message translates to:
  /// **'Süresiz'**
  String get routineEndNone;

  /// Label of the time-of-day choice.
  ///
  /// In tr, this message translates to:
  /// **'Zaman'**
  String get routineTimeLabel;

  /// Time mode: no fixed time.
  ///
  /// In tr, this message translates to:
  /// **'Gün içinde'**
  String get timeModeNone;

  /// Time mode: a part of the day.
  ///
  /// In tr, this message translates to:
  /// **'Gün dilimi'**
  String get timeModeDayPart;

  /// Time mode: an exact time.
  ///
  /// In tr, this message translates to:
  /// **'Kesin saat'**
  String get timeModeExact;

  /// Part of the day.
  ///
  /// In tr, this message translates to:
  /// **'Sabah'**
  String get dayPartMorning;

  /// Part of the day.
  ///
  /// In tr, this message translates to:
  /// **'Öğle'**
  String get dayPartNoon;

  /// Part of the day.
  ///
  /// In tr, this message translates to:
  /// **'Akşam'**
  String get dayPartEvening;

  /// Part of the day.
  ///
  /// In tr, this message translates to:
  /// **'Gece'**
  String get dayPartNight;

  /// Label of the exact time field.
  ///
  /// In tr, this message translates to:
  /// **'Saat (SS:DD)'**
  String get routineExactTimeLabel;

  /// Error for a bad exact time.
  ///
  /// In tr, this message translates to:
  /// **'Saati 07:30 gibi yaz'**
  String get routineExactTimeInvalid;

  /// Label of the estimate field.
  ///
  /// In tr, this message translates to:
  /// **'Süre (dk)'**
  String get routineEstimateLabel;

  /// Error for a bad estimate.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir süre yaz'**
  String get routineEstimateInvalid;

  /// Shown instead of the estimate for chains and workouts.
  ///
  /// In tr, this message translates to:
  /// **'Süre adımlardan hesaplanır'**
  String get routineEstimateFromSteps;

  /// Label of the priority choice.
  ///
  /// In tr, this message translates to:
  /// **'Öncelik'**
  String get routinePriorityLabel;

  /// No priority.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get routinePriorityNone;

  /// Label of the project link.
  ///
  /// In tr, this message translates to:
  /// **'Proje (tekrarlı proje işi)'**
  String get routineProjectLabel;

  /// Shown when no project is linked.
  ///
  /// In tr, this message translates to:
  /// **'Proje yok'**
  String get routineProjectNone;

  /// Section title: switches.
  ///
  /// In tr, this message translates to:
  /// **'Davranış'**
  String get routineBehaviourTitle;

  /// Label of the chain advance choice.
  ///
  /// In tr, this message translates to:
  /// **'Adım geçişi'**
  String get routineAdvanceLabel;

  /// Chain advance: manual.
  ///
  /// In tr, this message translates to:
  /// **'Ben tamam deyince'**
  String get routineAdvanceManual;

  /// Chain advance: automatic.
  ///
  /// In tr, this message translates to:
  /// **'Süre bitince otomatik'**
  String get routineAdvanceAuto;

  /// Switch label.
  ///
  /// In tr, this message translates to:
  /// **'Yapılmazsa ertesi güne devret'**
  String get routineCarryOver;

  /// Switch label.
  ///
  /// In tr, this message translates to:
  /// **'Kilitli günde de devam et'**
  String get routineContinueOnLocked;

  /// Switch label.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıçta hatırlat'**
  String get routineRemind;

  /// Switch label.
  ///
  /// In tr, this message translates to:
  /// **'Etkin'**
  String get routineActive;

  /// Section title of the steps.
  ///
  /// In tr, this message translates to:
  /// **'Adımlar'**
  String get routineStepsTitle;

  /// Button that adds a step.
  ///
  /// In tr, this message translates to:
  /// **'Adım ekle'**
  String get routineStepAdd;

  /// Shown when a chain has no steps.
  ///
  /// In tr, this message translates to:
  /// **'Henüz adım yok'**
  String get routineStepsEmpty;

  /// Label of the step name field.
  ///
  /// In tr, this message translates to:
  /// **'Adım adı'**
  String get routineStepTitleLabel;

  /// Label of the step duration field.
  ///
  /// In tr, this message translates to:
  /// **'Süre (dk)'**
  String get routineStepDurationLabel;

  /// Label of the sets field.
  ///
  /// In tr, this message translates to:
  /// **'Set'**
  String get routineStepSetsLabel;

  /// Label of the reps field.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar'**
  String get routineStepRepsLabel;

  /// Label of the weight field.
  ///
  /// In tr, this message translates to:
  /// **'Ağırlık (kg)'**
  String get routineStepWeightLabel;

  /// Label of the rest field.
  ///
  /// In tr, this message translates to:
  /// **'Dinlenme (sn)'**
  String get routineStepRestLabel;

  /// Label of the step weekday toggles.
  ///
  /// In tr, this message translates to:
  /// **'Günler'**
  String get routineStepDaysLabel;

  /// Error for a bad step number.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir sayı yaz'**
  String get routineStepNumberInvalid;

  /// Saves a step.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get routineStepSave;

  /// Deletes a step.
  ///
  /// In tr, this message translates to:
  /// **'Adımı sil'**
  String get routineStepDelete;

  /// Accessibility label of the move-up button.
  ///
  /// In tr, this message translates to:
  /// **'Yukarı taşı'**
  String get routineStepMoveUp;

  /// Accessibility label of the move-down button.
  ///
  /// In tr, this message translates to:
  /// **'Aşağı taşı'**
  String get routineStepMoveDown;

  /// Title of the step sheet.
  ///
  /// In tr, this message translates to:
  /// **'Adımı düzenle'**
  String get routineStepEdit;

  /// Saves the routine.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get routineSave;

  /// Deletes the routine.
  ///
  /// In tr, this message translates to:
  /// **'Rutini sil'**
  String get routineDelete;

  /// Title of the delete confirmation.
  ///
  /// In tr, this message translates to:
  /// **'Rutin silinsin mi?'**
  String get routineDeleteConfirmTitle;

  /// Body of the delete confirmation.
  ///
  /// In tr, this message translates to:
  /// **'Çöp kutusuna gider; geri alabilirsin.'**
  String get routineDeleteConfirmMessage;

  /// Undo bar after deleting a routine.
  ///
  /// In tr, this message translates to:
  /// **'Rutin silindi'**
  String get routineDeleted;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Seri affediciliği'**
  String get settingRoutinesAllowedMissesTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Haftada bu kadar kaçırılan gün seriyi bozmaz'**
  String get settingRoutinesAllowedMissesDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılan zincir geçişi'**
  String get settingRoutinesDefaultAdvanceTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Yeni zincir rutinlerin adım geçişi'**
  String get settingRoutinesDefaultAdvanceDescription;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'Ben tamam deyince'**
  String get settingRoutinesDefaultAdvanceOptionManual;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'Süre bitince otomatik'**
  String get settingRoutinesDefaultAdvanceOptionAuto;

  /// Saves the routine as a template.
  ///
  /// In tr, this message translates to:
  /// **'Şablon olarak kaydet'**
  String get routineSaveTemplate;

  /// Undo bar after saving a template.
  ///
  /// In tr, this message translates to:
  /// **'Şablon kaydedildi'**
  String get routineTemplateSaved;

  /// Seconds, e.g. 30 sn.
  ///
  /// In tr, this message translates to:
  /// **'{seconds} sn'**
  String durationSeconds(int seconds);

  /// Label of the Rutinler view switch in the Projeler tab.
  ///
  /// In tr, this message translates to:
  /// **'Rutinler'**
  String get tabRoutines;

  /// Title of the empty routines list.
  ///
  /// In tr, this message translates to:
  /// **'Henüz rutin yok'**
  String get routinesEmptyTitle;

  /// Message of the empty routines list.
  ///
  /// In tr, this message translates to:
  /// **'Her gün önüne gelmesini istediklerini buraya ekle.'**
  String get routinesEmptyMessage;

  /// Today's routine progress in the list header.
  ///
  /// In tr, this message translates to:
  /// **'Bugün {done}/{total}'**
  String routinesProgress(int done, int total);

  /// Routine kind filter: all kinds.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get routinesFilterAll;

  /// List section of routines without a time of day.
  ///
  /// In tr, this message translates to:
  /// **'Gün içinde'**
  String get routineSectionAnytime;

  /// List section of switched-off routines.
  ///
  /// In tr, this message translates to:
  /// **'Pasif'**
  String get routineSectionInactive;

  /// Status: due today.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get routineStatusDue;

  /// Status: carried over from an earlier day.
  ///
  /// In tr, this message translates to:
  /// **'Önceki günden'**
  String get routineStatusCarried;

  /// Status: done.
  ///
  /// In tr, this message translates to:
  /// **'Yapıldı'**
  String get routineStatusDone;

  /// Status: not needed.
  ///
  /// In tr, this message translates to:
  /// **'Gerek yok'**
  String get routineStatusNotNeeded;

  /// Status: skipped.
  ///
  /// In tr, this message translates to:
  /// **'Atlandı'**
  String get routineStatusSkipped;

  /// Status: missed.
  ///
  /// In tr, this message translates to:
  /// **'Kaçırıldı'**
  String get routineStatusMissed;

  /// Status: paused.
  ///
  /// In tr, this message translates to:
  /// **'Duraklatıldı'**
  String get routineStatusPaused;

  /// Status: switched off.
  ///
  /// In tr, this message translates to:
  /// **'Pasif'**
  String get routineStatusInactive;

  /// Status: the next day it is due.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki: {date}'**
  String routineStatusNext(String date);

  /// Status: no next day.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki gün yok'**
  String get routineStatusNone;

  /// Check item button: did it.
  ///
  /// In tr, this message translates to:
  /// **'Yaptım'**
  String get routineCheckDone;

  /// Check item button: not needed.
  ///
  /// In tr, this message translates to:
  /// **'Gerek yok'**
  String get routineCheckNotNeeded;

  /// Starts the routine executor.
  ///
  /// In tr, this message translates to:
  /// **'Başlat'**
  String get routineStartRun;

  /// Undo bar after marking a routine done.
  ///
  /// In tr, this message translates to:
  /// **'«{name}» yapıldı'**
  String routineMarkedDone(String name);

  /// Undo bar after marking a check item not needed.
  ///
  /// In tr, this message translates to:
  /// **'«{name}»: gerek yok'**
  String routineMarkedNotNeeded(String name);

  /// Undo bar after skipping a routine.
  ///
  /// In tr, this message translates to:
  /// **'«{name}» atlandı'**
  String routineMarkedSkipped(String name);

  /// Button that opens the pause sheet.
  ///
  /// In tr, this message translates to:
  /// **'Duraklat'**
  String get routinesPause;

  /// Button that opens the routine template list.
  ///
  /// In tr, this message translates to:
  /// **'Şablondan ekle'**
  String get routinesFromTemplate;

  /// Title of the pause sheet.
  ///
  /// In tr, this message translates to:
  /// **'Rutinleri duraklat'**
  String get routinePauseTitle;

  /// Label of the pause scope choice.
  ///
  /// In tr, this message translates to:
  /// **'Kapsam'**
  String get routinePauseScopeLabel;

  /// Pause scope: every routine.
  ///
  /// In tr, this message translates to:
  /// **'Tüm rutinler'**
  String get routinePauseScopeAll;

  /// Pause scope: one routine.
  ///
  /// In tr, this message translates to:
  /// **'Tek rutin'**
  String get routinePauseScopeOne;

  /// Label of the routine choice in the pause sheet.
  ///
  /// In tr, this message translates to:
  /// **'Rutin'**
  String get routinePauseRoutineLabel;

  /// Error when no routine is chosen to pause.
  ///
  /// In tr, this message translates to:
  /// **'Bir rutin seç'**
  String get routinePauseNeedRoutine;

  /// Label of the pause start date.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç'**
  String get routinePauseStart;

  /// Label of the pause end date.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş'**
  String get routinePauseEnd;

  /// Pause length preset.
  ///
  /// In tr, this message translates to:
  /// **'1 gün'**
  String get routinePausePreset1;

  /// Pause length preset.
  ///
  /// In tr, this message translates to:
  /// **'3 gün'**
  String get routinePausePreset3;

  /// Pause length preset.
  ///
  /// In tr, this message translates to:
  /// **'1 hafta'**
  String get routinePausePreset7;

  /// Label of the pause note.
  ///
  /// In tr, this message translates to:
  /// **'Not (isteğe bağlı)'**
  String get routinePauseNote;

  /// Confirms the pause.
  ///
  /// In tr, this message translates to:
  /// **'Duraklat'**
  String get routinePauseConfirm;

  /// Undo bar text after pausing routines.
  ///
  /// In tr, this message translates to:
  /// **'Rutinler duraklatıldı'**
  String get routinePauseDone;

  /// Error when the pause starts too long ago.
  ///
  /// In tr, this message translates to:
  /// **'En fazla 7 gün geriye gidebilirsin'**
  String get routinePauseTooFarBack;

  /// Error when the pause ends before it starts.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş, başlangıçtan önce olamaz'**
  String get routinePauseEndBeforeStart;

  /// Ends a pause.
  ///
  /// In tr, this message translates to:
  /// **'Bitir'**
  String get routinePauseEndAction;

  /// Dates of a pause.
  ///
  /// In tr, this message translates to:
  /// **'{start} – {end}'**
  String routinePauseSpan(String start, String end);

  /// Built-in routine template name.
  ///
  /// In tr, this message translates to:
  /// **'Sabah rutini'**
  String get tplMorningName;

  /// Built-in routine template steps, one per line.
  ///
  /// In tr, this message translates to:
  /// **'Yatağı topla\nYüzünü yıka\nBir bardak su iç\nDişlerini fırçala\nGünün planına bak'**
  String get tplMorningSteps;

  /// Built-in routine template name.
  ///
  /// In tr, this message translates to:
  /// **'Akşam rutini'**
  String get tplEveningName;

  /// Built-in routine template steps, one per line.
  ///
  /// In tr, this message translates to:
  /// **'Yarının planına bak\nÇantanı hazırla\nYüzünü yıka\nDişlerini fırçala\nTelefonu şarja tak'**
  String get tplEveningSteps;

  /// Built-in routine template name.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık temizlik'**
  String get tplCleaningName;

  /// Built-in routine template steps, one per line.
  ///
  /// In tr, this message translates to:
  /// **'Çöpleri topla\nToz al\nSüpür\nBanyoyu temizle\nÇamaşırları ayır'**
  String get tplCleaningSteps;

  /// Built-in routine template name.
  ///
  /// In tr, this message translates to:
  /// **'Çalışma bloğu'**
  String get tplFocusName;

  /// Built-in routine template steps, one per line.
  ///
  /// In tr, this message translates to:
  /// **'Masayı hazırla\nOdaklı çalışma\nMola\nOdaklı çalışma\nGün sonu notu'**
  String get tplFocusSteps;

  /// Built-in routine template name.
  ///
  /// In tr, this message translates to:
  /// **'Spor — tam vücut'**
  String get tplWorkoutName;

  /// Built-in routine template steps, one per line.
  ///
  /// In tr, this message translates to:
  /// **'Isınma\nSquat\nŞınav\nLunge\nPlank\nEsneme'**
  String get tplWorkoutSteps;

  /// Title of the routine template sheet.
  ///
  /// In tr, this message translates to:
  /// **'Şablondan ekle'**
  String get routineTemplatesTitle;

  /// Heading of the user's templates.
  ///
  /// In tr, this message translates to:
  /// **'Kendi şablonların'**
  String get routineTemplatesYours;

  /// Heading of the built-in templates.
  ///
  /// In tr, this message translates to:
  /// **'Hazır şablonlar'**
  String get routineTemplatesBuiltin;

  /// Deletes a saved template.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get routineTemplateDelete;

  /// Title of the template delete confirmation.
  ///
  /// In tr, this message translates to:
  /// **'Şablon silinsin mi?'**
  String get routineTemplateDeleteTitle;

  /// Number of steps of a template.
  ///
  /// In tr, this message translates to:
  /// **'{count} adım'**
  String routineTemplateSteps(int count);

  /// Streak badge for day streaks.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün seri'**
  String streakDays(int count);

  /// Streak badge for week streaks.
  ///
  /// In tr, this message translates to:
  /// **'{count} hafta seri'**
  String streakWeeks(int count);

  /// Step counter of the routine executor.
  ///
  /// In tr, this message translates to:
  /// **'{position}/{total}'**
  String runPosition(int position, int total);

  /// Executor: this step is done.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get runDone;

  /// Executor: skip this step.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get runSkip;

  /// Executor: change the length of this step.
  ///
  /// In tr, this message translates to:
  /// **'Süre değiştir'**
  String get runChangeDuration;

  /// Executor: add a one-off step.
  ///
  /// In tr, this message translates to:
  /// **'Adım ekle'**
  String get runAddStep;

  /// Executor: preview of the next step.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki: {title}'**
  String runNext(String title);

  /// Executor: this is the last step.
  ///
  /// In tr, this message translates to:
  /// **'Son adım'**
  String get runLastStep;

  /// Executor: marks a one-off step.
  ///
  /// In tr, this message translates to:
  /// **'Bu seferlik'**
  String get runExtraBadge;

  /// Executor: the step has no length.
  ///
  /// In tr, this message translates to:
  /// **'Süre sınırı yok'**
  String get runNoLimit;

  /// Executor: title when every step is closed.
  ///
  /// In tr, this message translates to:
  /// **'Rutin tamamlandı'**
  String get runFinishedTitle;

  /// Executor: message when every step is closed.
  ///
  /// In tr, this message translates to:
  /// **'«{name}» bitti.'**
  String runFinishedMessage(String name);

  /// Executor: nothing to do today.
  ///
  /// In tr, this message translates to:
  /// **'Bu rutinin bugün için adımı yok.'**
  String get runNoStepsToday;

  /// Executor: closes the screen.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get runClose;

  /// Title of the change-length sheet.
  ///
  /// In tr, this message translates to:
  /// **'Süreyi değiştir'**
  String get runDurationTitle;

  /// Label of the length field.
  ///
  /// In tr, this message translates to:
  /// **'Süre (dk)'**
  String get runDurationLabel;

  /// Error for a bad length.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir süre yaz'**
  String get runDurationInvalid;

  /// Saves the new length.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get runDurationSave;

  /// Title of the add-step sheet.
  ///
  /// In tr, this message translates to:
  /// **'Bu seferlik adım'**
  String get runExtraTitle;

  /// Label of the one-off step name.
  ///
  /// In tr, this message translates to:
  /// **'Adım adı'**
  String get runExtraNameLabel;

  /// Adds the one-off step.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get runExtraAdd;

  /// Section title of repeating jobs in a project.
  ///
  /// In tr, this message translates to:
  /// **'Tekrarlı işler'**
  String get projectRoutinesTitle;

  /// Adds a repeating job to a project.
  ///
  /// In tr, this message translates to:
  /// **'Tekrarlı iş ekle'**
  String get projectRoutinesAdd;

  /// Project menu: saves the project structure as a template.
  ///
  /// In tr, this message translates to:
  /// **'Şablon olarak kaydet'**
  String get projectMenuSaveTemplate;

  /// Undo bar after saving a project template.
  ///
  /// In tr, this message translates to:
  /// **'Şablon kaydedildi'**
  String get projectTemplateSaved;

  /// Label of the project template choice in the create sheet.
  ///
  /// In tr, this message translates to:
  /// **'Şablondan başla'**
  String get projectCreateFromTemplate;

  /// Create sheet: start without a template.
  ///
  /// In tr, this message translates to:
  /// **'Boş proje'**
  String get projectCreateNoTemplate;

  /// Workout run: title of the sets block.
  ///
  /// In tr, this message translates to:
  /// **'Setler'**
  String get workoutSetsTitle;

  /// Workout run: a set row, by number.
  ///
  /// In tr, this message translates to:
  /// **'Set {n}'**
  String workoutSetName(int n);

  /// Reps times weight.
  ///
  /// In tr, this message translates to:
  /// **'{reps} × {weight} kg'**
  String workoutValueWeighted(int reps, String weight);

  /// Reps of a bodyweight set.
  ///
  /// In tr, this message translates to:
  /// **'{reps} tekrar'**
  String workoutValueReps(int reps);

  /// Workout run: the target of a set.
  ///
  /// In tr, this message translates to:
  /// **'Hedef: {value}'**
  String workoutTarget(String value);

  /// Workout run: the value of the last session.
  ///
  /// In tr, this message translates to:
  /// **'Geçen sefer: {value}'**
  String workoutLastTime(String value);

  /// Workout run: adds one more set.
  ///
  /// In tr, this message translates to:
  /// **'Set ekle'**
  String get workoutAddSet;

  /// Workout run: removes the set entry.
  ///
  /// In tr, this message translates to:
  /// **'Seti sil'**
  String get workoutRemoveSet;

  /// Workout set sheet: reps missing.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar sayısı gerekli'**
  String get workoutRepsRequired;

  /// Workout run: rest timer label.
  ///
  /// In tr, this message translates to:
  /// **'Dinlenme'**
  String get workoutRestRunning;

  /// Workout run: ends the rest early.
  ///
  /// In tr, this message translates to:
  /// **'Dinlenmeyi atla'**
  String get workoutRestSkip;

  /// Workout run: the rest ran out.
  ///
  /// In tr, this message translates to:
  /// **'Dinlenme bitti'**
  String get workoutRestOver;

  /// Opens the history of an exercise.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş'**
  String get workoutHistory;

  /// Title of the exercise history sheet.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş: {name}'**
  String workoutHistoryTitle(String name);

  /// Empty exercise history.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kayıtlı set yok'**
  String get workoutHistoryEmpty;

  /// One day of an exercise history.
  ///
  /// In tr, this message translates to:
  /// **'En ağır {top} kg · toplam {volume} kg'**
  String workoutHistorySummary(String top, String volume);

  /// Workout editor: exercises by weekday.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık program'**
  String get workoutProgramTitle;

  /// Workout editor: a weekday without exercises.
  ///
  /// In tr, this message translates to:
  /// **'Dinlenme günü'**
  String get workoutProgramRestDay;

  /// Workout editor: adds an exercise to a weekday.
  ///
  /// In tr, this message translates to:
  /// **'Hareket ekle'**
  String get workoutProgramAdd;

  /// Sets times reps of an exercise.
  ///
  /// In tr, this message translates to:
  /// **'{sets} × {reps}'**
  String workoutSetsReps(String sets, String reps);

  /// A weight in kilograms.
  ///
  /// In tr, this message translates to:
  /// **'{weight} kg'**
  String workoutWeightKg(String weight);

  /// Rest between sets, in seconds.
  ///
  /// In tr, this message translates to:
  /// **'{sec} sn dinlenme'**
  String workoutRestSec(int sec);

  /// Full weekday name (1 = Monday).
  ///
  /// In tr, this message translates to:
  /// **'{day, select, 1{Pazartesi} 2{Salı} 3{Çarşamba} 4{Perşembe} 5{Cuma} 6{Cumartesi} 7{Pazar} other{}}'**
  String weekdayLong(String day);

  /// Today header: weekday and date.
  ///
  /// In tr, this message translates to:
  /// **'{weekday}, {date}'**
  String todayHeaderDate(String weekday, String date);

  /// Pastel theme: greeting that titles the Today screen.
  ///
  /// In tr, this message translates to:
  /// **'{part, select, morning{Günaydın} day{İyi günler} evening{İyi akşamlar} other{İyi geceler}}'**
  String todayGreeting(String part);

  /// Today header button.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi ne yapsam?'**
  String get todayWhatNow;

  /// Shown when the placeholder button is pressed.
  ///
  /// In tr, this message translates to:
  /// **'Öneriler yakında geliyor'**
  String get todayWhatNowSoon;

  /// Today banner that opens the carry-over screen.
  ///
  /// In tr, this message translates to:
  /// **'Dünden kalanlar ({count})'**
  String todayCarryoverBanner(int count);

  /// Today section.
  ///
  /// In tr, this message translates to:
  /// **'Rutinler'**
  String get todaySectionRoutines;

  /// Today section.
  ///
  /// In tr, this message translates to:
  /// **'Kontroller'**
  String get todaySectionChecks;

  /// Today section.
  ///
  /// In tr, this message translates to:
  /// **'Inbox'**
  String get todaySectionInbox;

  /// Today section.
  ///
  /// In tr, this message translates to:
  /// **'Bugün tamamlananlar'**
  String get todaySectionDone;

  /// Today section.
  ///
  /// In tr, this message translates to:
  /// **'Vakit kalırsa'**
  String get todaySectionIfTime;

  /// Today section when the plan is complete.
  ///
  /// In tr, this message translates to:
  /// **'Bugünlük plan tamam — vaktin varsa:'**
  String get todaySectionIfTimePlanDone;

  /// Today empty state title.
  ///
  /// In tr, this message translates to:
  /// **'Bugün için plan boş'**
  String get todayEmptyTitle;

  /// Today empty state text.
  ///
  /// In tr, this message translates to:
  /// **'Rutin, proje ya da Inbox işi eklediğinde burada görünür.'**
  String get todayEmptyMessage;

  /// Moves the if-time-allows choice on.
  ///
  /// In tr, this message translates to:
  /// **'Başka göster'**
  String get todayAnotherPick;

  /// Remaining time of a project on Today.
  ///
  /// In tr, this message translates to:
  /// **'{duration} kalan'**
  String todayRemaining(String duration);

  /// Task action: plans the task for today.
  ///
  /// In tr, this message translates to:
  /// **'Bugün\'e ekle'**
  String get taskActionAddToToday;

  /// Task action: clears the planned day.
  ///
  /// In tr, this message translates to:
  /// **'Bugünden çıkar'**
  String get taskActionRemoveFromToday;

  /// Undo bar text.
  ///
  /// In tr, this message translates to:
  /// **'Bugün\'e eklendi'**
  String get taskAddedToToday;

  /// Undo bar text.
  ///
  /// In tr, this message translates to:
  /// **'Bugünden çıkarıldı'**
  String get taskRemovedFromToday;

  /// Carry-over screen title.
  ///
  /// In tr, this message translates to:
  /// **'Dünden kalanlar'**
  String get carryoverTitle;

  /// Carry-over screen intro.
  ///
  /// In tr, this message translates to:
  /// **'Planlandığı günde yapılmamış işler. Her biri için bir şey seç.'**
  String get carryoverMessage;

  /// Plans the task for today.
  ///
  /// In tr, this message translates to:
  /// **'Devret'**
  String get carryoverCarry;

  /// Plans the task for a later day.
  ///
  /// In tr, this message translates to:
  /// **'Ertele'**
  String get carryoverPostpone;

  /// Removes the planned day.
  ///
  /// In tr, this message translates to:
  /// **'Bırak'**
  String get carryoverDrop;

  /// Plans every left-over task for today.
  ///
  /// In tr, this message translates to:
  /// **'Hepsini devret'**
  String get carryoverCarryAll;

  /// Carry-over row hint.
  ///
  /// In tr, this message translates to:
  /// **'{date} için planlanmıştı'**
  String carryoverPlannedOn(String date);

  /// Carry-over empty state.
  ///
  /// In tr, this message translates to:
  /// **'Dünden kalan iş yok'**
  String get carryoverEmptyTitle;

  /// Carry-over empty state text.
  ///
  /// In tr, this message translates to:
  /// **'Her şey yerli yerinde.'**
  String get carryoverEmptyMessage;

  /// Undo bar text.
  ///
  /// In tr, this message translates to:
  /// **'Bugüne devredildi'**
  String get carryoverCarried;

  /// Undo bar text.
  ///
  /// In tr, this message translates to:
  /// **'Plan kaldırıldı'**
  String get carryoverDropped;

  /// Undo bar text.
  ///
  /// In tr, this message translates to:
  /// **'{count} iş bugüne devredildi'**
  String carryoverCarriedAll(int count);

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Vakit kalırsa sayısı'**
  String get settingTodayIfTimeCountTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Bugün\'ün en altında kaç havuz işi görünsün (0 = gizli)'**
  String get settingTodayIfTimeCountDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Vakit kalırsa ne zaman görünsün'**
  String get settingTodayIfTimeShowTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Havuz işlerinin görünürlüğü'**
  String get settingTodayIfTimeShowDescription;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'Her zaman en altta'**
  String get settingTodayIfTimeShowOptionAlways;

  /// Setting option.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız plan bitince'**
  String get settingTodayIfTimeShowOptionAfterPlan;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Serbest projelerin ilk işi'**
  String get settingTodayFreeFirstTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Serbest projelerin ilk açık işi de Bugün\'de görünsün'**
  String get settingTodayFreeFirstDescription;

  /// Today section.
  ///
  /// In tr, this message translates to:
  /// **'Projeler'**
  String get todaySectionProjects;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatma çanı'**
  String get settingTimerChimeTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Çalışırken belirli aralıklarla hafif bir ses çalar'**
  String get settingTimerChimeDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Çan aralığı'**
  String get settingTimerChimeIntervalTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Çanlar arasındaki dakika'**
  String get settingTimerChimeIntervalDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Süre dolunca ses'**
  String get settingTimerAlertSoundTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Süre dolduğunda bildirim sesi çalar'**
  String get settingTimerAlertSoundDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Süre dolunca titreşim'**
  String get settingTimerVibrateTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Süre dolduğunda telefon titrer'**
  String get settingTimerVibrateDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Pomodoro'**
  String get settingTimerPomodoroTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Zamanlayıcı çalışma ve mola turlarıyla işler'**
  String get settingTimerPomodoroDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Pomodoro çalışma süresi'**
  String get settingTimerPomodoroWorkTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Bir turda çalışılan dakika'**
  String get settingTimerPomodoroWorkDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Pomodoro mola süresi'**
  String get settingTimerPomodoroBreakTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Turlar arasındaki mola dakikası'**
  String get settingTimerPomodoroBreakDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Pomodoro tur sayısı'**
  String get settingTimerPomodoroRoundsTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Bir oturumdaki çalışma turu'**
  String get settingTimerPomodoroRoundsDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Bitince sıradakini öner'**
  String get settingTimerSuggestNextTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Zamanlayıcı bitince sıradaki işi başlatmayı önerir'**
  String get settingTimerSuggestNextDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Rahatsız Etme'**
  String get settingTimerDndTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Zamanlayıcı çalışırken Rahatsız Etme açılır (izin gerekir)'**
  String get settingTimerDndDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Canlı bildirim'**
  String get settingTimerLiveUpdateTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Android 16\'da zamanlayıcı kilit ekranında ve durum çubuğunda canlı görünür'**
  String get settingTimerLiveUpdateDescription;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Bitir'**
  String get actionFinish;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'+5 dk'**
  String get actionPlusFive;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Duraklatıldı'**
  String get timerNotifPaused;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'süre aştı'**
  String get timerNotifOvertime;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Süre doldu'**
  String get timerTimeUpTitle;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'{title} için planlanan süre bitti'**
  String timerTimeUpText(String title);

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Çalışmaya devam'**
  String get timerChimeText;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Serbest çalışma'**
  String get timerFreeTitle;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'{where} · çalışıyor'**
  String timerCaptionRunning(String where);

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'{where} · duraklatıldı'**
  String timerCaptionPaused(String where);

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'{time} aştı'**
  String timerOvertime(String time);

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'{time} çalışıldı'**
  String timerElapsed(String time);

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Planlanan {time}'**
  String timerPlanned(String time);

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Tur {round} / {total}'**
  String timerPomodoroRound(int round, int total);

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Mola'**
  String get timerPomodoroBreak;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Çalışma'**
  String get timerPomodoroWork;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Çalışan zamanlayıcı yok'**
  String get timerNothingRunning;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Serbest zamanlayıcı başlat'**
  String get timerStartFree;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Duraklatılmış zamanlayıcılar'**
  String get timerOtherPaused;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimlere izin ver'**
  String get timerPermTitle;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Zamanlayıcı bildirimde canlı akar; uygulamayı kapatsan da duraklatabilir, bitirebilir ya da 5 dk ekleyebilirsin. Süre dolunca da seni uyarır.'**
  String get timerPermBody;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'İzin ver'**
  String get timerPermAllow;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi değil'**
  String get timerPermLater;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler kapalı: zamanlayıcı yalnızca uygulama açıkken görünür.'**
  String get timerPermBanner;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get timerPermOpenSettings;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Süre kayıtları'**
  String get timerSessionsTitle;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Henüz süre kaydı yok'**
  String get timerSessionsEmpty;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Toplam {time}'**
  String timerSessionsTotal(String time);

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'elle'**
  String get timerSessionManual;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Süre ekle'**
  String get timerSessionAdd;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Süreyi düzenle'**
  String get timerSessionEdit;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç'**
  String get timerSessionStart;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş'**
  String get timerSessionEnd;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get timerSessionSave;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Süre kaydı silindi'**
  String get timerSessionDeleted;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Süre eklendi'**
  String get timerAddedMinutes;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Süre'**
  String get timerForTask;

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'{title} için başladı'**
  String timerStartedFor(String title);

  /// Timer text.
  ///
  /// In tr, this message translates to:
  /// **'Pomodoro: faz değişti'**
  String get timerPomodoroPhaseChange;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Çöp kutusu süresi'**
  String get settingTasksTrashDaysTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Silinenler bu kadar gün geri yüklenebilir, sonra kalıcı silinir'**
  String get settingTasksTrashDaysDescription;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Çöp kutusu'**
  String get trashTitle;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Çöp kutusu boş'**
  String get trashEmptyTitle;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Sildiğin her şey burada {days} gün bekler.'**
  String trashEmptyMessage(int days);

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Boşalt'**
  String get trashEmpty;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Çöp kutusu boşaltılsın mı?'**
  String get trashEmptyConfirmTitle;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'{count} öğe kalıcı olarak silinecek. Bu geri alınamaz.'**
  String trashEmptyConfirmMessage(int count);

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükle'**
  String get trashRestore;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Kalıcı sil'**
  String get trashPurge;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Kalıcı silinsin mi?'**
  String get trashPurgeConfirmTitle;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'\"{title}\" geri getirilemez.'**
  String trashPurgeConfirmMessage(String title);

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Geri yüklendi'**
  String get trashRestored;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'{when} silindi'**
  String trashDeletedAgo(String when);

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Proje'**
  String get trashKindProject;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Görev'**
  String get trashKindTask;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Rutin'**
  String get trashKindRoutine;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Ek'**
  String get trashKindAttachment;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Alt adım'**
  String get trashKindChecklistItem;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün kaldı'**
  String trashDaysLeft(int days);

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'bugün'**
  String get trashToday;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'dün'**
  String get trashYesterday;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün önce'**
  String trashDaysAgo(int days);

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Araçlar'**
  String get settingsTools;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get settingsSearchLink;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş'**
  String get settingsLogbookLink;

  /// Trash text.
  ///
  /// In tr, this message translates to:
  /// **'Çöp kutusu'**
  String get settingsTrashLink;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get searchTitle;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Görev, proje, rutin ve notlarda ara'**
  String get searchHint;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Bir şey yaz ya da süz'**
  String get searchEmptyTitle;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Görevlerde, projelerde, rutinlerde ve notlarda arar.'**
  String get searchEmptyMessage;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşen bir şey yok'**
  String get searchNoResults;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'{count} sonuç'**
  String searchResultCount(int count);

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Görev'**
  String get searchKindTask;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Proje'**
  String get searchKindProject;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Rutin'**
  String get searchKindRoutine;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Alt adım'**
  String get searchKindChecklistItem;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get searchFilterStatusOpen;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlanan'**
  String get searchFilterStatusDone;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Beklemede'**
  String get searchFilterStatusWaiting;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'≤ {minutes} dk'**
  String searchFilterMaxMinutes(int minutes);

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Gecikmiş'**
  String get searchFilterDueOverdue;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Bugün bitiyor'**
  String get searchFilterDueToday;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'7 gün içinde'**
  String get searchFilterDueWeek;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Tarihsiz'**
  String get searchFilterDueNone;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Süzgeçleri temizle'**
  String get searchFilterClear;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş'**
  String get logbookTitle;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Henüz biten bir şey yok'**
  String get logbookEmptyTitle;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'Tamamladıkların burada günlere göre toplanır.'**
  String get logbookEmptyMessage;

  /// Search text.
  ///
  /// In tr, this message translates to:
  /// **'{count} tamamlandı'**
  String logbookDayCount(int count);

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Her gün ne yapacağını bil'**
  String get onbTitle1;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Projelerin adım adım ilerler, rutinlerin her gün otomatik önüne gelir.'**
  String get onbBody1;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Boş anında «şimdi şunu yap»'**
  String get onbTitle2;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Zamanlayıcıyla süreyi ölç; bildirimden duraklat, bitir ya da 5 dk ekle.'**
  String get onbBody2;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Her şey bu telefonda'**
  String get onbTitle3;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'İnternet yok, hesap yok. Verin yalnızca cihazında durur; yedeği sen alırsın.'**
  String get onbBody3;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'İleri'**
  String get onbNext;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get onbSkip;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Örnek verilerle başla'**
  String get onbStartSamples;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Boş başla'**
  String get onbStartEmpty;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Örnek verileri sil'**
  String get sampleRemove;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Örnek veriler silinsin mi?'**
  String get sampleRemoveConfirmTitle;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca örnek projeler, rutinler ve görevler kalıcı silinir; senin eklediklerin kalır.'**
  String get sampleRemoveConfirmMessage;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Örnek veriler silindi'**
  String get sampleRemoved;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Samsung pil rehberi'**
  String get batteryGuideLink;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Samsung pil rehberi'**
  String get batteryGuideTitle;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Samsung telefonlar arka plandaki uygulamaları uyutabilir; zamanlayıcı ve hatırlatmalar geç kalabilir. Aşağıdaki adımlar bunu önler. Uygulama hiçbir ayarı kendisi değiştirmez; yalnızca ilgili ekranı açar.'**
  String get batteryGuideIntro;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'1. Uygulama bilgisini aç: Pil → «Kısıtlama yok» seç.'**
  String get batteryStep1;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'2. Ayarlar → Pil → Arka plan kullanım sınırları → «Hiç kullanılmayan uygulamalar»dan task_flow\'u çıkar.'**
  String get batteryStep2;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'3. Bildirimlerin açık olduğundan emin ol.'**
  String get batteryStep3;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama bilgisini aç'**
  String get batteryOpenApp;

  /// Onboarding text.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim ayarlarını aç'**
  String get batteryOpenNotifications;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Yedekleme'**
  String get backupTitle;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Yedek al'**
  String get backupExport;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Tüm verin ve eklerin tek bir zip dosyasına yazılır; nereye kaydedeceğini sen seçersin.'**
  String get backupExportHint;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Yedek kaydedildi'**
  String get backupSaved;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Yedekten geri yükle'**
  String get backupImport;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Daha önce aldığın bir yedek zip\'ini seç. Telefondan alınan yedek tablete de yüklenebilir.'**
  String get backupImportHint;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Bu dosya geçerli bir yedek değil'**
  String get backupInvalid;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Bu yedek uygulamanın daha yeni bir sürümünden; önce uygulamayı güncelle'**
  String get backupNewer;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Yedek bulundu'**
  String get backupImportTitle;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihli, {count} kayıt'**
  String backupImportInfo(String date, int count);

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Tam değiştir'**
  String get backupModeReplace;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Birleştir'**
  String get backupModeMerge;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazdaki her şey yedekle değişir.'**
  String get backupModeReplaceHint;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'İkisi birleşir; aynı kayıtta daha yeni olan kazanır.'**
  String get backupModeMergeHint;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazdaki tüm veri silinip yedekle değiştirilecek. Devam edilsin mi?'**
  String get backupReplaceConfirm;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'{rows} kayıt, {files} dosya yüklendi'**
  String backupImported(int rows, int files);

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik günlük yedek'**
  String get backupAutoTitle;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Son yedek: {date}'**
  String backupAutoLast(String date);

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Henüz yedek alınmadı'**
  String get backupAutoNever;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Klasör: {path}'**
  String backupAutoFolder(String path);

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi yedekle'**
  String get backupAutoNow;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Klasör seç'**
  String get backupAutoChoose;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılan klasöre dön'**
  String get backupAutoDefault;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'CSV dışa aktar'**
  String get backupCsv;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Görevler, zamanlayıcı oturumları ve rutin sonuçları; Excel\'de açılır.'**
  String get backupCsvHint;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Hata günlüğü'**
  String get backupLogs;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Hata günlüğü'**
  String get logsTitle;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Günlük boş'**
  String get logsEmpty;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktar'**
  String get logsExport;

  /// Backup text.
  ///
  /// In tr, this message translates to:
  /// **'Günlük kaydedildi'**
  String get logsExported;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Pazartesi: kullanılabilir süre'**
  String get settingBudgetAvailMonTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Pazartesi günü işe ve rutine ayırabileceğin süre'**
  String get settingBudgetAvailMonDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Salı: kullanılabilir süre'**
  String get settingBudgetAvailTueTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Salı günü işe ve rutine ayırabileceğin süre'**
  String get settingBudgetAvailTueDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Çarşamba: kullanılabilir süre'**
  String get settingBudgetAvailWedTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Çarşamba günü işe ve rutine ayırabileceğin süre'**
  String get settingBudgetAvailWedDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Perşembe: kullanılabilir süre'**
  String get settingBudgetAvailThuTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Perşembe günü işe ve rutine ayırabileceğin süre'**
  String get settingBudgetAvailThuDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Cuma: kullanılabilir süre'**
  String get settingBudgetAvailFriTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Cuma günü işe ve rutine ayırabileceğin süre'**
  String get settingBudgetAvailFriDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Cumartesi: kullanılabilir süre'**
  String get settingBudgetAvailSatTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Cumartesi günü işe ve rutine ayırabileceğin süre'**
  String get settingBudgetAvailSatDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Pazar: kullanılabilir süre'**
  String get settingBudgetAvailSunTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Pazar günü işe ve rutine ayırabileceğin süre'**
  String get settingBudgetAvailSunDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Uyanık aralığı modu'**
  String get settingBudgetWakeModeTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Açıkken kullanılabilir süre, uyanık olduğun saat aralığının uzunluğudur'**
  String get settingBudgetWakeModeDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Uyanma saati'**
  String get settingBudgetWakeStartTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Uyanık aralığının başı'**
  String get settingBudgetWakeStartDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Uyku saati'**
  String get settingBudgetWakeEndTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Uyanık aralığının sonu'**
  String get settingBudgetWakeEndDescription;

  /// Budget text.
  ///
  /// In tr, this message translates to:
  /// **'Günlük süre bütçesi'**
  String get budgetTitle;

  /// Budget text.
  ///
  /// In tr, this message translates to:
  /// **'Kalan zaman {time} · Kalan iş {work}'**
  String budgetRemaining(String time, String work);

  /// Budget text.
  ///
  /// In tr, this message translates to:
  /// **'Aşırı planlama: planlanan {over} fazla'**
  String budgetOverPlanned(String over);

  /// Budget text.
  ///
  /// In tr, this message translates to:
  /// **'Bugün yetişmeyebilir'**
  String get budgetMayNotFinish;

  /// Budget text.
  ///
  /// In tr, this message translates to:
  /// **'İşler'**
  String get budgetJobs;

  /// Budget text.
  ///
  /// In tr, this message translates to:
  /// **'Kullanılan'**
  String get budgetUsed;

  /// Budget text.
  ///
  /// In tr, this message translates to:
  /// **'Kalan iş'**
  String get budgetWorkLeft;

  /// Budget text.
  ///
  /// In tr, this message translates to:
  /// **'Kalan zaman'**
  String get budgetTimeLeft;

  /// Budget text.
  ///
  /// In tr, this message translates to:
  /// **'Bugün sadece … vaktim var'**
  String get budgetOnlyToday;

  /// Budget text.
  ///
  /// In tr, this message translates to:
  /// **'Bugün için {time}'**
  String budgetOverrideSet(String time);

  /// Budget text.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık ayara dön'**
  String get budgetOverrideClear;

  /// Budget text.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün kalemleri'**
  String get budgetItems;

  /// Spoken label of the check mark of a finished budget item.
  ///
  /// In tr, this message translates to:
  /// **'Bitti'**
  String get budgetItemDone;

  /// Budget text.
  ///
  /// In tr, this message translates to:
  /// **'Bugün için kalem yok'**
  String get budgetItemsEmpty;

  /// Budget text.
  ///
  /// In tr, this message translates to:
  /// **'Kullanılabilir'**
  String get budgetAvailableName;

  /// Budget text.
  ///
  /// In tr, this message translates to:
  /// **'Rutinler'**
  String get budgetRoutinesName;

  /// Budget text.
  ///
  /// In tr, this message translates to:
  /// **'Boşta'**
  String get budgetFreeName;

  /// Locked days text.
  ///
  /// In tr, this message translates to:
  /// **'Kilitli günler'**
  String get lockedTitle;

  /// Locked days text.
  ///
  /// In tr, this message translates to:
  /// **'Kilitli gün yok'**
  String get lockedEmpty;

  /// Locked days text.
  ///
  /// In tr, this message translates to:
  /// **'Tatil ya da sınav haftası gibi günleri kilitle: rutinler durur, seri bozulmaz.'**
  String get lockedEmptyMessage;

  /// Locked days text.
  ///
  /// In tr, this message translates to:
  /// **'Gün kilitle'**
  String get lockedAdd;

  /// Locked days text.
  ///
  /// In tr, this message translates to:
  /// **'Tam gün'**
  String get lockedFull;

  /// Locked days text.
  ///
  /// In tr, this message translates to:
  /// **'Kısmi gün'**
  String get lockedPartial;

  /// Locked days text.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç: {date}'**
  String lockedFrom(String date);

  /// Locked days text.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş: {date}'**
  String lockedTo(String date);

  /// Locked days text.
  ///
  /// In tr, this message translates to:
  /// **'{from} – {to}'**
  String lockedRange(String from, String to);

  /// Locked days text.
  ///
  /// In tr, this message translates to:
  /// **'{time} kullanılabilir'**
  String lockedPartialMinutes(String time);

  /// Locked days text.
  ///
  /// In tr, this message translates to:
  /// **'Kilidi kaldır'**
  String get lockedRemove;

  /// Locked days text.
  ///
  /// In tr, this message translates to:
  /// **'Kilitle'**
  String get lockedSave;

  /// Locked days text.
  ///
  /// In tr, this message translates to:
  /// **'En çok 7 gün öncesine kilit konabilir'**
  String get lockedTooOld;

  /// Locked days text.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş tarihi kilitli bir güne denk geliyor'**
  String get lockedDeadlineWarning;

  /// Locked days text.
  ///
  /// In tr, this message translates to:
  /// **'Kısmi günde kullanılabilir süre'**
  String get lockedMinutesPrompt;

  /// Pace text.
  ///
  /// In tr, this message translates to:
  /// **'Bugün: {quota} {unit} ({done}/{quota})'**
  String paceToday(String quota, String unit, String done);

  /// Pace text.
  ///
  /// In tr, this message translates to:
  /// **'Bugünlük tamam: {done} {unit}'**
  String paceTodayMet(String done, String unit);

  /// Pace text.
  ///
  /// In tr, this message translates to:
  /// **'{left} {unit} kaldı · {days} gün'**
  String paceLeft(String left, String unit, String days);

  /// Pace text.
  ///
  /// In tr, this message translates to:
  /// **'≈ {time}'**
  String paceEstimate(String time);

  /// Pace text.
  ///
  /// In tr, this message translates to:
  /// **'Önde'**
  String get paceStatusAhead;

  /// Pace text.
  ///
  /// In tr, this message translates to:
  /// **'Yolunda'**
  String get paceStatusOnTrack;

  /// Pace text.
  ///
  /// In tr, this message translates to:
  /// **'Geride'**
  String get paceStatusBehind;

  /// Pace text.
  ///
  /// In tr, this message translates to:
  /// **'Gecikmiş'**
  String get paceStatusOverdue;

  /// Pace text.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get paceStatusDone;

  /// Pace text.
  ///
  /// In tr, this message translates to:
  /// **'İlerleme ekle'**
  String get paceAddProgress;

  /// Pace text.
  ///
  /// In tr, this message translates to:
  /// **'Kaç {unit} yaptın?'**
  String paceProgressTitle(String unit);

  /// Pace text.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir sayı'**
  String get paceProgressCustom;

  /// Pace text.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get paceProgressSave;

  /// Pace text.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir sayı yaz'**
  String get paceProgressInvalid;

  /// Title of the task pace target field.
  ///
  /// In tr, this message translates to:
  /// **'Hedef'**
  String get fieldTarget;

  /// Hint on a task target without deadline.
  ///
  /// In tr, this message translates to:
  /// **'Tempo için son tarih ekle'**
  String get taskTargetNoDeadline;

  /// Progress of a target without pace.
  ///
  /// In tr, this message translates to:
  /// **'{done}/{total} {unit}'**
  String paceProgressOnly(String done, String total, String unit);

  /// Calendar view switch.
  ///
  /// In tr, this message translates to:
  /// **'Ay'**
  String get calendarModeMonth;

  /// Calendar view switch.
  ///
  /// In tr, this message translates to:
  /// **'Hafta'**
  String get calendarModeWeek;

  /// Calendar navigation.
  ///
  /// In tr, this message translates to:
  /// **'Önceki'**
  String get calendarPrev;

  /// Calendar navigation.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki'**
  String get calendarNext;

  /// Calendar title.
  ///
  /// In tr, this message translates to:
  /// **'{month} {year}'**
  String calendarMonthTitle(String month, String year);

  /// Week title.
  ///
  /// In tr, this message translates to:
  /// **'{from} – {to}'**
  String calendarWeekTitle(String from, String to);

  /// Day panel section.
  ///
  /// In tr, this message translates to:
  /// **'Bitişler'**
  String get calendarDeadlinesTitle;

  /// Day panel section.
  ///
  /// In tr, this message translates to:
  /// **'Planlanan görevler'**
  String get calendarPlannedTitle;

  /// Day panel section.
  ///
  /// In tr, this message translates to:
  /// **'Rutinler'**
  String get calendarRoutinesTitle;

  /// Day panel section.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatmalar'**
  String get calendarRemindersTitle;

  /// Day panel empty text.
  ///
  /// In tr, this message translates to:
  /// **'Bu gün için bir şey yok'**
  String get calendarNothing;

  /// Deadline line.
  ///
  /// In tr, this message translates to:
  /// **'{name} — {days} gün kaldı'**
  String calendarDeadlineLeft(String name, String days);

  /// Deadline line.
  ///
  /// In tr, this message translates to:
  /// **'{name} — bugün bitiyor'**
  String calendarDeadlineToday(String name);

  /// Deadline line.
  ///
  /// In tr, this message translates to:
  /// **'{name} — {days} gün geçti'**
  String calendarDeadlinePast(String name, String days);

  /// Pace suffix of a deadline line.
  ///
  /// In tr, this message translates to:
  /// **' · günde {quota} {unit}'**
  String calendarPerDay(String quota, String unit);

  /// Load summary of a day.
  ///
  /// In tr, this message translates to:
  /// **'Planlanan {planned} / {available}'**
  String calendarLoad(String planned, String available);

  /// Day action.
  ///
  /// In tr, this message translates to:
  /// **'Günü kilitle'**
  String get calendarLockDay;

  /// Lock sheet title.
  ///
  /// In tr, this message translates to:
  /// **'Kilitle: {date}'**
  String calendarLockSheetTitle(String date);

  /// Lock sheet end day row.
  ///
  /// In tr, this message translates to:
  /// **'Son gün: {date}'**
  String calendarLockUntil(String date);

  /// Locked day label.
  ///
  /// In tr, this message translates to:
  /// **'Kilitli'**
  String get calendarLockedAt;

  /// Day action.
  ///
  /// In tr, this message translates to:
  /// **'Görev planla'**
  String get calendarPlanTask;

  /// Plan sheet title.
  ///
  /// In tr, this message translates to:
  /// **'Hangi görev bu güne?'**
  String get calendarPlanTitle;

  /// Plan sheet empty text.
  ///
  /// In tr, this message translates to:
  /// **'Planlanacak açık görev yok'**
  String get calendarPlanEmpty;

  /// Plan sheet search label.
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get calendarPlanSearch;

  /// Takes a task off the day.
  ///
  /// In tr, this message translates to:
  /// **'Plandan çıkar'**
  String get calendarUnplan;

  /// Day action.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatma ekle'**
  String get calendarAddReminder;

  /// Reminder sheet field.
  ///
  /// In tr, this message translates to:
  /// **'Ne hatırlatılsın?'**
  String get calendarReminderTitle;

  /// Reminder time choice.
  ///
  /// In tr, this message translates to:
  /// **'Gün boyu'**
  String get calendarReminderAllDay;

  /// Reminder time label.
  ///
  /// In tr, this message translates to:
  /// **'Saat'**
  String get calendarReminderHour;

  /// Reminder time label.
  ///
  /// In tr, this message translates to:
  /// **'Dakika'**
  String get calendarReminderMinute;

  /// Reminder sheet button.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get calendarReminderSave;

  /// Reminder delete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get calendarReminderRemove;

  /// Semantic label of a day cell.
  ///
  /// In tr, this message translates to:
  /// **'{date}'**
  String calendarDaySemantic(String date);

  /// Bugün view switch.
  ///
  /// In tr, this message translates to:
  /// **'Liste'**
  String get todayViewList;

  /// Bugün view switch.
  ///
  /// In tr, this message translates to:
  /// **'Zaman çizelgesi'**
  String get todayViewTimeline;

  /// The now line of the timeline.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi {time}'**
  String timelineNow(String time);

  /// End time of the timeline.
  ///
  /// In tr, this message translates to:
  /// **'Tüm işler ~{time}\'de biter'**
  String timelineEnd(String time);

  /// End time past midnight.
  ///
  /// In tr, this message translates to:
  /// **'Tüm işler ~{time}\'de (ertesi gün) biter'**
  String timelineEndNextDay(String time);

  /// Empty timeline text.
  ///
  /// In tr, this message translates to:
  /// **'Çizelgede iş yok'**
  String get timelineEmpty;

  /// Time range of a timeline block.
  ///
  /// In tr, this message translates to:
  /// **'{from}–{to}'**
  String timelineRange(String from, String to);

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Akşam planlama'**
  String get settingNotifyEveningTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Her akşam «Yarını planla» bildirimi'**
  String get settingNotifyEveningDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Akşam planlama saati'**
  String get settingNotifyEveningTimeTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimin geleceği saat'**
  String get settingNotifyEveningTimeDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Sabah planlama'**
  String get settingNotifyMorningTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Akşam planlanmadıysa sabah «Günü planla» bildirimi'**
  String get settingNotifyMorningDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Sabah planlama saati'**
  String get settingNotifyMorningTimeTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimin geleceği saat'**
  String get settingNotifyMorningTimeDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Kalan süre özeti'**
  String get settingNotifySummaryTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Günün kalan boş zamanı ve işi'**
  String get settingNotifySummaryDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Özet saati'**
  String get settingNotifySummaryTimeTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimin geleceği saat'**
  String get settingNotifySummaryTimeDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık değerlendirme'**
  String get settingNotifyWeeklyTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Pazar akşamı bildirimi'**
  String get settingNotifyWeeklyDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık değerlendirme saati'**
  String get settingNotifyWeeklyTimeTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Pazar günü bildirimin saati'**
  String get settingNotifyWeeklyTimeDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatıcılar'**
  String get settingNotifyRemindersTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Görev saati, son tarih ve rutin başlangıcı'**
  String get settingNotifyRemindersDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Son tarihten önce'**
  String get settingNotifyDeadlineDaysTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Son tarihten kaç gün önce hatırlat (0 = kapalı)'**
  String get settingNotifyDeadlineDaysDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Son tarih hatırlatma saati'**
  String get settingNotifyDeadlineTimeTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Gün boyu hatırlatmaların saati'**
  String get settingNotifyDeadlineTimeDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Sessiz saatler'**
  String get settingNotifyQuietTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Bu saatlerde bildirim gelmez (zamanlayıcı hariç)'**
  String get settingNotifyQuietDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Sessiz saat başlangıcı'**
  String get settingNotifyQuietStartTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Sessiz saatlerin başladığı saat'**
  String get settingNotifyQuietStartDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Sessiz saat bitişi'**
  String get settingNotifyQuietEndTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Sessiz saatlerin bittiği saat'**
  String get settingNotifyQuietEndDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Sessiz saatte gelen'**
  String get settingNotifyQuietModeTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Sessiz saate denk gelen bildirim ne olsun'**
  String get settingNotifyQuietModeDescription;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Sessiz saat bitiminde göster'**
  String get settingNotifyQuietModeOptionShift;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get settingNotifyQuietModeOptionSkip;

  /// Planning notification.
  ///
  /// In tr, this message translates to:
  /// **'Yarını planla'**
  String get notifPlanEveningTitle;

  /// Planning notification.
  ///
  /// In tr, this message translates to:
  /// **'Yarın için birkaç dakika ayır.'**
  String get notifPlanEveningText;

  /// Planning notification.
  ///
  /// In tr, this message translates to:
  /// **'Günü planla'**
  String get notifPlanMorningTitle;

  /// Planning notification.
  ///
  /// In tr, this message translates to:
  /// **'Bugünü henüz planlamadın.'**
  String get notifPlanMorningText;

  /// Summary notification.
  ///
  /// In tr, this message translates to:
  /// **'Kalan süre'**
  String get notifSummaryTitle;

  /// Summary notification.
  ///
  /// In tr, this message translates to:
  /// **'Bugün {free} boş zamanın, {work} işin kaldı'**
  String notifSummaryText(String free, String work);

  /// Weekly notification.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık değerlendirme'**
  String get notifWeeklyTitle;

  /// Weekly notification.
  ///
  /// In tr, this message translates to:
  /// **'Geçen haftaya bir göz at.'**
  String get notifWeeklyText;

  /// Reminder notification.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatma'**
  String get notifReminderText;

  /// Deadline notification.
  ///
  /// In tr, this message translates to:
  /// **'Son tarih yaklaşıyor'**
  String get notifDeadlineText;

  /// Routine notification.
  ///
  /// In tr, this message translates to:
  /// **'Rutin zamanı'**
  String get notifRoutineText;

  /// Planning screen title.
  ///
  /// In tr, this message translates to:
  /// **'Günü planla'**
  String get planTitle;

  /// Planning day switch.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get planDayToday;

  /// Planning day switch.
  ///
  /// In tr, this message translates to:
  /// **'Yarın'**
  String get planDayTomorrow;

  /// Planning section.
  ///
  /// In tr, this message translates to:
  /// **'Kullanılabilir süre'**
  String get planAvailableTitle;

  /// Planning: back to the weekday setting.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılan'**
  String get planAvailableReset;

  /// Planning section.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik gelenler'**
  String get planAutoTitle;

  /// Planning empty text.
  ///
  /// In tr, this message translates to:
  /// **'Bu güne kendiliğinden gelen bir şey yok'**
  String get planAutoEmpty;

  /// Pace quota line in planning.
  ///
  /// In tr, this message translates to:
  /// **'{name}: {quota} {unit}'**
  String planPaceLine(String name, String quota, String unit);

  /// Planning section.
  ///
  /// In tr, this message translates to:
  /// **'Bu güne eklenenler'**
  String get planAddedTitle;

  /// Planning button.
  ///
  /// In tr, this message translates to:
  /// **'Bugün\'e ekle'**
  String get planAddTask;

  /// Planning section.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe'**
  String get planBudgetTitle;

  /// Planning budget line.
  ///
  /// In tr, this message translates to:
  /// **'Planlanan {planned} / {available}'**
  String planBudgetLine(String planned, String available);

  /// Planning warning.
  ///
  /// In tr, this message translates to:
  /// **'Fazla planladın: {over} fazla'**
  String planOver(String over);

  /// Planning button.
  ///
  /// In tr, this message translates to:
  /// **'Planı onayla'**
  String get planConfirm;

  /// Planning snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Plan onaylandı'**
  String get planConfirmed;

  /// Bugün switch row button.
  ///
  /// In tr, this message translates to:
  /// **'Günü planla'**
  String get planMenu;

  /// Weekly review screen title.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık değerlendirme'**
  String get weeklyTitle;

  /// Weekly review section.
  ///
  /// In tr, this message translates to:
  /// **'Geçen hafta'**
  String get weeklyLastWeek;

  /// Weekly review section on Sundays.
  ///
  /// In tr, this message translates to:
  /// **'Biten hafta'**
  String get weeklyThisWeek;

  /// Weekly review line.
  ///
  /// In tr, this message translates to:
  /// **'{count} görev tamamlandı'**
  String weeklyCompleted(String count);

  /// Weekly review line.
  ///
  /// In tr, this message translates to:
  /// **'{time} odaklandın'**
  String weeklyFocus(String time);

  /// Weekly review line.
  ///
  /// In tr, this message translates to:
  /// **'Rutinler: {done}/{total} (%{percent})'**
  String weeklyRoutines(String done, String total, String percent);

  /// Weekly review line.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta sayılan rutin günü yok'**
  String get weeklyNoRoutines;

  /// Weekly review section.
  ///
  /// In tr, this message translates to:
  /// **'Gelecek bitişler'**
  String get weeklyUpcoming;

  /// Weekly review empty text.
  ///
  /// In tr, this message translates to:
  /// **'Önümüzdeki hafta bitiş yok'**
  String get weeklyUpcomingEmpty;

  /// Weekly review note label.
  ///
  /// In tr, this message translates to:
  /// **'Haftanın notu'**
  String get weeklyNote;

  /// Weekly review button.
  ///
  /// In tr, this message translates to:
  /// **'Haftayı planla'**
  String get weeklyPlanWeek;

  /// Calendar chip.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık değerlendirme'**
  String get weeklyEntry;

  /// Suggestion screen.
  ///
  /// In tr, this message translates to:
  /// **'Ne kadar vaktin var?'**
  String get suggestHowLong;

  /// Suggestion duration choice.
  ///
  /// In tr, this message translates to:
  /// **'Kalan boşta süre'**
  String get suggestFree;

  /// Suggestion duration choice.
  ///
  /// In tr, this message translates to:
  /// **'Özel'**
  String get suggestCustom;

  /// Suggestion custom minutes field.
  ///
  /// In tr, this message translates to:
  /// **'Dakika'**
  String get suggestCustomLabel;

  /// Suggestion screen.
  ///
  /// In tr, this message translates to:
  /// **'Enerjin?'**
  String get suggestEnergyTitle;

  /// Suggestion energy choice.
  ///
  /// In tr, this message translates to:
  /// **'Fark etmez'**
  String get suggestEnergyAny;

  /// Suggestion button.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get suggestStart;

  /// Suggestion button.
  ///
  /// In tr, this message translates to:
  /// **'Başka öner'**
  String get suggestOther;

  /// Suggestion button.
  ///
  /// In tr, this message translates to:
  /// **'Bugün değil'**
  String get suggestNotToday;

  /// Suggestion empty text.
  ///
  /// In tr, this message translates to:
  /// **'Şu an önerecek bir şey yok'**
  String get suggestNone;

  /// Suggestion end text.
  ///
  /// In tr, this message translates to:
  /// **'Başka öneri yok'**
  String get suggestNoMore;

  /// Split hint.
  ///
  /// In tr, this message translates to:
  /// **'Bu iş {time}; alt adımlara bölelim mi?'**
  String suggestSplit(String time);

  /// Split hint button.
  ///
  /// In tr, this message translates to:
  /// **'Alt adımlara böl'**
  String get suggestSplitButton;

  /// Reason label.
  ///
  /// In tr, this message translates to:
  /// **'Son tarihe {days} gün'**
  String suggestReasonDeadline(String days);

  /// Reason label.
  ///
  /// In tr, this message translates to:
  /// **'Son tarih bugün'**
  String get suggestReasonDeadlineToday;

  /// Reason label.
  ///
  /// In tr, this message translates to:
  /// **'Son tarihi {days} gün geçti'**
  String suggestReasonOverdue(String days);

  /// Reason label.
  ///
  /// In tr, this message translates to:
  /// **'{name} temposunun gerisindesin'**
  String suggestReasonPace(String name);

  /// Reason label.
  ///
  /// In tr, this message translates to:
  /// **'Bugün rutin vakti'**
  String get suggestReasonRoutine;

  /// Reason label.
  ///
  /// In tr, this message translates to:
  /// **'Öncelikli'**
  String get suggestReasonPriority;

  /// Reason label.
  ///
  /// In tr, this message translates to:
  /// **'{days} gündür dokunmadın'**
  String suggestReasonIdle(String days);

  /// Reason label.
  ///
  /// In tr, this message translates to:
  /// **'Enerjine uygun'**
  String get suggestReasonEnergy;

  /// Reason label.
  ///
  /// In tr, this message translates to:
  /// **'Vakit kalırsa listenden'**
  String get suggestReasonPool;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Boşta dürtmesi'**
  String get settingNotifyNudgeTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Uzun süre bir şey yapmadıysan «Şimdi ne yapsam?» önerir'**
  String get settingNotifyNudgeDescription;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Dürtme eşiği'**
  String get settingNotifyNudgeHoursTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Son etkinlikten kaç saat sonra (saat)'**
  String get settingNotifyNudgeHoursDescription;

  /// Nudge notification.
  ///
  /// In tr, this message translates to:
  /// **'Boştasın'**
  String get notifNudgeTitle;

  /// Nudge notification.
  ///
  /// In tr, this message translates to:
  /// **'«Şimdi ne yapsam?» ile bir iş seç.'**
  String get notifNudgeText;

  /// Statistics period.
  ///
  /// In tr, this message translates to:
  /// **'Gün'**
  String get statsPeriodDay;

  /// Statistics period.
  ///
  /// In tr, this message translates to:
  /// **'Hafta'**
  String get statsPeriodWeek;

  /// Statistics period.
  ///
  /// In tr, this message translates to:
  /// **'Ay'**
  String get statsPeriodMonth;

  /// Statistics period.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get statsPeriodAll;

  /// Statistics project filter.
  ///
  /// In tr, this message translates to:
  /// **'Tüm projeler'**
  String get statsAllProjects;

  /// Statistics tab.
  ///
  /// In tr, this message translates to:
  /// **'Genel'**
  String get statsTabOverview;

  /// Statistics tab.
  ///
  /// In tr, this message translates to:
  /// **'Projeler'**
  String get statsTabProjects;

  /// Statistics tab.
  ///
  /// In tr, this message translates to:
  /// **'Zaman'**
  String get statsTabTime;

  /// Statistics tab.
  ///
  /// In tr, this message translates to:
  /// **'Rutinler'**
  String get statsTabRoutines;

  /// Statistics tab.
  ///
  /// In tr, this message translates to:
  /// **'Spor'**
  String get statsTabWorkout;

  /// Statistics tile.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlanan'**
  String get statsCompleted;

  /// Statistics tile.
  ///
  /// In tr, this message translates to:
  /// **'Odak süresi'**
  String get statsFocus;

  /// Statistics tile.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe kullanımı'**
  String get statsBudgetUse;

  /// Budget use value.
  ///
  /// In tr, this message translates to:
  /// **'%{percent} ({used} / {planned})'**
  String statsBudgetUseValue(String percent, String used, String planned);

  /// Budget use without estimates.
  ///
  /// In tr, this message translates to:
  /// **'Planlanan süre yok'**
  String get statsNoPlanned;

  /// Statistics section.
  ///
  /// In tr, this message translates to:
  /// **'Günlere göre odak'**
  String get statsFocusByDay;

  /// Statistics empty text.
  ///
  /// In tr, this message translates to:
  /// **'Bu aralıkta veri yok'**
  String get statsNoData;

  /// Statistics section.
  ///
  /// In tr, this message translates to:
  /// **'Proje başına süre'**
  String get statsProjectTime;

  /// Statistics label.
  ///
  /// In tr, this message translates to:
  /// **'Projesiz'**
  String get statsNoProject;

  /// Statistics section.
  ///
  /// In tr, this message translates to:
  /// **'Tempo: beklenen ve gerçek'**
  String get statsPaceCharts;

  /// Pace chart title.
  ///
  /// In tr, this message translates to:
  /// **'{name}: {done} / {total} {unit}'**
  String statsPaceLegend(String name, String done, String total, String unit);

  /// Statistics section.
  ///
  /// In tr, this message translates to:
  /// **'Tahmin doğruluğu'**
  String get statsAccuracy;

  /// Accuracy value.
  ///
  /// In tr, this message translates to:
  /// **'%{percent} ({count} görev)'**
  String statsAccuracyValue(String percent, String count);

  /// Accuracy empty text.
  ///
  /// In tr, this message translates to:
  /// **'Süresi ve tahmini olan biten görev yok'**
  String get statsAccuracyNone;

  /// Accuracy line.
  ///
  /// In tr, this message translates to:
  /// **'Görevler tahminden %{percent} daha uzun sürdü'**
  String statsLonger(String percent);

  /// Accuracy line.
  ///
  /// In tr, this message translates to:
  /// **'Görevler tahminden %{percent} daha kısa sürdü'**
  String statsShorter(String percent);

  /// Accuracy line.
  ///
  /// In tr, this message translates to:
  /// **'Tahminler tutuyor'**
  String get statsOnTarget;

  /// Routine rate.
  ///
  /// In tr, this message translates to:
  /// **'{done}/{total} (%{percent})'**
  String statsRoutineRate(String done, String total, String percent);

  /// Routine streak.
  ///
  /// In tr, this message translates to:
  /// **'seri {days}'**
  String statsStreak(String days);

  /// Workout empty text.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kayıtlı spor seti yok'**
  String get statsWorkoutNone;

  /// Workout chart title.
  ///
  /// In tr, this message translates to:
  /// **'{name}: en ağır {weight} kg'**
  String statsWorkoutTop(String name, String weight);

  /// Statistics tab.
  ///
  /// In tr, this message translates to:
  /// **'Hafta'**
  String get statsTabWeek;

  /// Statistics section.
  ///
  /// In tr, this message translates to:
  /// **'Saat ısı haritası'**
  String get statsHeat;

  /// Statistics section.
  ///
  /// In tr, this message translates to:
  /// **'En çok ertelenenler'**
  String get statsPostponed;

  /// Postponed count.
  ///
  /// In tr, this message translates to:
  /// **'{count} kez'**
  String statsPostponedCount(String count);

  /// Statistics section.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta ve önceki hafta'**
  String get statsWeekCompare;

  /// Statistics label.
  ///
  /// In tr, this message translates to:
  /// **'Son 7 gün'**
  String get statsThisWeek;

  /// Statistics label.
  ///
  /// In tr, this message translates to:
  /// **'Önceki 7 gün'**
  String get statsPrevWeek;

  /// Check item frequency.
  ///
  /// In tr, this message translates to:
  /// **'yaklaşık {days} günde bir'**
  String statsCheckEvery(String days);

  /// Statistics button.
  ///
  /// In tr, this message translates to:
  /// **'İstatistiği CSV olarak aktar'**
  String get statsExportCsv;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlaştırma'**
  String get settingGamificationLevelTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Rozetlerden ödül dükkânına ne kadar oyun olsun'**
  String get settingGamificationLevelDescription;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get settingGamificationLevelOptionOff;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Hafif (seri, rozet)'**
  String get settingGamificationLevelOptionLight;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Orta (+ XP, seviye)'**
  String get settingGamificationLevelOptionMedium;

  /// Choice.
  ///
  /// In tr, this message translates to:
  /// **'Ağır (+ puan, ödül dükkânı)'**
  String get settingGamificationLevelOptionHeavy;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Konfeti'**
  String get settingGamificationConfettiTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Proje bitince küçük bir kutlama'**
  String get settingGamificationConfettiDescription;

  /// Badge name.
  ///
  /// In tr, this message translates to:
  /// **'İlk proje'**
  String get badgeFirstProject;

  /// Badge hint.
  ///
  /// In tr, this message translates to:
  /// **'Bir projeyi bitirdin'**
  String get badgeFirstProjectHint;

  /// Badge name.
  ///
  /// In tr, this message translates to:
  /// **'7 günlük seri'**
  String get badgeStreak7;

  /// Badge hint.
  ///
  /// In tr, this message translates to:
  /// **'Bir rutinde 7 gün üst üste'**
  String get badgeStreak7Hint;

  /// Badge name.
  ///
  /// In tr, this message translates to:
  /// **'100 görev'**
  String get badgeTasks100;

  /// Badge hint.
  ///
  /// In tr, this message translates to:
  /// **'100 görev tamamladın'**
  String get badgeTasks100Hint;

  /// Badge name.
  ///
  /// In tr, this message translates to:
  /// **'10 saat odak'**
  String get badgeFocus10h;

  /// Badge hint.
  ///
  /// In tr, this message translates to:
  /// **'Toplam 10 saat çalıştın'**
  String get badgeFocus10hHint;

  /// Snackbar when a badge is earned.
  ///
  /// In tr, this message translates to:
  /// **'Yeni rozet: {name}'**
  String badgeEarned(String name);

  /// Achievements screen title.
  ///
  /// In tr, this message translates to:
  /// **'Başarılar'**
  String get achievementsTitle;

  /// Achievements section.
  ///
  /// In tr, this message translates to:
  /// **'Rozetler'**
  String get achievementsBadges;

  /// Badge locked label.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kazanılmadı'**
  String get achievementsLocked;

  /// Achievements off text.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlaştırma kapalı. Ayarlar > Oyunlaştırma\'dan aç.'**
  String get achievementsOff;

  /// Achievements level.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {level}'**
  String achievementsLevel(Object level);

  /// Achievements XP bar text.
  ///
  /// In tr, this message translates to:
  /// **'{into} / {span} XP'**
  String achievementsXp(String into, String span);

  /// Achievements balance.
  ///
  /// In tr, this message translates to:
  /// **'{points} puan'**
  String achievementsPoints(Object points);

  /// Achievements section.
  ///
  /// In tr, this message translates to:
  /// **'Ödül dükkânı'**
  String get achievementsShop;

  /// Reward shop empty text.
  ///
  /// In tr, this message translates to:
  /// **'Kendi ödüllerini ekle: bir film, bir tatlı…'**
  String get achievementsShopEmpty;

  /// Reward buy button.
  ///
  /// In tr, this message translates to:
  /// **'Al ({cost})'**
  String achievementsBuy(String cost);

  /// Reward bought snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Aldın: {title}'**
  String achievementsBought(String title);

  /// Reward short snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Puanın yetmiyor'**
  String get achievementsShort;

  /// Reward add button.
  ///
  /// In tr, this message translates to:
  /// **'Ödül ekle'**
  String get achievementsAddReward;

  /// Reward field.
  ///
  /// In tr, this message translates to:
  /// **'Ödülün adı'**
  String get achievementsRewardTitle;

  /// Reward field.
  ///
  /// In tr, this message translates to:
  /// **'Kaç puan?'**
  String get achievementsRewardCost;

  /// Reward delete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get achievementsRemoveReward;

  /// Stats chip.
  ///
  /// In tr, this message translates to:
  /// **'Başarılar'**
  String get achievementsEntry;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Saf siyah (AMOLED)'**
  String get settingAppearanceAmoledTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Koyu modda arka plan tam siyah olur'**
  String get settingAppearanceAmoledDescription;

  /// Theme gallery screen title.
  ///
  /// In tr, this message translates to:
  /// **'Tema galerisi'**
  String get themeGalleryTitle;

  /// Button in the theme picker.
  ///
  /// In tr, this message translates to:
  /// **'Tema galerisi'**
  String get themeGalleryOpen;

  /// Sample header in the theme gallery.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get themeGallerySampleHeader;

  /// Sample task.
  ///
  /// In tr, this message translates to:
  /// **'Raporu yaz'**
  String get themeGallerySampleTask1;

  /// Sample task.
  ///
  /// In tr, this message translates to:
  /// **'Spor yap'**
  String get themeGallerySampleTask2;

  /// Sample task.
  ///
  /// In tr, this message translates to:
  /// **'Kitabı iade et'**
  String get themeGallerySampleTask3;

  /// Theme gallery button.
  ///
  /// In tr, this message translates to:
  /// **'Uygula'**
  String get themeGalleryApply;

  /// Theme gallery label.
  ///
  /// In tr, this message translates to:
  /// **'Uygulandı'**
  String get themeGalleryApplied;

  /// Settings tool.
  ///
  /// In tr, this message translates to:
  /// **'Tüm ayarları varsayılana dön'**
  String get settingsResetAll;

  /// Confirm title.
  ///
  /// In tr, this message translates to:
  /// **'Tüm ayarlar sıfırlansın mı?'**
  String get settingsResetAllConfirmTitle;

  /// Confirm text.
  ///
  /// In tr, this message translates to:
  /// **'Verilerine dokunulmaz; yalnız ayarlar varsayılana döner.'**
  String get settingsResetAllConfirmMessage;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar sıfırlandı'**
  String get settingsResetAllDone;

  /// Settings tool.
  ///
  /// In tr, this message translates to:
  /// **'Ayarları dışa aktar'**
  String get settingsExport;

  /// Settings tool.
  ///
  /// In tr, this message translates to:
  /// **'Ayarları içe aktar'**
  String get settingsImport;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'{count} ayar içe aktarıldı'**
  String settingsImported(String count);

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Bu dosya bir ayar dosyası değil'**
  String get settingsImportInvalid;

  /// Snackbar.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar kaydedildi'**
  String get settingsExported;

  /// Widget title.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get widgetTodayTitle;

  /// Widget title.
  ///
  /// In tr, this message translates to:
  /// **'Süre bütçesi'**
  String get widgetBudgetTitle;

  /// Widget title.
  ///
  /// In tr, this message translates to:
  /// **'Tempo'**
  String get widgetPaceTitle;

  /// Widget text.
  ///
  /// In tr, this message translates to:
  /// **'Tempo hedefi yok'**
  String get widgetPaceNone;

  /// Widget title.
  ///
  /// In tr, this message translates to:
  /// **'Rutinler'**
  String get widgetRoutinesTitle;

  /// Widget text.
  ///
  /// In tr, this message translates to:
  /// **'{done}/{total} tamam'**
  String widgetRoutinesText(String done, String total);

  /// Widget text.
  ///
  /// In tr, this message translates to:
  /// **'Şu an önerecek bir şey yok'**
  String get widgetSuggestNone;

  /// Widget text.
  ///
  /// In tr, this message translates to:
  /// **'{title} · {time}'**
  String widgetSuggestLine(String title, String time);

  /// Widget text.
  ///
  /// In tr, this message translates to:
  /// **'Bugün için iş yok'**
  String get widgetEmpty;

  /// Title of a task made from a shared picture.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşılan görsel'**
  String get shareImageTitle;

  /// Snackbar after a share.
  ///
  /// In tr, this message translates to:
  /// **'Inbox\'a eklendi: {title}'**
  String shareAdded(String title);

  /// Why the introduction asks for notifications.
  ///
  /// In tr, this message translates to:
  /// **'Plan ve hatırlatma bildirimleri ile zamanlayıcının canlı süresi için bildirim izni gerekir. İstemezsen atla; sonra Ayarlar → Bildirimler\'den açabilirsin.'**
  String get notifPermOnbBody;

  /// Shown once the permission is granted.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler açık.'**
  String get notifPermGranted;

  /// Settings row shown while notifications are off.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim izni'**
  String get notifPermRowTitle;

  /// Text of the settings row.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler kapalı; aşağıdaki ayarlar izin verene kadar etkisiz.'**
  String get notifPermRowBody;

  /// Strip on the Today screen.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim izni yok: plan bildirimleri gelmeyecek.'**
  String get notifPermBanner;

  /// Closes the strip on the Today screen.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get notifPermDismiss;

  /// Setting title.
  ///
  /// In tr, this message translates to:
  /// **'Yazı tipi'**
  String get settingAppearanceFontTitle;

  /// Setting description.
  ///
  /// In tr, this message translates to:
  /// **'Temanın kendi yazı tipi ya da senin seçtiğin.'**
  String get settingAppearanceFontDescription;

  /// Font option.
  ///
  /// In tr, this message translates to:
  /// **'Tema varsayılanı'**
  String get settingAppearanceFontOptionTheme;

  /// Font option.
  ///
  /// In tr, this message translates to:
  /// **'Inter'**
  String get settingAppearanceFontOptionInter;

  /// Font option.
  ///
  /// In tr, this message translates to:
  /// **'Manrope'**
  String get settingAppearanceFontOptionManrope;

  /// Font option.
  ///
  /// In tr, this message translates to:
  /// **'Plus Jakarta Sans'**
  String get settingAppearanceFontOptionJakarta;

  /// Timer: keep the time, leave the job open.
  ///
  /// In tr, this message translates to:
  /// **'Bırak'**
  String get actionLeave;

  /// Timer: forget this session and start from zero.
  ///
  /// In tr, this message translates to:
  /// **'Baştan'**
  String get actionRestart;

  /// Open a closed job again.
  ///
  /// In tr, this message translates to:
  /// **'Geri aç'**
  String get actionReopen;

  /// Snackbar after Bitir.
  ///
  /// In tr, this message translates to:
  /// **'«{title}» bitti'**
  String timerFinished(String title);

  /// Snackbar after Bırak.
  ///
  /// In tr, this message translates to:
  /// **'{time} kaydedildi, iş açık'**
  String timerLeft(String time);

  /// Snackbar after Bırak under a minute.
  ///
  /// In tr, this message translates to:
  /// **'1 dakikadan kısa, kaydedilmedi'**
  String get timerLeftShort;

  /// Snackbar after Baştan.
  ///
  /// In tr, this message translates to:
  /// **'Baştan başladı'**
  String get timerRestarted;

  /// Stepped routine: skipped today.
  ///
  /// In tr, this message translates to:
  /// **'Bugün atlandı'**
  String get runSkippedTitle;

  /// Stepped routine: nothing left to do.
  ///
  /// In tr, this message translates to:
  /// **'Bütün adımlar bitti.'**
  String get runAllStepsDone;

  /// Snackbar after skipping several routines.
  ///
  /// In tr, this message translates to:
  /// **'{count} rutin atlandı'**
  String routinesSkippedAll(int count);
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
