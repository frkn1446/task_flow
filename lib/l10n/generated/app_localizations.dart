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
