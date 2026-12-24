// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'task_flow';

  @override
  String get settingsGroupAppearance => 'Görünüm';

  @override
  String get settingsGroupToday => 'Bugün ekranı';

  @override
  String get settingsGroupTasks => 'Görevler';

  @override
  String get settingsGroupTimeAndBudget => 'Zaman ve bütçe';

  @override
  String get settingsGroupTimer => 'Zamanlayıcı';

  @override
  String get settingsGroupNotifications => 'Bildirimler';

  @override
  String get settingsGroupRoutines => 'Rutinler';

  @override
  String get settingsGroupGamification => 'Oyunlaştırma';

  @override
  String get settingsGroupDevice => 'Cihaz';

  @override
  String get settingsGroupData => 'Veri';

  @override
  String get settingsGroupDesktop => 'Masaüstü';

  @override
  String get settingAppearanceThemeTitle => 'Tema';

  @override
  String get settingAppearanceThemeDescription => 'Uygulamanın görünüm teması';

  @override
  String get settingAppearanceThemeOptionSade => 'Sade';

  @override
  String get settingAppearanceThemeOptionBelge => 'Belge';

  @override
  String get settingAppearanceThemeOptionGece => 'Gece';

  @override
  String get settingAppearanceThemeOptionAkis => 'Akış';

  @override
  String get settingAppearanceThemeOptionPastel => 'Pastel';

  @override
  String get settingAppearanceModeTitle => 'Açık / koyu';

  @override
  String get settingAppearanceModeDescription => 'Sistemi izle ya da elle seç';

  @override
  String get settingAppearanceModeOptionSystem => 'Sistem';

  @override
  String get settingAppearanceModeOptionLight => 'Açık';

  @override
  String get settingAppearanceModeOptionDark => 'Koyu';

  @override
  String get settingAppearanceDensityTitle => 'Yoğunluk';

  @override
  String get settingAppearanceDensityDescription =>
      'Listelerdeki boşluk miktarı';

  @override
  String get settingAppearanceDensityOptionComfortable => 'Rahat';

  @override
  String get settingAppearanceDensityOptionCompact => 'Sıkı';

  @override
  String get settingAppearanceCornersTitle => 'Köşe yuvarlaklığı';

  @override
  String get settingAppearanceCornersDescription =>
      'Kartların ve düğmelerin köşeleri';

  @override
  String get settingAppearanceCornersOptionTheme => 'Tema varsayılanı';

  @override
  String get settingAppearanceCornersOptionSharp => 'Keskin';

  @override
  String get settingAppearanceCornersOptionRound => 'Yuvarlak';

  @override
  String get settingAppearanceListStyleTitle => 'Liste stili';

  @override
  String get settingAppearanceListStyleDescription =>
      'Satırlar çizgiyle mi, kartla mı ayrılsın';

  @override
  String get settingAppearanceListStyleOptionTheme => 'Tema varsayılanı';

  @override
  String get settingAppearanceListStyleOptionLines => 'Çizgili';

  @override
  String get settingAppearanceListStyleOptionCards => 'Kartlı';

  @override
  String get settingTimeWeekStartTitle => 'Hafta başlangıcı';

  @override
  String get settingTimeWeekStartDescription =>
      'Takvimin ilk sütunu; haftalık hesaplar pazartesiden sayılır';

  @override
  String get settingTimeWeekStartOptionMonday => 'Pazartesi';

  @override
  String get settingTimeWeekStartOptionSunday => 'Pazar';

  @override
  String get settingTimeClockTitle => 'Saat biçimi';

  @override
  String get settingTimeClockDescription => 'Saatlerin yazılışı';

  @override
  String get settingTimeClockOptionH24 => '24 saat';

  @override
  String get settingTimeClockOptionH12 => '12 saat';

  @override
  String timeAm(String time) {
    return 'ÖÖ $time';
  }

  @override
  String timePm(String time) {
    return 'ÖS $time';
  }

  @override
  String get settingTimeDayStartTitle => 'Gün başlangıcı';

  @override
  String get settingTimeDayStartDescription =>
      'Yeni gün bu saatte başlar; öncesi önceki günün sayılır';

  @override
  String get settingTasksDefaultDurationTitle => 'Varsayılan süre';

  @override
  String get settingTasksDefaultDurationDescription =>
      'Süresi girilmeyen görevlerde kullanılır';

  @override
  String get tabToday => 'Bugün';

  @override
  String get tabCalendar => 'Takvim';

  @override
  String get tabProjects => 'Projeler';

  @override
  String get tabStats => 'İstatistik';

  @override
  String get tabSettings => 'Ayarlar';

  @override
  String get placeholderComingSoon => 'Bu ekran sonraki aşamalarda gelecek.';

  @override
  String get screenTimerTitle => 'Zamanlayıcı';

  @override
  String get screenSuggestTitle => 'Şimdi ne yapsam?';

  @override
  String get screenTaskTitle => 'Görev';

  @override
  String get addButtonLabel => 'Ekle';

  @override
  String get actionUndo => 'Geri al';

  @override
  String get actionCancel => 'Vazgeç';

  @override
  String get actionConfirm => 'Tamam';

  @override
  String get actionClose => 'Kapat';

  @override
  String get sheetHandleLabel => 'Sayfayı kapatmak için aşağı kaydır';

  @override
  String get emptyStateDefaultTitle => 'Burada henüz bir şey yok';

  @override
  String get settingsSearchHint => 'Ayarlarda ara';

  @override
  String get settingsSearchEmpty => 'Aramanla eşleşen ayar yok';

  @override
  String get settingsResetToDefault => 'Varsayılana dön';

  @override
  String get settingsResetDone => 'Varsayılana döndü';

  @override
  String get settingsOn => 'Açık';

  @override
  String get settingsOff => 'Kapalı';

  @override
  String get quickAddTitle => 'Hızlı ekle';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsStepperDecrease => 'Azalt';

  @override
  String get settingsStepperIncrease => 'Artır';

  @override
  String get settingsSearchClear => 'Aramayı temizle';

  @override
  String get priorityHigh => 'Yüksek';

  @override
  String get priorityMedium => 'Orta';

  @override
  String get priorityLow => 'Düşük';

  @override
  String get taskStatusSkipped => 'Atlandı';

  @override
  String get taskStatusWaiting => 'Beklemede';

  @override
  String get actionStart => 'Başlat';

  @override
  String get actionPause => 'Duraklat';

  @override
  String get actionResume => 'Devam';

  @override
  String get checklistDone => 'Yaptım';

  @override
  String get checklistNotNeeded => 'Gerek yok';

  @override
  String get nowWhatLabel => 'Şimdi ne yapsam?';

  @override
  String timerRemaining(String time) {
    return '$time kaldı';
  }

  @override
  String budgetPlanned(String duration) {
    return '$duration planlandı';
  }

  @override
  String budgetAvailable(String duration) {
    return '$duration kullanılabilir';
  }

  @override
  String budgetRoutines(String duration) {
    return 'Rutinler $duration';
  }

  @override
  String budgetTasks(String duration) {
    return 'İşler $duration';
  }

  @override
  String budgetFree(String duration) {
    return 'Boşta $duration';
  }

  @override
  String get budgetPlannedLabel => 'Planlanan';

  @override
  String get budgetAvailableLabel => 'Kullanılabilir';

  @override
  String get budgetFreeLabel => 'Boşta';

  @override
  String budgetPlannedShort(String duration) {
    return '$duration planlı';
  }

  @override
  String budgetAvailableFree(String available, String free) {
    return '$available kullanılabilir · $free boşta';
  }

  @override
  String budgetBarLine(String planned, String available, String free) {
    return '$planned / $available · $free boşta';
  }

  @override
  String get projectCollapse => 'Daralt';

  @override
  String get projectExpand => 'Aç';

  @override
  String get settingAppearanceTextScaleTitle => 'Metin boyutu';

  @override
  String get settingAppearanceTextScaleDescription =>
      'Sistem yazı boyutunun üstüne uygulanır';

  @override
  String get settingAppearanceAccentTitle => 'Vurgu rengi';

  @override
  String get settingAppearanceAccentDescription =>
      'Temanın dört rengi arasından seç';

  @override
  String get settingAppearanceHighContrastTitle => 'Yüksek kontrast';

  @override
  String get settingAppearanceHighContrastDescription =>
      'Daha koyu metin ve belirgin çizgiler';

  @override
  String get themePickerTitle => 'Tema seç';

  @override
  String get settingsGallery => 'Bileşen galerisi';

  @override
  String get galleryTitle => 'Bileşen galerisi';

  @override
  String get gallerySampleTask1 => 'Literatür tablosunu doldur';

  @override
  String get gallerySampleTask2 => 'Spor — Göğüs günü';

  @override
  String get gallerySampleTask3 => 'Yöntem bölümü taslağı';

  @override
  String get gallerySampleTask4 => 'Sınıflandırmayı doğrula';

  @override
  String get gallerySampleRoutine => 'Sabah rutini';

  @override
  String get gallerySampleChecklist => 'Tıraş';

  @override
  String get gallerySampleProject1 => 'Tez';

  @override
  String get gallerySampleProject2 => 'Gold AI';

  @override
  String get gallerySampleProjectMeta => 'Bugün 3 / 10 sayfa · 12 gün';

  @override
  String gallerySampleRunning(String project) {
    return '$project · çalışıyor';
  }

  @override
  String get gallerySectionTasks => 'Görev satırları';

  @override
  String get gallerySectionProjects => 'Proje başlıkları';

  @override
  String get gallerySectionChecks => 'Kontrol maddeleri';

  @override
  String get gallerySectionTimer => 'Zamanlayıcı';

  @override
  String get gallerySectionBudget => 'Günlük bütçe';

  @override
  String get gallerySectionButtons => 'Düğmeler ve çipler';

  @override
  String get gallerySectionNavigation => 'Gezinme';

  @override
  String get gallerySectionIcons => 'İkonlar';

  @override
  String get gallerySectionEmpty => 'Boş durum';

  @override
  String get galleryThemeLabel => 'Tema';

  @override
  String get galleryDarkLabel => 'Koyu';

  @override
  String get projectsNew => 'Yeni proje';

  @override
  String get projectsSort => 'Sırala';

  @override
  String get projectsSortDone => 'Bitti';

  @override
  String get projectsEmptyTitle => 'Henüz proje yok';

  @override
  String get projectsEmptyMessage =>
      'Bir proje ekle; adımlarını sonra eklersin.';

  @override
  String get projectGroupActive => 'Aktif';

  @override
  String get projectGroupOnHold => 'Beklemede';

  @override
  String get projectGroupSomeday => 'Bir gün';

  @override
  String get projectGroupPool => 'Vakit kalırsa';

  @override
  String get projectGroupArchived => 'Arşiv';

  @override
  String get projectDueToday => 'Bugün bitiyor';

  @override
  String projectDueIn(int count) {
    return '$count gün kaldı';
  }

  @override
  String projectOverdue(int count) {
    return '$count gün gecikti';
  }

  @override
  String projectDateShort(int day, String month) {
    return '$day $month';
  }

  @override
  String get projectPickNext => 'Sıradaki';

  @override
  String get projectPickRandom => 'Rastgele';

  @override
  String get projectTypeSequential => 'Sıralı';

  @override
  String get projectTypeParallel => 'Serbest';

  @override
  String get projectTypePool => 'Havuz';

  @override
  String get projectNoTasks => 'Henüz görev yok';

  @override
  String get projectRestoreFromArchive => 'Arşivden çıkar';

  @override
  String get projectDragHandle => 'Sürükleyerek sırala';

  @override
  String get projectCreateTitle => 'Yeni proje';

  @override
  String get projectNameLabel => 'Ad';

  @override
  String get projectNameHint => 'Proje adı';

  @override
  String get projectNameRequired => 'Bir ad yazman gerekiyor';

  @override
  String get projectCreateAction => 'Oluştur';

  @override
  String get projectTypeLabel => 'Tür';

  @override
  String get projectEditTitle => 'Projeyi düzenle';

  @override
  String get projectDescriptionLabel => 'Açıklama';

  @override
  String get projectCategoryLabel => 'Kategori';

  @override
  String get projectColorLabel => 'Renk';

  @override
  String projectColorOption(int number) {
    return 'Renk $number';
  }

  @override
  String get projectEmojiLabel => 'Emoji';

  @override
  String get projectStatusLabel => 'Durum';

  @override
  String get projectDeadlineLabel => 'Son tarih';

  @override
  String get projectDeadlineNone => 'Yok';

  @override
  String get projectTargetTitle => 'Tempo hedefi';

  @override
  String get projectTargetUnitLabel => 'Birim (sayfa, soru…)';

  @override
  String get projectTargetTotalLabel => 'Toplam miktar';

  @override
  String get projectTargetInvalid => 'Geçerli bir sayı yaz';

  @override
  String get projectPoolPickLabel => 'Seçim';

  @override
  String get projectSave => 'Kaydet';

  @override
  String get projectDelete => 'Projeyi sil';

  @override
  String get projectDeleteConfirmTitle => 'Proje silinsin mi?';

  @override
  String get projectDeleteConfirmMessage =>
      'Çöp kutusuna taşınır; 30 gün içinde geri alabilirsin.';

  @override
  String get projectDeleted => 'Proje silindi';

  @override
  String get projectNotFound => 'Bu proje artık yok';

  @override
  String get datePickerTitle => 'Tarih seç';

  @override
  String get datePickerClear => 'Temizle';

  @override
  String get datePickerToday => 'Bugün';

  @override
  String get datePickerPrevMonth => 'Önceki ay';

  @override
  String get datePickerNextMonth => 'Sonraki ay';

  @override
  String monthName(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Ocak',
      '2': 'Şubat',
      '3': 'Mart',
      '4': 'Nisan',
      '5': 'Mayıs',
      '6': 'Haziran',
      '7': 'Temmuz',
      '8': 'Ağustos',
      '9': 'Eylül',
      '10': 'Ekim',
      '11': 'Kasım',
      '12': 'Aralık',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String weekdayShort(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': 'Pzt',
      '2': 'Sal',
      '3': 'Çar',
      '4': 'Per',
      '5': 'Cum',
      '6': 'Cmt',
      '7': 'Paz',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get actionBack => 'Geri';

  @override
  String get gallerySectionForm => 'Form alanları';

  @override
  String get settingTodayUpcomingModeTitle => 'Sıradakilerin görünümü';

  @override
  String get settingTodayUpcomingModeDescription =>
      'Sıralı projede aktif işten sonrakiler';

  @override
  String get settingTodayUpcomingModeOptionFaded => 'Aktif + soluk + N';

  @override
  String get settingTodayUpcomingModeOptionCompact => 'Yalnız aktif + N';

  @override
  String get settingTodayUpcomingModeOptionAll => 'Hepsi soluk';

  @override
  String get settingTodayDimmedCountTitle => 'Soluk iş sayısı';

  @override
  String get settingTodayDimmedCountDescription =>
      'Aktif işten sonra kaç iş soluk görünür';

  @override
  String get settingTodayRowTapTitle => 'Satıra dokunma';

  @override
  String get settingTodayRowTapDescription => 'Bir göreve dokununca ne olsun';

  @override
  String get settingTodayRowTapOptionDetail => 'Ayrıntıyı aç';

  @override
  String get settingTodayRowTapOptionStart => 'Doğrudan başlat';

  @override
  String get settingTodaySwipeRightTitle => 'Sağa kaydır';

  @override
  String get settingTodaySwipeRightDescription => 'Bir görevi sağa kaydırınca';

  @override
  String get settingTodaySwipeRightOptionComplete => 'Tamamla';

  @override
  String get settingTodaySwipeRightOptionPostpone => 'Ertele';

  @override
  String get settingTodaySwipeRightOptionNone => 'Hiçbir şey';

  @override
  String get settingTodaySwipeLeftTitle => 'Sola kaydır';

  @override
  String get settingTodaySwipeLeftDescription => 'Bir görevi sola kaydırınca';

  @override
  String get settingTodaySwipeLeftOptionComplete => 'Tamamla';

  @override
  String get settingTodaySwipeLeftOptionPostpone => 'Ertele';

  @override
  String get settingTodaySwipeLeftOptionNone => 'Hiçbir şey';

  @override
  String get settingAppearanceHapticsTitle => 'Titreşim';

  @override
  String get settingAppearanceHapticsDescription =>
      'Bir görevi bitirince kısa titreşim';

  @override
  String get settingTasksShrinkPhotosTitle => 'Fotoğrafları küçült';

  @override
  String get settingTasksShrinkPhotosDescription =>
      'Eklenen fotoğrafların uzun kenarı 1920 pikseli geçmesin';

  @override
  String get fieldAttachments => 'Ek';

  @override
  String get attachmentAdd => 'Ek ekle';

  @override
  String get attachmentCamera => 'Kamera';

  @override
  String get attachmentGallery => 'Galeri';

  @override
  String get attachmentFile => 'Dosya seç';

  @override
  String get attachmentAddFailed => 'Ek eklenemedi';

  @override
  String get attachmentDeleted => 'Ek silindi';

  @override
  String get attachmentOpenExternal => 'Başka uygulamada aç';

  @override
  String get attachmentOpenFailed => 'Bu dosyayı açabilecek bir uygulama yok';

  @override
  String get attachmentDelete => 'Eki sil';

  @override
  String get attachmentMissingTitle => 'Dosya bulunamadı';

  @override
  String get attachmentMissingHint =>
      'Dosya cihazda yok. Yeniden ekleyebilirsin.';

  @override
  String get attachmentReattach => 'Yeniden ekle';

  @override
  String attachmentTileLabel(String name) {
    return 'Ek: $name';
  }

  @override
  String get attachmentViewerTitle => 'Ek';

  @override
  String get attachmentNotFound => 'Bu ek bulunamadı';

  @override
  String get linkCopiedNoBrowser => 'Tarayıcı bulunamadı, bağlantı kopyalandı';

  @override
  String get settingTasksPrioritySystemTitle => 'Öncelik sistemi';

  @override
  String get settingTasksPrioritySystemDescription =>
      'Önceliğin nasıl gösterileceği';

  @override
  String get settingTasksPrioritySystemOptionThree => '3 seviye';

  @override
  String get settingTasksPrioritySystemOptionFour => '4 seviye';

  @override
  String get settingTasksPrioritySystemOptionEisenhower => 'Eisenhower';

  @override
  String get projectMenu => 'Proje menüsü';

  @override
  String get projectMenuEdit => 'Projeyi düzenle';

  @override
  String get projectMenuEditTasks => 'Görevleri düzenle';

  @override
  String projectFlowFacts(int done, int total) {
    return '$done/$total görev';
  }

  @override
  String projectFlowFactsLeft(int done, int total, String remaining) {
    return '$done/$total görev · $remaining kalan';
  }

  @override
  String flowMoreCount(int count) {
    return '+$count daha';
  }

  @override
  String get flowWaitingTitle => 'Beklemede';

  @override
  String flowCompletedCount(int count) {
    return '$count tamamlandı';
  }

  @override
  String get taskListEmpty => 'Henüz görev yok';

  @override
  String get taskAddLabel => 'Yeni görev';

  @override
  String get taskAddHint => 'Görev adı yaz, Enter\'a bas';

  @override
  String get taskAddAction => 'Ekle';

  @override
  String get taskCompleted => 'Görev tamamlandı';

  @override
  String get taskSkipped => 'Görev atlandı';

  @override
  String taskPostponed(String date) {
    return 'Ertelendi: $date';
  }

  @override
  String get taskDeleted => 'Görev silindi';

  @override
  String tasksDeleted(int count) {
    return '$count görev silindi';
  }

  @override
  String get taskStartSoon => 'Zamanlayıcı yakında bağlanacak';

  @override
  String get taskActionOpen => 'Ayrıntıyı aç';

  @override
  String get taskActionSkip => 'Atla';

  @override
  String get taskActionWait => 'Beklemeye al';

  @override
  String get taskActionResume => 'Devam ettir';

  @override
  String get taskActionPostpone => 'Ertele…';

  @override
  String get taskActionDelete => 'Sil';

  @override
  String get actionComplete => 'Tamamla';

  @override
  String get actionPostpone => 'Ertele';

  @override
  String get postponeTitle => 'Ne zamana ertelensin?';

  @override
  String get postponeTomorrow => 'Yarın';

  @override
  String get postponeWeekend => 'Hafta sonu';

  @override
  String get postponeNextWeek => 'Haftaya (Pazartesi)';

  @override
  String get postponePick => 'Tarih seç…';

  @override
  String get durationSheetTitle => 'Süre';

  @override
  String get durationClear => 'Süreyi kaldır';

  @override
  String durationDefault(int minutes) {
    return 'Varsayılan ($minutes dk)';
  }

  @override
  String get editDone => 'Bitti';

  @override
  String editSelectedCount(int count) {
    return '$count seçili';
  }

  @override
  String get editDuration => 'Süre';

  @override
  String get editDelete => 'Sil';

  @override
  String get taskNotFound => 'Bu görev artık yok';

  @override
  String get taskDetailTitle => 'Görev';

  @override
  String get taskMenu => 'Görev menüsü';

  @override
  String get taskToggleDone => 'Tamamlandı olarak işaretle';

  @override
  String get taskTitleLabel => 'Başlık';

  @override
  String get taskTitleRequired => 'Başlık boş olamaz';

  @override
  String get taskRepeatable => 'Yapılınca havuzun sonuna git';

  @override
  String get addFieldTitle => 'Alan ekle';

  @override
  String get fieldDuration => 'Süre';

  @override
  String get fieldNotes => 'Not';

  @override
  String get fieldChecklist => 'Alt adımlar';

  @override
  String get fieldPriority => 'Öncelik';

  @override
  String get fieldDeadline => 'Son tarih';

  @override
  String get fieldPlanned => 'Planlanan gün';

  @override
  String get fieldTags => 'Etiket';

  @override
  String get fieldEnergy => 'Enerji';

  @override
  String get fieldContext => 'Bağlam';

  @override
  String get fieldAppearance => 'Renk / emoji';

  @override
  String get fieldUrl => 'Bağlantı';

  @override
  String get fieldDevices => 'Cihazlar';

  @override
  String get fieldEmoji => 'Emoji';

  @override
  String fieldClear(String field) {
    return '$field alanını kaldır';
  }

  @override
  String get notesHint => 'Not yaz…';

  @override
  String get urlHint => 'https://…';

  @override
  String get linkCopied => 'Bağlantı kopyalandı';

  @override
  String get checklistAddHint => 'Alt adım ekle';

  @override
  String get checklistDeleteStep => 'Alt adımı sil';

  @override
  String get tagsAddHint => 'Etiket ekle';

  @override
  String get priorityUrgentImportant => 'Acil + önemli';

  @override
  String get priorityImportantOnly => 'Önemli, acil değil';

  @override
  String get priorityUrgentOnly => 'Acil, önemli değil';

  @override
  String get priorityNeither => 'İkisi de değil';

  @override
  String get energyLow => 'Düşük';

  @override
  String get energyMedium => 'Orta';

  @override
  String get energyHigh => 'Yüksek';

  @override
  String get contextPhone => 'Telefon';

  @override
  String get contextComputer => 'Bilgisayar';

  @override
  String get contextHome => 'Ev';

  @override
  String get contextOutside => 'Dışarı';

  @override
  String get devicePhone => 'Telefon';

  @override
  String get deviceTablet => 'Tablet';

  @override
  String get deviceDesktop => 'Masaüstü';

  @override
  String get deviceWeb => 'Web';

  @override
  String get deviceLocalOnly => 'Sadece bu cihaz';

  @override
  String get deviceLocalOnlyHint => 'Senkron edilmez; yalnız bu cihazda kalır';

  @override
  String get inboxTitle => 'Inbox';

  @override
  String inboxChip(int count) {
    return 'Inbox · $count';
  }

  @override
  String get inboxEmptyTitle => 'Inbox boş';

  @override
  String get inboxEmptyMessage =>
      'Aklına gelen işi + ile ekle; sonra bir projeye taşırsın.';

  @override
  String get inboxMove => 'Projeye taşı';

  @override
  String get inboxMoveTitle => 'Hangi projeye?';

  @override
  String get inboxMoveEmpty => 'Önce bir proje oluştur.';

  @override
  String inboxMoved(String project) {
    return '$project projesine taşındı';
  }

  @override
  String get inboxBulkAdd => 'Toplu ekle';

  @override
  String get quickAddFieldLabel => 'Ne yapılacak?';

  @override
  String get quickAddFieldHint => 'Görev adı yaz';

  @override
  String get quickAddNameRequired => 'Bir ad yaz';

  @override
  String get quickAddDuration => 'Süre';

  @override
  String get quickAddProject => 'Proje';

  @override
  String get quickAddDate => 'Tarih';

  @override
  String get quickAddPriority => 'Öncelik';

  @override
  String get quickAddMore => 'Daha fazla';

  @override
  String get quickAddBulk => 'Toplu';

  @override
  String get quickAddAction => 'Ekle';

  @override
  String get quickAddProjectTitle => 'Nereye eklensin?';

  @override
  String get quickAddDateTitle => 'Ne zaman?';

  @override
  String get quickAddDateToday => 'Bugün';

  @override
  String get quickAddPriorityTitle => 'Öncelik';

  @override
  String get quickAddPriorityNone => 'Yok';

  @override
  String get quickAddAddedInbox => 'Inbox\'a eklendi';

  @override
  String quickAddAddedTo(String project) {
    return '$project projesine eklendi';
  }

  @override
  String get importTitle => 'Toplu ekle';

  @override
  String get importPasteLabel => 'Planı yapıştır';

  @override
  String get importPasteHint => '# Proje adı\n- Görev [25dk]\n  - Alt adım';

  @override
  String get importPasteFromClipboard => 'Panodan yapıştır';

  @override
  String get importCopyPrompt => 'AI için istem kopyala';

  @override
  String get importPromptCopied => 'İstem kopyalandı';

  @override
  String get importPrompt =>
      'Aşağıda anlatacağım işi, görev planlayıcıma yapıştırabileceğim bir liste olarak yaz. Yalnızca listeyi ver; açıklama, başlık veya kod bloğu ekleme.\n\nBiçim kuralları:\n- Her satır bir öğedir. Girinti 2 boşluktur.\n- Proje için satırın başına # koy: # Proje adı\n- Vakit kalırsa yapılacak maddelerin listesi (havuz) için başlığın sonuna [havuz] ekle: # Hobiler [havuz]\n- Görev: - Görev başlığı\n- Alt adım: görevin altına 2 boşluk girintili - Alt adım\n- Not: görevin altına 2 boşluk girintili > Not metni\n\nGörev başlığının sonuna, gerekiyorsa köşeli parantezli etiketler ekleyebilirsin:\n- Süre: [25dk] veya [1sa30dk]\n- Öncelik: [!yüksek], [!orta] veya [!düşük]\n- Miktar: [10 sayfa], [3 bölüm] gibi sayı ve birim\n- Son gün: [son:2026-12-20] (yıl-ay-gün)\n- Enerji: [enerji:düşük], [enerji:orta] veya [enerji:yüksek]\n- Bağlam: [bağlam:telefon], [bağlam:bilgisayar], [bağlam:ev] veya [bağlam:dışarı]\n- Tekrar eden havuz maddesi: [tekrar]\n\nHer göreve gerçekçi bir süre tahmini yaz. Görevleri yapılacakları sıraya diz. Alt adımları yalnızca gerçekten gerekliyse ekle.\n\nÖrnek:\n# Tez\n- Kaynakları tara [2sa] [!yüksek]\n  - Makaleleri indir\n  - Özet çıkar\n  > Önce son beş yıla bak\n- Giriş bölümünü yaz [10 sayfa] [son:2026-12-20]\n\nPlanlanacak iş:';

  @override
  String get importTargetLabel => 'Nereye eklensin?';

  @override
  String get importTargetHeadings => 'Metne göre';

  @override
  String get importTargetInbox => 'Inbox';

  @override
  String get importPreviewTitle => 'Önizleme';

  @override
  String get importPreviewEmpty => 'Yapıştırdığın metinde henüz görev yok.';

  @override
  String importSummary(int projects, int tasks, int steps) {
    return '$projects proje · $tasks görev · $steps alt adım';
  }

  @override
  String get importGroupInbox => 'Inbox';

  @override
  String get importGroupPool => 'Havuz';

  @override
  String get importHeadingsIgnored =>
      'Başlıklar kullanılmaz; her şey seçtiğin yere eklenir.';

  @override
  String importStepCount(int count) {
    return '$count alt adım';
  }

  @override
  String get importWarningsTitle => 'Dikkat';

  @override
  String importWarnBadDate(int line, String text) {
    return 'Satır $line: $text geçerli bir tarih değil, metinde kaldı.';
  }

  @override
  String importWarnBadDuration(int line, String text) {
    return 'Satır $line: $text geçerli bir süre değil, metinde kaldı.';
  }

  @override
  String importWarnUnknownValue(int line, String text) {
    return 'Satır $line: $text tanınmadı, metinde kaldı.';
  }

  @override
  String importWarnDuplicateTag(int line, String text) {
    return 'Satır $line: $text ikinci kez yazılmış, metinde kaldı.';
  }

  @override
  String importWarnEmptyTitle(int line) {
    return 'Satır $line: başlığı olmayan öğe atlandı.';
  }

  @override
  String importWarnOrphanNote(int line, String text) {
    return 'Satır $line: bir göreve bağlanamayan not atlandı: $text';
  }

  @override
  String importWarnEmptyHeading(int line) {
    return 'Satır $line: adı olmayan başlık atlandı.';
  }

  @override
  String get importConfirm => 'Ekle';

  @override
  String importDone(int tasks) {
    return '$tasks görev eklendi';
  }

  @override
  String get projectMenuBulkAdd => 'Toplu ekle';

  @override
  String get routinesNew => 'Yeni rutin';

  @override
  String get routineNameLabel => 'Ad';

  @override
  String get routineNameHint => 'Örn. Sabah rutini';

  @override
  String get routineNameRequired => 'Ad boş olamaz';

  @override
  String get routineKindLabel => 'Tür';

  @override
  String get routineKindSingle => 'Tekil iş';

  @override
  String get routineKindChain => 'Zincir';

  @override
  String get routineKindCheck => 'Kontrol';

  @override
  String get routineKindWorkout => 'Spor';

  @override
  String get routineKindHintSingle => 'Her tekrarda tek bir iş';

  @override
  String get routineKindHintChain => 'Adım adım yapılan iş';

  @override
  String get routineKindHintCheck =>
      '«Yaptım» ya da «Gerek yok» demekle kapanan madde';

  @override
  String get routineKindHintWorkout => 'Hareketler ve setlerle spor programı';

  @override
  String get routineCreate => 'Oluştur';

  @override
  String get routineEditTitle => 'Rutini düzenle';

  @override
  String get routineNotFound => 'Rutin bulunamadı';

  @override
  String get routineEmojiLabel => 'Emoji';

  @override
  String get routineColorLabel => 'Renk';

  @override
  String routineColorOption(int number) {
    return '$number. renk';
  }

  @override
  String get routineNotesLabel => 'Not';

  @override
  String get routineRepeatTitle => 'Tekrar';

  @override
  String get routineRuleLabel => 'Kural';

  @override
  String get ruleDaily => 'Her gün';

  @override
  String get ruleWeekdays => 'Hafta içi';

  @override
  String get ruleWeekends => 'Hafta sonu';

  @override
  String get ruleWeekly => 'Belirli günler';

  @override
  String get ruleEveryNDays => 'N günde bir';

  @override
  String get ruleMonthlyDay => 'Ayın günü';

  @override
  String get ruleTimesPerWeek => 'Haftada N kez';

  @override
  String get ruleDaysLabel => 'Günler';

  @override
  String get ruleEveryNLabel => 'Kaç günde bir?';

  @override
  String get ruleMonthDayLabel => 'Ayın kaçı? (kısa aylarda ayın son günü)';

  @override
  String get ruleCountLabel => 'Haftada kaç kez?';

  @override
  String get ruleNumberInvalid => 'Geçerli bir sayı yaz';

  @override
  String get ruleWeeklyNeedsDay => 'En az bir gün seç';

  @override
  String ruleSummaryEveryNDays(int n) {
    return '$n günde bir';
  }

  @override
  String ruleSummaryMonthlyDay(int day) {
    return 'Her ayın $day. günü';
  }

  @override
  String get ruleSummaryMonthlyLast => 'Her ayın son günü';

  @override
  String ruleSummaryTimesPerWeek(int count) {
    return 'Haftada $count kez';
  }

  @override
  String get routineStartLabel => 'Başlangıç';

  @override
  String get routineEndLabel => 'Bitiş';

  @override
  String get routineEndNone => 'Süresiz';

  @override
  String get routineTimeLabel => 'Zaman';

  @override
  String get timeModeNone => 'Gün içinde';

  @override
  String get timeModeDayPart => 'Gün dilimi';

  @override
  String get timeModeExact => 'Kesin saat';

  @override
  String get dayPartMorning => 'Sabah';

  @override
  String get dayPartNoon => 'Öğle';

  @override
  String get dayPartEvening => 'Akşam';

  @override
  String get dayPartNight => 'Gece';

  @override
  String get routineExactTimeLabel => 'Saat (SS:DD)';

  @override
  String get routineExactTimeInvalid => 'Saati 07:30 gibi yaz';

  @override
  String get routineEstimateLabel => 'Süre (dk)';

  @override
  String get routineEstimateInvalid => 'Geçerli bir süre yaz';

  @override
  String get routineEstimateFromSteps => 'Süre adımlardan hesaplanır';

  @override
  String get routinePriorityLabel => 'Öncelik';

  @override
  String get routinePriorityNone => 'Yok';

  @override
  String get routineProjectLabel => 'Proje (tekrarlı proje işi)';

  @override
  String get routineProjectNone => 'Proje yok';

  @override
  String get routineBehaviourTitle => 'Davranış';

  @override
  String get routineAdvanceLabel => 'Adım geçişi';

  @override
  String get routineAdvanceManual => 'Ben tamam deyince';

  @override
  String get routineAdvanceAuto => 'Süre bitince otomatik';

  @override
  String get routineCarryOver => 'Yapılmazsa ertesi güne devret';

  @override
  String get routineContinueOnLocked => 'Kilitli günde de devam et';

  @override
  String get routineRemind => 'Başlangıçta hatırlat';

  @override
  String get routineActive => 'Etkin';

  @override
  String get routineStepsTitle => 'Adımlar';

  @override
  String get routineStepAdd => 'Adım ekle';

  @override
  String get routineStepsEmpty => 'Henüz adım yok';

  @override
  String get routineStepTitleLabel => 'Adım adı';

  @override
  String get routineStepDurationLabel => 'Süre (dk)';

  @override
  String get routineStepSetsLabel => 'Set';

  @override
  String get routineStepRepsLabel => 'Tekrar';

  @override
  String get routineStepWeightLabel => 'Ağırlık (kg)';

  @override
  String get routineStepRestLabel => 'Dinlenme (sn)';

  @override
  String get routineStepDaysLabel => 'Günler';

  @override
  String get routineStepNumberInvalid => 'Geçerli bir sayı yaz';

  @override
  String get routineStepSave => 'Kaydet';

  @override
  String get routineStepDelete => 'Adımı sil';

  @override
  String get routineStepMoveUp => 'Yukarı taşı';

  @override
  String get routineStepMoveDown => 'Aşağı taşı';

  @override
  String get routineStepEdit => 'Adımı düzenle';

  @override
  String get routineSave => 'Kaydet';

  @override
  String get routineDelete => 'Rutini sil';

  @override
  String get routineDeleteConfirmTitle => 'Rutin silinsin mi?';

  @override
  String get routineDeleteConfirmMessage =>
      'Çöp kutusuna gider; geri alabilirsin.';

  @override
  String get routineDeleted => 'Rutin silindi';

  @override
  String get settingRoutinesAllowedMissesTitle => 'Seri affediciliği';

  @override
  String get settingRoutinesAllowedMissesDescription =>
      'Haftada bu kadar kaçırılan gün seriyi bozmaz';

  @override
  String get settingRoutinesDefaultAdvanceTitle => 'Varsayılan zincir geçişi';

  @override
  String get settingRoutinesDefaultAdvanceDescription =>
      'Yeni zincir rutinlerin adım geçişi';

  @override
  String get settingRoutinesDefaultAdvanceOptionManual => 'Ben tamam deyince';

  @override
  String get settingRoutinesDefaultAdvanceOptionAuto => 'Süre bitince otomatik';

  @override
  String get routineSaveTemplate => 'Şablon olarak kaydet';

  @override
  String get routineTemplateSaved => 'Şablon kaydedildi';

  @override
  String durationSeconds(int seconds) {
    return '$seconds sn';
  }

  @override
  String get tabRoutines => 'Rutinler';

  @override
  String get routinesEmptyTitle => 'Henüz rutin yok';

  @override
  String get routinesEmptyMessage =>
      'Her gün önüne gelmesini istediklerini buraya ekle.';

  @override
  String routinesProgress(int done, int total) {
    return 'Bugün $done/$total';
  }

  @override
  String get routinesFilterAll => 'Tümü';

  @override
  String get routineSectionAnytime => 'Gün içinde';

  @override
  String get routineSectionInactive => 'Pasif';

  @override
  String get routineStatusDue => 'Bugün';

  @override
  String get routineStatusCarried => 'Önceki günden';

  @override
  String get routineStatusDone => 'Yapıldı';

  @override
  String get routineStatusNotNeeded => 'Gerek yok';

  @override
  String get routineStatusSkipped => 'Atlandı';

  @override
  String get routineStatusMissed => 'Kaçırıldı';

  @override
  String get routineStatusPaused => 'Duraklatıldı';

  @override
  String get routineStatusInactive => 'Pasif';

  @override
  String routineStatusNext(String date) {
    return 'Sıradaki: $date';
  }

  @override
  String get routineStatusNone => 'Sıradaki gün yok';

  @override
  String get routineCheckDone => 'Yaptım';

  @override
  String get routineCheckNotNeeded => 'Gerek yok';

  @override
  String get routineStartRun => 'Başlat';

  @override
  String routineMarkedDone(String name) {
    return '«$name» yapıldı';
  }

  @override
  String routineMarkedNotNeeded(String name) {
    return '«$name»: gerek yok';
  }

  @override
  String routineMarkedSkipped(String name) {
    return '«$name» atlandı';
  }

  @override
  String get routinesPause => 'Duraklat';

  @override
  String get routinesFromTemplate => 'Şablondan ekle';

  @override
  String get routinePauseTitle => 'Rutinleri duraklat';

  @override
  String get routinePauseScopeLabel => 'Kapsam';

  @override
  String get routinePauseScopeAll => 'Tüm rutinler';

  @override
  String get routinePauseScopeOne => 'Tek rutin';

  @override
  String get routinePauseRoutineLabel => 'Rutin';

  @override
  String get routinePauseNeedRoutine => 'Bir rutin seç';

  @override
  String get routinePauseStart => 'Başlangıç';

  @override
  String get routinePauseEnd => 'Bitiş';

  @override
  String get routinePausePreset1 => '1 gün';

  @override
  String get routinePausePreset3 => '3 gün';

  @override
  String get routinePausePreset7 => '1 hafta';

  @override
  String get routinePauseNote => 'Not (isteğe bağlı)';

  @override
  String get routinePauseConfirm => 'Duraklat';

  @override
  String get routinePauseDone => 'Rutinler duraklatıldı';

  @override
  String get routinePauseTooFarBack => 'En fazla 7 gün geriye gidebilirsin';

  @override
  String get routinePauseEndBeforeStart => 'Bitiş, başlangıçtan önce olamaz';

  @override
  String get routinePauseEndAction => 'Bitir';

  @override
  String routinePauseSpan(String start, String end) {
    return '$start – $end';
  }

  @override
  String get tplMorningName => 'Sabah rutini';

  @override
  String get tplMorningSteps =>
      'Yatağı topla\nYüzünü yıka\nBir bardak su iç\nDişlerini fırçala\nGünün planına bak';

  @override
  String get tplEveningName => 'Akşam rutini';

  @override
  String get tplEveningSteps =>
      'Yarının planına bak\nÇantanı hazırla\nYüzünü yıka\nDişlerini fırçala\nTelefonu şarja tak';

  @override
  String get tplCleaningName => 'Haftalık temizlik';

  @override
  String get tplCleaningSteps =>
      'Çöpleri topla\nToz al\nSüpür\nBanyoyu temizle\nÇamaşırları ayır';

  @override
  String get tplFocusName => 'Çalışma bloğu';

  @override
  String get tplFocusSteps =>
      'Masayı hazırla\nOdaklı çalışma\nMola\nOdaklı çalışma\nGün sonu notu';

  @override
  String get tplWorkoutName => 'Spor — tam vücut';

  @override
  String get tplWorkoutSteps => 'Isınma\nSquat\nŞınav\nLunge\nPlank\nEsneme';

  @override
  String get routineTemplatesTitle => 'Şablondan ekle';

  @override
  String get routineTemplatesYours => 'Kendi şablonların';

  @override
  String get routineTemplatesBuiltin => 'Hazır şablonlar';

  @override
  String get routineTemplateDelete => 'Sil';

  @override
  String get routineTemplateDeleteTitle => 'Şablon silinsin mi?';

  @override
  String routineTemplateSteps(int count) {
    return '$count adım';
  }

  @override
  String streakDays(int count) {
    return '$count gün seri';
  }

  @override
  String streakWeeks(int count) {
    return '$count hafta seri';
  }

  @override
  String runPosition(int position, int total) {
    return '$position/$total';
  }

  @override
  String get runDone => 'Tamam';

  @override
  String get runSkip => 'Atla';

  @override
  String get runChangeDuration => 'Süre değiştir';

  @override
  String get runAddStep => 'Adım ekle';

  @override
  String runNext(String title) {
    return 'Sıradaki: $title';
  }

  @override
  String get runLastStep => 'Son adım';

  @override
  String get runExtraBadge => 'Bu seferlik';

  @override
  String get runNoLimit => 'Süre sınırı yok';

  @override
  String get runFinishedTitle => 'Rutin tamamlandı';

  @override
  String runFinishedMessage(String name) {
    return '«$name» bitti.';
  }

  @override
  String get runNoStepsToday => 'Bu rutinin bugün için adımı yok.';

  @override
  String get runClose => 'Kapat';

  @override
  String get runDurationTitle => 'Süreyi değiştir';

  @override
  String get runDurationLabel => 'Süre (dk)';

  @override
  String get runDurationInvalid => 'Geçerli bir süre yaz';

  @override
  String get runDurationSave => 'Kaydet';

  @override
  String get runExtraTitle => 'Bu seferlik adım';

  @override
  String get runExtraNameLabel => 'Adım adı';

  @override
  String get runExtraAdd => 'Ekle';

  @override
  String get projectRoutinesTitle => 'Tekrarlı işler';

  @override
  String get projectRoutinesAdd => 'Tekrarlı iş ekle';

  @override
  String get projectMenuSaveTemplate => 'Şablon olarak kaydet';

  @override
  String get projectTemplateSaved => 'Şablon kaydedildi';

  @override
  String get projectCreateFromTemplate => 'Şablondan başla';

  @override
  String get projectCreateNoTemplate => 'Boş proje';

  @override
  String get workoutSetsTitle => 'Setler';

  @override
  String workoutSetName(int n) {
    return 'Set $n';
  }

  @override
  String workoutValueWeighted(int reps, String weight) {
    return '$reps × $weight kg';
  }

  @override
  String workoutValueReps(int reps) {
    return '$reps tekrar';
  }

  @override
  String workoutTarget(String value) {
    return 'Hedef: $value';
  }

  @override
  String workoutLastTime(String value) {
    return 'Geçen sefer: $value';
  }

  @override
  String get workoutAddSet => 'Set ekle';

  @override
  String get workoutRemoveSet => 'Seti sil';

  @override
  String get workoutRepsRequired => 'Tekrar sayısı gerekli';

  @override
  String get workoutRestRunning => 'Dinlenme';

  @override
  String get workoutRestSkip => 'Dinlenmeyi atla';

  @override
  String get workoutRestOver => 'Dinlenme bitti';

  @override
  String get workoutHistory => 'Geçmiş';

  @override
  String workoutHistoryTitle(String name) {
    return 'Geçmiş: $name';
  }

  @override
  String get workoutHistoryEmpty => 'Henüz kayıtlı set yok';

  @override
  String workoutHistorySummary(String top, String volume) {
    return 'En ağır $top kg · toplam $volume kg';
  }

  @override
  String get workoutProgramTitle => 'Haftalık program';

  @override
  String get workoutProgramRestDay => 'Dinlenme günü';

  @override
  String get workoutProgramAdd => 'Hareket ekle';

  @override
  String workoutSetsReps(String sets, String reps) {
    return '$sets × $reps';
  }

  @override
  String workoutWeightKg(String weight) {
    return '$weight kg';
  }

  @override
  String workoutRestSec(int sec) {
    return '$sec sn dinlenme';
  }

  @override
  String weekdayLong(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': 'Pazartesi',
      '2': 'Salı',
      '3': 'Çarşamba',
      '4': 'Perşembe',
      '5': 'Cuma',
      '6': 'Cumartesi',
      '7': 'Pazar',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String todayHeaderDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String todayGreeting(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'Günaydın',
      'day': 'İyi günler',
      'evening': 'İyi akşamlar',
      'other': 'İyi geceler',
    });
    return '$_temp0';
  }

  @override
  String get todayWhatNow => 'Şimdi ne yapsam?';

  @override
  String get todayWhatNowSoon => 'Öneriler yakında geliyor';

  @override
  String todayCarryoverBanner(int count) {
    return 'Dünden kalanlar ($count)';
  }

  @override
  String get todaySectionRoutines => 'Rutinler';

  @override
  String get todaySectionChecks => 'Kontroller';

  @override
  String get todaySectionInbox => 'Inbox';

  @override
  String get todaySectionDone => 'Bugün tamamlananlar';

  @override
  String get todaySectionIfTime => 'Vakit kalırsa';

  @override
  String get todaySectionIfTimePlanDone =>
      'Bugünlük plan tamam — vaktin varsa:';

  @override
  String get todayEmptyTitle => 'Bugün için plan boş';

  @override
  String get todayEmptyMessage =>
      'Rutin, proje ya da Inbox işi eklediğinde burada görünür.';

  @override
  String get todayAnotherPick => 'Başka göster';

  @override
  String todayRemaining(String duration) {
    return '$duration kalan';
  }

  @override
  String get taskActionAddToToday => 'Bugün\'e ekle';

  @override
  String get taskActionRemoveFromToday => 'Bugünden çıkar';

  @override
  String get taskAddedToToday => 'Bugün\'e eklendi';

  @override
  String get taskRemovedFromToday => 'Bugünden çıkarıldı';

  @override
  String get carryoverTitle => 'Dünden kalanlar';

  @override
  String get carryoverMessage =>
      'Planlandığı günde yapılmamış işler. Her biri için bir şey seç.';

  @override
  String get carryoverCarry => 'Devret';

  @override
  String get carryoverPostpone => 'Ertele';

  @override
  String get carryoverDrop => 'Bırak';

  @override
  String get carryoverCarryAll => 'Hepsini devret';

  @override
  String carryoverPlannedOn(String date) {
    return '$date için planlanmıştı';
  }

  @override
  String get carryoverEmptyTitle => 'Dünden kalan iş yok';

  @override
  String get carryoverEmptyMessage => 'Her şey yerli yerinde.';

  @override
  String get carryoverCarried => 'Bugüne devredildi';

  @override
  String get carryoverDropped => 'Plan kaldırıldı';

  @override
  String carryoverCarriedAll(int count) {
    return '$count iş bugüne devredildi';
  }

  @override
  String get settingTodayIfTimeCountTitle => 'Vakit kalırsa sayısı';

  @override
  String get settingTodayIfTimeCountDescription =>
      'Bugün\'ün en altında kaç havuz işi görünsün (0 = gizli)';

  @override
  String get settingTodayIfTimeShowTitle => 'Vakit kalırsa ne zaman görünsün';

  @override
  String get settingTodayIfTimeShowDescription => 'Havuz işlerinin görünürlüğü';

  @override
  String get settingTodayIfTimeShowOptionAlways => 'Her zaman en altta';

  @override
  String get settingTodayIfTimeShowOptionAfterPlan => 'Yalnız plan bitince';

  @override
  String get settingTodayFreeFirstTitle => 'Serbest projelerin ilk işi';

  @override
  String get settingTodayFreeFirstDescription =>
      'Serbest projelerin ilk açık işi de Bugün\'de görünsün';

  @override
  String get todaySectionProjects => 'Projeler';

  @override
  String get settingTimerChimeTitle => 'Hatırlatma çanı';

  @override
  String get settingTimerChimeDescription =>
      'Çalışırken belirli aralıklarla hafif bir ses çalar';

  @override
  String get settingTimerChimeIntervalTitle => 'Çan aralığı';

  @override
  String get settingTimerChimeIntervalDescription => 'Çanlar arasındaki dakika';

  @override
  String get settingTimerAlertSoundTitle => 'Süre dolunca ses';

  @override
  String get settingTimerAlertSoundDescription =>
      'Süre dolduğunda bildirim sesi çalar';

  @override
  String get settingTimerVibrateTitle => 'Süre dolunca titreşim';

  @override
  String get settingTimerVibrateDescription => 'Süre dolduğunda telefon titrer';

  @override
  String get settingTimerPomodoroTitle => 'Pomodoro';

  @override
  String get settingTimerPomodoroDescription =>
      'Zamanlayıcı çalışma ve mola turlarıyla işler';

  @override
  String get settingTimerPomodoroWorkTitle => 'Pomodoro çalışma süresi';

  @override
  String get settingTimerPomodoroWorkDescription =>
      'Bir turda çalışılan dakika';

  @override
  String get settingTimerPomodoroBreakTitle => 'Pomodoro mola süresi';

  @override
  String get settingTimerPomodoroBreakDescription =>
      'Turlar arasındaki mola dakikası';

  @override
  String get settingTimerPomodoroRoundsTitle => 'Pomodoro tur sayısı';

  @override
  String get settingTimerPomodoroRoundsDescription =>
      'Bir oturumdaki çalışma turu';

  @override
  String get settingTimerSuggestNextTitle => 'Bitince sıradakini öner';

  @override
  String get settingTimerSuggestNextDescription =>
      'Zamanlayıcı bitince sıradaki işi başlatmayı önerir';

  @override
  String get settingTimerDndTitle => 'Rahatsız Etme';

  @override
  String get settingTimerDndDescription =>
      'Zamanlayıcı çalışırken Rahatsız Etme açılır (izin gerekir)';

  @override
  String get settingTimerLiveUpdateTitle => 'Canlı bildirim';

  @override
  String get settingTimerLiveUpdateDescription =>
      'Android 16\'da zamanlayıcı kilit ekranında ve durum çubuğunda canlı görünür';

  @override
  String get actionFinish => 'Bitir';

  @override
  String get actionPlusFive => '+5 dk';

  @override
  String get timerNotifPaused => 'Duraklatıldı';

  @override
  String get timerNotifOvertime => 'süre aştı';

  @override
  String get timerTimeUpTitle => 'Süre doldu';

  @override
  String timerTimeUpText(String title) {
    return '$title için planlanan süre bitti';
  }

  @override
  String get timerChimeText => 'Çalışmaya devam';

  @override
  String get timerFreeTitle => 'Serbest çalışma';

  @override
  String timerCaptionRunning(String where) {
    return '$where · çalışıyor';
  }

  @override
  String timerCaptionPaused(String where) {
    return '$where · duraklatıldı';
  }

  @override
  String timerOvertime(String time) {
    return '$time aştı';
  }

  @override
  String timerElapsed(String time) {
    return '$time çalışıldı';
  }

  @override
  String timerPlanned(String time) {
    return 'Planlanan $time';
  }

  @override
  String timerPomodoroRound(int round, int total) {
    return 'Tur $round / $total';
  }

  @override
  String get timerPomodoroBreak => 'Mola';

  @override
  String get timerPomodoroWork => 'Çalışma';

  @override
  String get timerNothingRunning => 'Çalışan zamanlayıcı yok';

  @override
  String get timerStartFree => 'Serbest zamanlayıcı başlat';

  @override
  String get timerOtherPaused => 'Duraklatılmış zamanlayıcılar';

  @override
  String get timerPermTitle => 'Bildirimlere izin ver';

  @override
  String get timerPermBody =>
      'Zamanlayıcı bildirimde canlı akar; uygulamayı kapatsan da duraklatabilir, bitirebilir ya da 5 dk ekleyebilirsin. Süre dolunca da seni uyarır.';

  @override
  String get timerPermAllow => 'İzin ver';

  @override
  String get timerPermLater => 'Şimdi değil';

  @override
  String get timerPermBanner =>
      'Bildirimler kapalı: zamanlayıcı yalnızca uygulama açıkken görünür.';

  @override
  String get timerPermOpenSettings => 'Ayarlar';

  @override
  String get timerSessionsTitle => 'Süre kayıtları';

  @override
  String get timerSessionsEmpty => 'Henüz süre kaydı yok';

  @override
  String timerSessionsTotal(String time) {
    return 'Toplam $time';
  }

  @override
  String get timerSessionManual => 'elle';

  @override
  String get timerSessionAdd => 'Süre ekle';

  @override
  String get timerSessionEdit => 'Süreyi düzenle';

  @override
  String get timerSessionStart => 'Başlangıç';

  @override
  String get timerSessionEnd => 'Bitiş';

  @override
  String get timerSessionSave => 'Kaydet';

  @override
  String get timerSessionDeleted => 'Süre kaydı silindi';

  @override
  String get timerAddedMinutes => 'Süre eklendi';

  @override
  String get timerForTask => 'Süre';

  @override
  String timerStartedFor(String title) {
    return '$title için başladı';
  }

  @override
  String get timerPomodoroPhaseChange => 'Pomodoro: faz değişti';

  @override
  String get settingTasksTrashDaysTitle => 'Çöp kutusu süresi';

  @override
  String get settingTasksTrashDaysDescription =>
      'Silinenler bu kadar gün geri yüklenebilir, sonra kalıcı silinir';

  @override
  String get trashTitle => 'Çöp kutusu';

  @override
  String get trashEmptyTitle => 'Çöp kutusu boş';

  @override
  String trashEmptyMessage(int days) {
    return 'Sildiğin her şey burada $days gün bekler.';
  }

  @override
  String get trashEmpty => 'Boşalt';

  @override
  String get trashEmptyConfirmTitle => 'Çöp kutusu boşaltılsın mı?';

  @override
  String trashEmptyConfirmMessage(int count) {
    return '$count öğe kalıcı olarak silinecek. Bu geri alınamaz.';
  }

  @override
  String get trashRestore => 'Geri yükle';

  @override
  String get trashPurge => 'Kalıcı sil';

  @override
  String get trashPurgeConfirmTitle => 'Kalıcı silinsin mi?';

  @override
  String trashPurgeConfirmMessage(String title) {
    return '\"$title\" geri getirilemez.';
  }

  @override
  String get trashRestored => 'Geri yüklendi';

  @override
  String trashDeletedAgo(String when) {
    return '$when silindi';
  }

  @override
  String get trashKindProject => 'Proje';

  @override
  String get trashKindTask => 'Görev';

  @override
  String get trashKindRoutine => 'Rutin';

  @override
  String get trashKindAttachment => 'Ek';

  @override
  String get trashKindChecklistItem => 'Alt adım';

  @override
  String trashDaysLeft(int days) {
    return '$days gün kaldı';
  }

  @override
  String get trashToday => 'bugün';

  @override
  String get trashYesterday => 'dün';

  @override
  String trashDaysAgo(int days) {
    return '$days gün önce';
  }

  @override
  String get settingsTools => 'Araçlar';

  @override
  String get settingsSearchLink => 'Ara';

  @override
  String get settingsLogbookLink => 'Geçmiş';

  @override
  String get settingsTrashLink => 'Çöp kutusu';

  @override
  String get searchTitle => 'Ara';

  @override
  String get searchHint => 'Görev, proje, rutin ve notlarda ara';

  @override
  String get searchEmptyTitle => 'Bir şey yaz ya da süz';

  @override
  String get searchEmptyMessage =>
      'Görevlerde, projelerde, rutinlerde ve notlarda arar.';

  @override
  String get searchNoResults => 'Eşleşen bir şey yok';

  @override
  String searchResultCount(int count) {
    return '$count sonuç';
  }

  @override
  String get searchKindTask => 'Görev';

  @override
  String get searchKindProject => 'Proje';

  @override
  String get searchKindRoutine => 'Rutin';

  @override
  String get searchKindChecklistItem => 'Alt adım';

  @override
  String get searchFilterStatusOpen => 'Açık';

  @override
  String get searchFilterStatusDone => 'Tamamlanan';

  @override
  String get searchFilterStatusWaiting => 'Beklemede';

  @override
  String searchFilterMaxMinutes(int minutes) {
    return '≤ $minutes dk';
  }

  @override
  String get searchFilterDueOverdue => 'Gecikmiş';

  @override
  String get searchFilterDueToday => 'Bugün bitiyor';

  @override
  String get searchFilterDueWeek => '7 gün içinde';

  @override
  String get searchFilterDueNone => 'Tarihsiz';

  @override
  String get searchFilterClear => 'Süzgeçleri temizle';

  @override
  String get logbookTitle => 'Geçmiş';

  @override
  String get logbookEmptyTitle => 'Henüz biten bir şey yok';

  @override
  String get logbookEmptyMessage =>
      'Tamamladıkların burada günlere göre toplanır.';

  @override
  String logbookDayCount(int count) {
    return '$count tamamlandı';
  }

  @override
  String get onbTitle1 => 'Her gün ne yapacağını bil';

  @override
  String get onbBody1 =>
      'Projelerin adım adım ilerler, rutinlerin her gün otomatik önüne gelir.';

  @override
  String get onbTitle2 => 'Boş anında «şimdi şunu yap»';

  @override
  String get onbBody2 =>
      'Zamanlayıcıyla süreyi ölç; bildirimden duraklat, bitir ya da 5 dk ekle.';

  @override
  String get onbTitle3 => 'Her şey bu telefonda';

  @override
  String get onbBody3 =>
      'İnternet yok, hesap yok. Verin yalnızca cihazında durur; yedeği sen alırsın.';

  @override
  String get onbNext => 'İleri';

  @override
  String get onbSkip => 'Atla';

  @override
  String get onbStartSamples => 'Örnek verilerle başla';

  @override
  String get onbStartEmpty => 'Boş başla';

  @override
  String get sampleRemove => 'Örnek verileri sil';

  @override
  String get sampleRemoveConfirmTitle => 'Örnek veriler silinsin mi?';

  @override
  String get sampleRemoveConfirmMessage =>
      'Yalnızca örnek projeler, rutinler ve görevler kalıcı silinir; senin eklediklerin kalır.';

  @override
  String get sampleRemoved => 'Örnek veriler silindi';

  @override
  String get batteryGuideLink => 'Samsung pil rehberi';

  @override
  String get batteryGuideTitle => 'Samsung pil rehberi';

  @override
  String get batteryGuideIntro =>
      'Samsung telefonlar arka plandaki uygulamaları uyutabilir; zamanlayıcı ve hatırlatmalar geç kalabilir. Aşağıdaki adımlar bunu önler. Uygulama hiçbir ayarı kendisi değiştirmez; yalnızca ilgili ekranı açar.';

  @override
  String get batteryStep1 =>
      '1. Uygulama bilgisini aç: Pil → «Kısıtlama yok» seç.';

  @override
  String get batteryStep2 =>
      '2. Ayarlar → Pil → Arka plan kullanım sınırları → «Hiç kullanılmayan uygulamalar»dan task_flow\'u çıkar.';

  @override
  String get batteryStep3 => '3. Bildirimlerin açık olduğundan emin ol.';

  @override
  String get batteryOpenApp => 'Uygulama bilgisini aç';

  @override
  String get batteryOpenNotifications => 'Bildirim ayarlarını aç';

  @override
  String get backupTitle => 'Yedekleme';

  @override
  String get backupExport => 'Yedek al';

  @override
  String get backupExportHint =>
      'Tüm verin ve eklerin tek bir zip dosyasına yazılır; nereye kaydedeceğini sen seçersin.';

  @override
  String get backupSaved => 'Yedek kaydedildi';

  @override
  String get backupImport => 'Yedekten geri yükle';

  @override
  String get backupImportHint =>
      'Daha önce aldığın bir yedek zip\'ini seç. Telefondan alınan yedek tablete de yüklenebilir.';

  @override
  String get backupInvalid => 'Bu dosya geçerli bir yedek değil';

  @override
  String get backupNewer =>
      'Bu yedek uygulamanın daha yeni bir sürümünden; önce uygulamayı güncelle';

  @override
  String get backupImportTitle => 'Yedek bulundu';

  @override
  String backupImportInfo(String date, int count) {
    return '$date tarihli, $count kayıt';
  }

  @override
  String get backupModeReplace => 'Tam değiştir';

  @override
  String get backupModeMerge => 'Birleştir';

  @override
  String get backupModeReplaceHint => 'Bu cihazdaki her şey yedekle değişir.';

  @override
  String get backupModeMergeHint =>
      'İkisi birleşir; aynı kayıtta daha yeni olan kazanır.';

  @override
  String get backupReplaceConfirm =>
      'Bu cihazdaki tüm veri silinip yedekle değiştirilecek. Devam edilsin mi?';

  @override
  String backupImported(int rows, int files) {
    return '$rows kayıt, $files dosya yüklendi';
  }

  @override
  String get backupAutoTitle => 'Otomatik günlük yedek';

  @override
  String backupAutoLast(String date) {
    return 'Son yedek: $date';
  }

  @override
  String get backupAutoNever => 'Henüz yedek alınmadı';

  @override
  String backupAutoFolder(String path) {
    return 'Klasör: $path';
  }

  @override
  String get backupAutoNow => 'Şimdi yedekle';

  @override
  String get backupAutoChoose => 'Klasör seç';

  @override
  String get backupAutoDefault => 'Varsayılan klasöre dön';

  @override
  String get backupCsv => 'CSV dışa aktar';

  @override
  String get backupCsvHint =>
      'Görevler, zamanlayıcı oturumları ve rutin sonuçları; Excel\'de açılır.';

  @override
  String get backupLogs => 'Hata günlüğü';

  @override
  String get logsTitle => 'Hata günlüğü';

  @override
  String get logsEmpty => 'Günlük boş';

  @override
  String get logsExport => 'Dışa aktar';

  @override
  String get logsExported => 'Günlük kaydedildi';

  @override
  String get settingBudgetAvailMonTitle => 'Pazartesi: kullanılabilir süre';

  @override
  String get settingBudgetAvailMonDescription =>
      'Pazartesi günü işe ve rutine ayırabileceğin süre';

  @override
  String get settingBudgetAvailTueTitle => 'Salı: kullanılabilir süre';

  @override
  String get settingBudgetAvailTueDescription =>
      'Salı günü işe ve rutine ayırabileceğin süre';

  @override
  String get settingBudgetAvailWedTitle => 'Çarşamba: kullanılabilir süre';

  @override
  String get settingBudgetAvailWedDescription =>
      'Çarşamba günü işe ve rutine ayırabileceğin süre';

  @override
  String get settingBudgetAvailThuTitle => 'Perşembe: kullanılabilir süre';

  @override
  String get settingBudgetAvailThuDescription =>
      'Perşembe günü işe ve rutine ayırabileceğin süre';

  @override
  String get settingBudgetAvailFriTitle => 'Cuma: kullanılabilir süre';

  @override
  String get settingBudgetAvailFriDescription =>
      'Cuma günü işe ve rutine ayırabileceğin süre';

  @override
  String get settingBudgetAvailSatTitle => 'Cumartesi: kullanılabilir süre';

  @override
  String get settingBudgetAvailSatDescription =>
      'Cumartesi günü işe ve rutine ayırabileceğin süre';

  @override
  String get settingBudgetAvailSunTitle => 'Pazar: kullanılabilir süre';

  @override
  String get settingBudgetAvailSunDescription =>
      'Pazar günü işe ve rutine ayırabileceğin süre';

  @override
  String get settingBudgetWakeModeTitle => 'Uyanık aralığı modu';

  @override
  String get settingBudgetWakeModeDescription =>
      'Açıkken kullanılabilir süre, uyanık olduğun saat aralığının uzunluğudur';

  @override
  String get settingBudgetWakeStartTitle => 'Uyanma saati';

  @override
  String get settingBudgetWakeStartDescription => 'Uyanık aralığının başı';

  @override
  String get settingBudgetWakeEndTitle => 'Uyku saati';

  @override
  String get settingBudgetWakeEndDescription => 'Uyanık aralığının sonu';

  @override
  String get budgetTitle => 'Günlük süre bütçesi';

  @override
  String budgetRemaining(String time, String work) {
    return 'Kalan zaman $time · Kalan iş $work';
  }

  @override
  String budgetOverPlanned(String over) {
    return 'Aşırı planlama: planlanan $over fazla';
  }

  @override
  String get budgetMayNotFinish => 'Bugün yetişmeyebilir';

  @override
  String get budgetJobs => 'İşler';

  @override
  String get budgetUsed => 'Kullanılan';

  @override
  String get budgetWorkLeft => 'Kalan iş';

  @override
  String get budgetTimeLeft => 'Kalan zaman';

  @override
  String get budgetOnlyToday => 'Bugün sadece … vaktim var';

  @override
  String budgetOverrideSet(String time) {
    return 'Bugün için $time';
  }

  @override
  String get budgetOverrideClear => 'Haftalık ayara dön';

  @override
  String get budgetItems => 'Bugünün kalemleri';

  @override
  String get budgetItemDone => 'Bitti';

  @override
  String get budgetItemsEmpty => 'Bugün için kalem yok';

  @override
  String get budgetAvailableName => 'Kullanılabilir';

  @override
  String get budgetRoutinesName => 'Rutinler';

  @override
  String get budgetFreeName => 'Boşta';

  @override
  String get lockedTitle => 'Kilitli günler';

  @override
  String get lockedEmpty => 'Kilitli gün yok';

  @override
  String get lockedEmptyMessage =>
      'Tatil ya da sınav haftası gibi günleri kilitle: rutinler durur, seri bozulmaz.';

  @override
  String get lockedAdd => 'Gün kilitle';

  @override
  String get lockedFull => 'Tam gün';

  @override
  String get lockedPartial => 'Kısmi gün';

  @override
  String lockedFrom(String date) {
    return 'Başlangıç: $date';
  }

  @override
  String lockedTo(String date) {
    return 'Bitiş: $date';
  }

  @override
  String lockedRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String lockedPartialMinutes(String time) {
    return '$time kullanılabilir';
  }

  @override
  String get lockedRemove => 'Kilidi kaldır';

  @override
  String get lockedSave => 'Kilitle';

  @override
  String get lockedTooOld => 'En çok 7 gün öncesine kilit konabilir';

  @override
  String get lockedDeadlineWarning =>
      'Bitiş tarihi kilitli bir güne denk geliyor';

  @override
  String get lockedMinutesPrompt => 'Kısmi günde kullanılabilir süre';

  @override
  String paceToday(String quota, String unit, String done) {
    return 'Bugün: $quota $unit ($done/$quota)';
  }

  @override
  String paceTodayMet(String done, String unit) {
    return 'Bugünlük tamam: $done $unit';
  }

  @override
  String paceLeft(String left, String unit, String days) {
    return '$left $unit kaldı · $days gün';
  }

  @override
  String paceEstimate(String time) {
    return '≈ $time';
  }

  @override
  String get paceStatusAhead => 'Önde';

  @override
  String get paceStatusOnTrack => 'Yolunda';

  @override
  String get paceStatusBehind => 'Geride';

  @override
  String get paceStatusOverdue => 'Gecikmiş';

  @override
  String get paceStatusDone => 'Tamam';

  @override
  String get paceAddProgress => 'İlerleme ekle';

  @override
  String paceProgressTitle(String unit) {
    return 'Kaç $unit yaptın?';
  }

  @override
  String get paceProgressCustom => 'Başka bir sayı';

  @override
  String get paceProgressSave => 'Ekle';

  @override
  String get paceProgressInvalid => 'Geçerli bir sayı yaz';

  @override
  String get fieldTarget => 'Hedef';

  @override
  String get taskTargetNoDeadline => 'Tempo için son tarih ekle';

  @override
  String paceProgressOnly(String done, String total, String unit) {
    return '$done/$total $unit';
  }

  @override
  String get calendarModeMonth => 'Ay';

  @override
  String get calendarModeWeek => 'Hafta';

  @override
  String get calendarPrev => 'Önceki';

  @override
  String get calendarNext => 'Sonraki';

  @override
  String calendarMonthTitle(String month, String year) {
    return '$month $year';
  }

  @override
  String calendarWeekTitle(String from, String to) {
    return '$from – $to';
  }

  @override
  String get calendarDeadlinesTitle => 'Bitişler';

  @override
  String get calendarPlannedTitle => 'Planlanan görevler';

  @override
  String get calendarRoutinesTitle => 'Rutinler';

  @override
  String get calendarRemindersTitle => 'Hatırlatmalar';

  @override
  String get calendarNothing => 'Bu gün için bir şey yok';

  @override
  String calendarDeadlineLeft(String name, String days) {
    return '$name — $days gün kaldı';
  }

  @override
  String calendarDeadlineToday(String name) {
    return '$name — bugün bitiyor';
  }

  @override
  String calendarDeadlinePast(String name, String days) {
    return '$name — $days gün geçti';
  }

  @override
  String calendarPerDay(String quota, String unit) {
    return ' · günde $quota $unit';
  }

  @override
  String calendarLoad(String planned, String available) {
    return 'Planlanan $planned / $available';
  }

  @override
  String get calendarLockDay => 'Günü kilitle';

  @override
  String calendarLockSheetTitle(String date) {
    return 'Kilitle: $date';
  }

  @override
  String calendarLockUntil(String date) {
    return 'Son gün: $date';
  }

  @override
  String get calendarLockedAt => 'Kilitli';

  @override
  String get calendarPlanTask => 'Görev planla';

  @override
  String get calendarPlanTitle => 'Hangi görev bu güne?';

  @override
  String get calendarPlanEmpty => 'Planlanacak açık görev yok';

  @override
  String get calendarPlanSearch => 'Ara';

  @override
  String get calendarUnplan => 'Plandan çıkar';

  @override
  String get calendarAddReminder => 'Hatırlatma ekle';

  @override
  String get calendarReminderTitle => 'Ne hatırlatılsın?';

  @override
  String get calendarReminderAllDay => 'Gün boyu';

  @override
  String get calendarReminderHour => 'Saat';

  @override
  String get calendarReminderMinute => 'Dakika';

  @override
  String get calendarReminderSave => 'Ekle';

  @override
  String get calendarReminderRemove => 'Sil';

  @override
  String calendarDaySemantic(String date) {
    return '$date';
  }

  @override
  String get todayViewList => 'Liste';

  @override
  String get todayViewTimeline => 'Zaman çizelgesi';

  @override
  String timelineNow(String time) {
    return 'Şimdi $time';
  }

  @override
  String timelineEnd(String time) {
    return 'Tüm işler ~$time\'de biter';
  }

  @override
  String timelineEndNextDay(String time) {
    return 'Tüm işler ~$time\'de (ertesi gün) biter';
  }

  @override
  String get timelineEmpty => 'Çizelgede iş yok';

  @override
  String timelineRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get settingNotifyEveningTitle => 'Akşam planlama';

  @override
  String get settingNotifyEveningDescription =>
      'Her akşam «Yarını planla» bildirimi';

  @override
  String get settingNotifyEveningTimeTitle => 'Akşam planlama saati';

  @override
  String get settingNotifyEveningTimeDescription => 'Bildirimin geleceği saat';

  @override
  String get settingNotifyMorningTitle => 'Sabah planlama';

  @override
  String get settingNotifyMorningDescription =>
      'Akşam planlanmadıysa sabah «Günü planla» bildirimi';

  @override
  String get settingNotifyMorningTimeTitle => 'Sabah planlama saati';

  @override
  String get settingNotifyMorningTimeDescription => 'Bildirimin geleceği saat';

  @override
  String get settingNotifySummaryTitle => 'Kalan süre özeti';

  @override
  String get settingNotifySummaryDescription => 'Günün kalan boş zamanı ve işi';

  @override
  String get settingNotifySummaryTimeTitle => 'Özet saati';

  @override
  String get settingNotifySummaryTimeDescription => 'Bildirimin geleceği saat';

  @override
  String get settingNotifyWeeklyTitle => 'Haftalık değerlendirme';

  @override
  String get settingNotifyWeeklyDescription => 'Pazar akşamı bildirimi';

  @override
  String get settingNotifyWeeklyTimeTitle => 'Haftalık değerlendirme saati';

  @override
  String get settingNotifyWeeklyTimeDescription =>
      'Pazar günü bildirimin saati';

  @override
  String get settingNotifyRemindersTitle => 'Hatırlatıcılar';

  @override
  String get settingNotifyRemindersDescription =>
      'Görev saati, son tarih ve rutin başlangıcı';

  @override
  String get settingNotifyDeadlineDaysTitle => 'Son tarihten önce';

  @override
  String get settingNotifyDeadlineDaysDescription =>
      'Son tarihten kaç gün önce hatırlat (0 = kapalı)';

  @override
  String get settingNotifyDeadlineTimeTitle => 'Son tarih hatırlatma saati';

  @override
  String get settingNotifyDeadlineTimeDescription =>
      'Gün boyu hatırlatmaların saati';

  @override
  String get settingNotifyQuietTitle => 'Sessiz saatler';

  @override
  String get settingNotifyQuietDescription =>
      'Bu saatlerde bildirim gelmez (zamanlayıcı hariç)';

  @override
  String get settingNotifyQuietStartTitle => 'Sessiz saat başlangıcı';

  @override
  String get settingNotifyQuietStartDescription =>
      'Sessiz saatlerin başladığı saat';

  @override
  String get settingNotifyQuietEndTitle => 'Sessiz saat bitişi';

  @override
  String get settingNotifyQuietEndDescription =>
      'Sessiz saatlerin bittiği saat';

  @override
  String get settingNotifyQuietModeTitle => 'Sessiz saatte gelen';

  @override
  String get settingNotifyQuietModeDescription =>
      'Sessiz saate denk gelen bildirim ne olsun';

  @override
  String get settingNotifyQuietModeOptionShift =>
      'Sessiz saat bitiminde göster';

  @override
  String get settingNotifyQuietModeOptionSkip => 'Atla';

  @override
  String get notifPlanEveningTitle => 'Yarını planla';

  @override
  String get notifPlanEveningText => 'Yarın için birkaç dakika ayır.';

  @override
  String get notifPlanMorningTitle => 'Günü planla';

  @override
  String get notifPlanMorningText => 'Bugünü henüz planlamadın.';

  @override
  String get notifSummaryTitle => 'Kalan süre';

  @override
  String notifSummaryText(String free, String work) {
    return 'Bugün $free boş zamanın, $work işin kaldı';
  }

  @override
  String get notifWeeklyTitle => 'Haftalık değerlendirme';

  @override
  String get notifWeeklyText => 'Geçen haftaya bir göz at.';

  @override
  String get notifReminderText => 'Hatırlatma';

  @override
  String get notifDeadlineText => 'Son tarih yaklaşıyor';

  @override
  String get notifRoutineText => 'Rutin zamanı';

  @override
  String get planTitle => 'Günü planla';

  @override
  String get planDayToday => 'Bugün';

  @override
  String get planDayTomorrow => 'Yarın';

  @override
  String get planAvailableTitle => 'Kullanılabilir süre';

  @override
  String get planAvailableReset => 'Varsayılan';

  @override
  String get planAutoTitle => 'Otomatik gelenler';

  @override
  String get planAutoEmpty => 'Bu güne kendiliğinden gelen bir şey yok';

  @override
  String planPaceLine(String name, String quota, String unit) {
    return '$name: $quota $unit';
  }

  @override
  String get planAddedTitle => 'Bu güne eklenenler';

  @override
  String get planAddTask => 'Bugün\'e ekle';

  @override
  String get planBudgetTitle => 'Bütçe';

  @override
  String planBudgetLine(String planned, String available) {
    return 'Planlanan $planned / $available';
  }

  @override
  String planOver(String over) {
    return 'Fazla planladın: $over fazla';
  }

  @override
  String get planConfirm => 'Planı onayla';

  @override
  String get planConfirmed => 'Plan onaylandı';

  @override
  String get planMenu => 'Günü planla';

  @override
  String get weeklyTitle => 'Haftalık değerlendirme';

  @override
  String get weeklyLastWeek => 'Geçen hafta';

  @override
  String get weeklyThisWeek => 'Biten hafta';

  @override
  String weeklyCompleted(String count) {
    return '$count görev tamamlandı';
  }

  @override
  String weeklyFocus(String time) {
    return '$time odaklandın';
  }

  @override
  String weeklyRoutines(String done, String total, String percent) {
    return 'Rutinler: $done/$total (%$percent)';
  }

  @override
  String get weeklyNoRoutines => 'Bu hafta sayılan rutin günü yok';

  @override
  String get weeklyUpcoming => 'Gelecek bitişler';

  @override
  String get weeklyUpcomingEmpty => 'Önümüzdeki hafta bitiş yok';

  @override
  String get weeklyNote => 'Haftanın notu';

  @override
  String get weeklyPlanWeek => 'Haftayı planla';

  @override
  String get weeklyEntry => 'Haftalık değerlendirme';

  @override
  String get suggestHowLong => 'Ne kadar vaktin var?';

  @override
  String get suggestFree => 'Kalan boşta süre';

  @override
  String get suggestCustom => 'Özel';

  @override
  String get suggestCustomLabel => 'Dakika';

  @override
  String get suggestEnergyTitle => 'Enerjin?';

  @override
  String get suggestEnergyAny => 'Fark etmez';

  @override
  String get suggestStart => 'Başla';

  @override
  String get suggestOther => 'Başka öner';

  @override
  String get suggestNotToday => 'Bugün değil';

  @override
  String get suggestNone => 'Şu an önerecek bir şey yok';

  @override
  String get suggestNoMore => 'Başka öneri yok';

  @override
  String suggestSplit(String time) {
    return 'Bu iş $time; alt adımlara bölelim mi?';
  }

  @override
  String get suggestSplitButton => 'Alt adımlara böl';

  @override
  String suggestReasonDeadline(String days) {
    return 'Son tarihe $days gün';
  }

  @override
  String get suggestReasonDeadlineToday => 'Son tarih bugün';

  @override
  String suggestReasonOverdue(String days) {
    return 'Son tarihi $days gün geçti';
  }

  @override
  String suggestReasonPace(String name) {
    return '$name temposunun gerisindesin';
  }

  @override
  String get suggestReasonRoutine => 'Bugün rutin vakti';

  @override
  String get suggestReasonPriority => 'Öncelikli';

  @override
  String suggestReasonIdle(String days) {
    return '$days gündür dokunmadın';
  }

  @override
  String get suggestReasonEnergy => 'Enerjine uygun';

  @override
  String get suggestReasonPool => 'Vakit kalırsa listenden';

  @override
  String get settingNotifyNudgeTitle => 'Boşta dürtmesi';

  @override
  String get settingNotifyNudgeDescription =>
      'Uzun süre bir şey yapmadıysan «Şimdi ne yapsam?» önerir';

  @override
  String get settingNotifyNudgeHoursTitle => 'Dürtme eşiği';

  @override
  String get settingNotifyNudgeHoursDescription =>
      'Son etkinlikten kaç saat sonra (saat)';

  @override
  String get notifNudgeTitle => 'Boştasın';

  @override
  String get notifNudgeText => '«Şimdi ne yapsam?» ile bir iş seç.';

  @override
  String get statsPeriodDay => 'Gün';

  @override
  String get statsPeriodWeek => 'Hafta';

  @override
  String get statsPeriodMonth => 'Ay';

  @override
  String get statsPeriodAll => 'Tümü';

  @override
  String get statsAllProjects => 'Tüm projeler';

  @override
  String get statsTabOverview => 'Genel';

  @override
  String get statsTabProjects => 'Projeler';

  @override
  String get statsTabTime => 'Zaman';

  @override
  String get statsTabRoutines => 'Rutinler';

  @override
  String get statsTabWorkout => 'Spor';

  @override
  String get statsCompleted => 'Tamamlanan';

  @override
  String get statsFocus => 'Odak süresi';

  @override
  String get statsBudgetUse => 'Bütçe kullanımı';

  @override
  String statsBudgetUseValue(String percent, String used, String planned) {
    return '%$percent ($used / $planned)';
  }

  @override
  String get statsNoPlanned => 'Planlanan süre yok';

  @override
  String get statsFocusByDay => 'Günlere göre odak';

  @override
  String get statsNoData => 'Bu aralıkta veri yok';

  @override
  String get statsProjectTime => 'Proje başına süre';

  @override
  String get statsNoProject => 'Projesiz';

  @override
  String get statsPaceCharts => 'Tempo: beklenen ve gerçek';

  @override
  String statsPaceLegend(String name, String done, String total, String unit) {
    return '$name: $done / $total $unit';
  }

  @override
  String get statsAccuracy => 'Tahmin doğruluğu';

  @override
  String statsAccuracyValue(String percent, String count) {
    return '%$percent ($count görev)';
  }

  @override
  String get statsAccuracyNone => 'Süresi ve tahmini olan biten görev yok';

  @override
  String statsLonger(String percent) {
    return 'Görevler tahminden %$percent daha uzun sürdü';
  }

  @override
  String statsShorter(String percent) {
    return 'Görevler tahminden %$percent daha kısa sürdü';
  }

  @override
  String get statsOnTarget => 'Tahminler tutuyor';

  @override
  String statsRoutineRate(String done, String total, String percent) {
    return '$done/$total (%$percent)';
  }

  @override
  String statsStreak(String days) {
    return 'seri $days';
  }

  @override
  String get statsWorkoutNone => 'Henüz kayıtlı spor seti yok';

  @override
  String statsWorkoutTop(String name, String weight) {
    return '$name: en ağır $weight kg';
  }

  @override
  String get statsTabWeek => 'Hafta';

  @override
  String get statsHeat => 'Saat ısı haritası';

  @override
  String get statsPostponed => 'En çok ertelenenler';

  @override
  String statsPostponedCount(String count) {
    return '$count kez';
  }

  @override
  String get statsWeekCompare => 'Bu hafta ve önceki hafta';

  @override
  String get statsThisWeek => 'Son 7 gün';

  @override
  String get statsPrevWeek => 'Önceki 7 gün';

  @override
  String statsCheckEvery(String days) {
    return 'yaklaşık $days günde bir';
  }

  @override
  String get statsExportCsv => 'İstatistiği CSV olarak aktar';

  @override
  String get settingGamificationLevelTitle => 'Oyunlaştırma';

  @override
  String get settingGamificationLevelDescription =>
      'Rozetlerden ödül dükkânına ne kadar oyun olsun';

  @override
  String get settingGamificationLevelOptionOff => 'Kapalı';

  @override
  String get settingGamificationLevelOptionLight => 'Hafif (seri, rozet)';

  @override
  String get settingGamificationLevelOptionMedium => 'Orta (+ XP, seviye)';

  @override
  String get settingGamificationLevelOptionHeavy =>
      'Ağır (+ puan, ödül dükkânı)';

  @override
  String get settingGamificationConfettiTitle => 'Konfeti';

  @override
  String get settingGamificationConfettiDescription =>
      'Proje bitince küçük bir kutlama';

  @override
  String get badgeFirstProject => 'İlk proje';

  @override
  String get badgeFirstProjectHint => 'Bir projeyi bitirdin';

  @override
  String get badgeStreak7 => '7 günlük seri';

  @override
  String get badgeStreak7Hint => 'Bir rutinde 7 gün üst üste';

  @override
  String get badgeTasks100 => '100 görev';

  @override
  String get badgeTasks100Hint => '100 görev tamamladın';

  @override
  String get badgeFocus10h => '10 saat odak';

  @override
  String get badgeFocus10hHint => 'Toplam 10 saat çalıştın';

  @override
  String badgeEarned(String name) {
    return 'Yeni rozet: $name';
  }

  @override
  String get achievementsTitle => 'Başarılar';

  @override
  String get achievementsBadges => 'Rozetler';

  @override
  String get achievementsLocked => 'Henüz kazanılmadı';

  @override
  String get achievementsOff =>
      'Oyunlaştırma kapalı. Ayarlar > Oyunlaştırma\'dan aç.';

  @override
  String achievementsLevel(Object level) {
    return 'Seviye $level';
  }

  @override
  String achievementsXp(String into, String span) {
    return '$into / $span XP';
  }

  @override
  String achievementsPoints(Object points) {
    return '$points puan';
  }

  @override
  String get achievementsShop => 'Ödül dükkânı';

  @override
  String get achievementsShopEmpty =>
      'Kendi ödüllerini ekle: bir film, bir tatlı…';

  @override
  String achievementsBuy(String cost) {
    return 'Al ($cost)';
  }

  @override
  String achievementsBought(String title) {
    return 'Aldın: $title';
  }

  @override
  String get achievementsShort => 'Puanın yetmiyor';

  @override
  String get achievementsAddReward => 'Ödül ekle';

  @override
  String get achievementsRewardTitle => 'Ödülün adı';

  @override
  String get achievementsRewardCost => 'Kaç puan?';

  @override
  String get achievementsRemoveReward => 'Sil';

  @override
  String get achievementsEntry => 'Başarılar';

  @override
  String get settingAppearanceAmoledTitle => 'Saf siyah (AMOLED)';

  @override
  String get settingAppearanceAmoledDescription =>
      'Koyu modda arka plan tam siyah olur';

  @override
  String get themeGalleryTitle => 'Tema galerisi';

  @override
  String get themeGalleryOpen => 'Tema galerisi';

  @override
  String get themeGallerySampleHeader => 'Bugün';

  @override
  String get themeGallerySampleTask1 => 'Raporu yaz';

  @override
  String get themeGallerySampleTask2 => 'Spor yap';

  @override
  String get themeGallerySampleTask3 => 'Kitabı iade et';

  @override
  String get themeGalleryApply => 'Uygula';

  @override
  String get themeGalleryApplied => 'Uygulandı';

  @override
  String get settingsResetAll => 'Tüm ayarları varsayılana dön';

  @override
  String get settingsResetAllConfirmTitle => 'Tüm ayarlar sıfırlansın mı?';

  @override
  String get settingsResetAllConfirmMessage =>
      'Verilerine dokunulmaz; yalnız ayarlar varsayılana döner.';

  @override
  String get settingsResetAllDone => 'Ayarlar sıfırlandı';

  @override
  String get settingsExport => 'Ayarları dışa aktar';

  @override
  String get settingsImport => 'Ayarları içe aktar';

  @override
  String settingsImported(String count) {
    return '$count ayar içe aktarıldı';
  }

  @override
  String get settingsImportInvalid => 'Bu dosya bir ayar dosyası değil';

  @override
  String get settingsExported => 'Ayarlar kaydedildi';

  @override
  String get widgetTodayTitle => 'Bugün';

  @override
  String get widgetBudgetTitle => 'Süre bütçesi';

  @override
  String get widgetPaceTitle => 'Tempo';

  @override
  String get widgetPaceNone => 'Tempo hedefi yok';

  @override
  String get widgetRoutinesTitle => 'Rutinler';

  @override
  String widgetRoutinesText(String done, String total) {
    return '$done/$total tamam';
  }

  @override
  String get widgetSuggestNone => 'Şu an önerecek bir şey yok';

  @override
  String widgetSuggestLine(String title, String time) {
    return '$title · $time';
  }

  @override
  String get widgetEmpty => 'Bugün için iş yok';

  @override
  String get shareImageTitle => 'Paylaşılan görsel';

  @override
  String shareAdded(String title) {
    return 'Inbox\'a eklendi: $title';
  }

  @override
  String get notifPermOnbBody =>
      'Plan ve hatırlatma bildirimleri ile zamanlayıcının canlı süresi için bildirim izni gerekir. İstemezsen atla; sonra Ayarlar → Bildirimler\'den açabilirsin.';

  @override
  String get notifPermGranted => 'Bildirimler açık.';

  @override
  String get notifPermRowTitle => 'Bildirim izni';

  @override
  String get notifPermRowBody =>
      'Bildirimler kapalı; aşağıdaki ayarlar izin verene kadar etkisiz.';

  @override
  String get notifPermBanner =>
      'Bildirim izni yok: plan bildirimleri gelmeyecek.';

  @override
  String get notifPermDismiss => 'Kapat';

  @override
  String get settingAppearanceFontTitle => 'Yazı tipi';

  @override
  String get settingAppearanceFontDescription =>
      'Temanın kendi yazı tipi ya da senin seçtiğin.';

  @override
  String get settingAppearanceFontOptionTheme => 'Tema varsayılanı';

  @override
  String get settingAppearanceFontOptionInter => 'Inter';

  @override
  String get settingAppearanceFontOptionManrope => 'Manrope';

  @override
  String get settingAppearanceFontOptionJakarta => 'Plus Jakarta Sans';

  @override
  String get actionLeave => 'Bırak';

  @override
  String get actionRestart => 'Baştan';

  @override
  String get actionReopen => 'Geri aç';

  @override
  String timerFinished(String title) {
    return '«$title» bitti';
  }

  @override
  String timerLeft(String time) {
    return '$time kaydedildi, iş açık';
  }

  @override
  String get timerLeftShort => '1 dakikadan kısa, kaydedilmedi';

  @override
  String get timerRestarted => 'Baştan başladı';

  @override
  String get runSkippedTitle => 'Bugün atlandı';

  @override
  String get runAllStepsDone => 'Bütün adımlar bitti.';

  @override
  String routinesSkippedAll(int count) {
    return '$count rutin atlandı';
  }
}
