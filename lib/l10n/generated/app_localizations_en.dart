// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'task_flow';

  @override
  String get settingsGroupAppearance => 'Appearance';

  @override
  String get settingsGroupToday => 'Today screen';

  @override
  String get settingsGroupTasks => 'Tasks';

  @override
  String get settingsGroupTimeAndBudget => 'Time and budget';

  @override
  String get settingsGroupTimer => 'Timer';

  @override
  String get settingsGroupNotifications => 'Notifications';

  @override
  String get settingsGroupRoutines => 'Routines';

  @override
  String get settingsGroupGamification => 'Gamification';

  @override
  String get settingsGroupDevice => 'Device';

  @override
  String get settingsGroupData => 'Data';

  @override
  String get settingsGroupDesktop => 'Desktop';

  @override
  String get settingAppearanceThemeTitle => 'Theme';

  @override
  String get settingAppearanceThemeDescription => 'Look and feel of the app';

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
  String get settingAppearanceModeTitle => 'Light / dark';

  @override
  String get settingAppearanceModeDescription =>
      'Follow the system or choose manually';

  @override
  String get settingAppearanceModeOptionSystem => 'System';

  @override
  String get settingAppearanceModeOptionLight => 'Light';

  @override
  String get settingAppearanceModeOptionDark => 'Dark';

  @override
  String get settingTimeDayStartTitle => 'Day start';

  @override
  String get settingTimeDayStartDescription =>
      'The new day starts at this time; earlier hours still belong to the previous day';

  @override
  String get settingTasksDefaultDurationTitle => 'Default duration';

  @override
  String get settingTasksDefaultDurationDescription =>
      'Used for tasks without a duration';

  @override
  String get tabToday => 'Today';

  @override
  String get tabCalendar => 'Calendar';

  @override
  String get tabProjects => 'Projects';

  @override
  String get tabStats => 'Statistics';

  @override
  String get tabSettings => 'Settings';

  @override
  String get placeholderComingSoon => 'This screen arrives in a later step.';

  @override
  String get screenTimerTitle => 'Timer';

  @override
  String get screenSuggestTitle => 'What now?';

  @override
  String get screenTaskTitle => 'Task';

  @override
  String get addButtonLabel => 'Add';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionConfirm => 'OK';

  @override
  String get actionClose => 'Close';

  @override
  String get sheetHandleLabel => 'Drag down to close the sheet';

  @override
  String get emptyStateDefaultTitle => 'Nothing here yet';

  @override
  String get settingsSearchHint => 'Search settings';

  @override
  String get settingsSearchEmpty => 'No setting matches your search';

  @override
  String get settingsResetToDefault => 'Reset to default';

  @override
  String get settingsResetDone => 'Reset to default';

  @override
  String get settingsOn => 'On';

  @override
  String get settingsOff => 'Off';

  @override
  String get quickAddComingSoon => 'Quick add arrives in a later step.';

  @override
  String get quickAddTitle => 'Quick add';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsStepperDecrease => 'Decrease';

  @override
  String get settingsStepperIncrease => 'Increase';

  @override
  String get settingsSearchClear => 'Clear search';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityLow => 'Low';

  @override
  String get taskStatusSkipped => 'Skipped';

  @override
  String get taskStatusWaiting => 'On hold';

  @override
  String get actionStart => 'Start';

  @override
  String get actionPause => 'Pause';

  @override
  String get actionResume => 'Resume';

  @override
  String get checklistDone => 'Done';

  @override
  String get checklistNotNeeded => 'Not needed';

  @override
  String get nowWhatLabel => 'What now?';

  @override
  String timerRemaining(String time) {
    return '$time left';
  }

  @override
  String budgetPlanned(String duration) {
    return '$duration planned';
  }

  @override
  String budgetAvailable(String duration) {
    return '$duration available';
  }

  @override
  String budgetRoutines(String duration) {
    return 'Routines $duration';
  }

  @override
  String budgetTasks(String duration) {
    return 'Tasks $duration';
  }

  @override
  String budgetFree(String duration) {
    return 'Free $duration';
  }

  @override
  String get budgetPlannedLabel => 'Planned';

  @override
  String get budgetAvailableLabel => 'Available';

  @override
  String get budgetFreeLabel => 'Free';

  @override
  String budgetPlannedShort(String duration) {
    return '$duration planned';
  }

  @override
  String budgetAvailableFree(String available, String free) {
    return '$available available · $free free';
  }

  @override
  String budgetBarLine(String planned, String available, String free) {
    return '$planned / $available · $free free';
  }

  @override
  String get projectCollapse => 'Collapse';

  @override
  String get projectExpand => 'Expand';

  @override
  String get settingAppearanceTextScaleTitle => 'Text size';

  @override
  String get settingAppearanceTextScaleDescription =>
      'Applied on top of the system font size';

  @override
  String get settingAppearanceAccentTitle => 'Accent colour';

  @override
  String get settingAppearanceAccentDescription =>
      'Pick one of the four colours of the theme';

  @override
  String get settingAppearanceHighContrastTitle => 'High contrast';

  @override
  String get settingAppearanceHighContrastDescription =>
      'Stronger text and firmer lines';

  @override
  String get themePickerTitle => 'Choose a theme';

  @override
  String get settingsGallery => 'Component gallery';

  @override
  String get galleryTitle => 'Component gallery';

  @override
  String get gallerySampleTask1 => 'Fill in the literature table';

  @override
  String get gallerySampleTask2 => 'Workout — chest day';

  @override
  String get gallerySampleTask3 => 'Draft the method section';

  @override
  String get gallerySampleTask4 => 'Validate the classification';

  @override
  String get gallerySampleRoutine => 'Morning routine';

  @override
  String get gallerySampleChecklist => 'Shave';

  @override
  String get gallerySampleProject1 => 'Thesis';

  @override
  String get gallerySampleProject2 => 'Gold AI';

  @override
  String get gallerySampleProjectMeta => 'Today 3 / 10 pages · 12 days';

  @override
  String gallerySampleRunning(String project) {
    return '$project · running';
  }

  @override
  String get gallerySectionTasks => 'Task rows';

  @override
  String get gallerySectionProjects => 'Project headers';

  @override
  String get gallerySectionChecks => 'Check items';

  @override
  String get gallerySectionTimer => 'Timer';

  @override
  String get gallerySectionBudget => 'Day budget';

  @override
  String get gallerySectionButtons => 'Buttons and chips';

  @override
  String get gallerySectionNavigation => 'Navigation';

  @override
  String get gallerySectionIcons => 'Icons';

  @override
  String get gallerySectionEmpty => 'Empty state';

  @override
  String get galleryThemeLabel => 'Theme';

  @override
  String get galleryDarkLabel => 'Dark';

  @override
  String get projectsNew => 'New project';

  @override
  String get projectsSort => 'Reorder';

  @override
  String get projectsSortDone => 'Done';

  @override
  String get projectsEmptyTitle => 'No projects yet';

  @override
  String get projectsEmptyMessage =>
      'Add a project; you can add its steps later.';

  @override
  String get projectGroupActive => 'Active';

  @override
  String get projectGroupOnHold => 'On hold';

  @override
  String get projectGroupSomeday => 'Someday';

  @override
  String get projectGroupPool => 'If there is time';

  @override
  String get projectGroupArchived => 'Archive';

  @override
  String get projectDueToday => 'Due today';

  @override
  String projectDueIn(int count) {
    return '$count days left';
  }

  @override
  String projectOverdue(int count) {
    return '$count days overdue';
  }

  @override
  String projectDateShort(int day, String month) {
    return '$month $day';
  }

  @override
  String get projectPickNext => 'Next in line';

  @override
  String get projectPickRandom => 'Random';

  @override
  String get projectTypeSequential => 'In order';

  @override
  String get projectTypeParallel => 'Any order';

  @override
  String get projectTypePool => 'Pool';

  @override
  String get projectRestoreFromArchive => 'Restore';

  @override
  String get projectDragHandle => 'Drag to reorder';

  @override
  String get projectCreateTitle => 'New project';

  @override
  String get projectNameLabel => 'Name';

  @override
  String get projectNameHint => 'Project name';

  @override
  String get projectNameRequired => 'A name is required';

  @override
  String get projectCreateAction => 'Create';

  @override
  String get projectTypeLabel => 'Type';

  @override
  String get projectEditTitle => 'Edit project';

  @override
  String get projectDescriptionLabel => 'Description';

  @override
  String get projectCategoryLabel => 'Category';

  @override
  String get projectColorLabel => 'Colour';

  @override
  String projectColorOption(int number) {
    return 'Colour $number';
  }

  @override
  String get projectEmojiLabel => 'Emoji';

  @override
  String get projectStatusLabel => 'Status';

  @override
  String get projectDeadlineLabel => 'Deadline';

  @override
  String get projectDeadlineNone => 'None';

  @override
  String get projectTargetTitle => 'Pace target';

  @override
  String get projectTargetUnitLabel => 'Unit (pages, questions…)';

  @override
  String get projectTargetTotalLabel => 'Total amount';

  @override
  String get projectTargetInvalid => 'Enter a valid number';

  @override
  String get projectPoolPickLabel => 'Pick';

  @override
  String get projectSave => 'Save';

  @override
  String get projectDelete => 'Delete project';

  @override
  String get projectDeleteConfirmTitle => 'Delete this project?';

  @override
  String get projectDeleteConfirmMessage =>
      'It moves to the trash; you can restore it within 30 days.';

  @override
  String get projectDeleted => 'Project deleted';

  @override
  String get projectNotFound => 'This project no longer exists';

  @override
  String get datePickerTitle => 'Pick a date';

  @override
  String get datePickerClear => 'Clear';

  @override
  String get datePickerToday => 'Today';

  @override
  String get datePickerPrevMonth => 'Previous month';

  @override
  String get datePickerNextMonth => 'Next month';

  @override
  String monthName(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'January',
      '2': 'February',
      '3': 'March',
      '4': 'April',
      '5': 'May',
      '6': 'June',
      '7': 'July',
      '8': 'August',
      '9': 'September',
      '10': 'October',
      '11': 'November',
      '12': 'December',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String weekdayShort(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': 'Mon',
      '2': 'Tue',
      '3': 'Wed',
      '4': 'Thu',
      '5': 'Fri',
      '6': 'Sat',
      '7': 'Sun',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get actionBack => 'Back';

  @override
  String get gallerySectionForm => 'Form fields';
}
