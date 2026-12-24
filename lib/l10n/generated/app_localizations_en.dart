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
  String get settingAppearanceDensityTitle => 'Density';

  @override
  String get settingAppearanceDensityDescription => 'Space between list rows';

  @override
  String get settingAppearanceDensityOptionComfortable => 'Comfortable';

  @override
  String get settingAppearanceDensityOptionCompact => 'Compact';

  @override
  String get settingAppearanceCornersTitle => 'Corners';

  @override
  String get settingAppearanceCornersDescription =>
      'Corners of cards and buttons';

  @override
  String get settingAppearanceCornersOptionTheme => 'Theme default';

  @override
  String get settingAppearanceCornersOptionSharp => 'Sharp';

  @override
  String get settingAppearanceCornersOptionRound => 'Round';

  @override
  String get settingAppearanceListStyleTitle => 'List style';

  @override
  String get settingAppearanceListStyleDescription =>
      'Rows divided by lines or as cards';

  @override
  String get settingAppearanceListStyleOptionTheme => 'Theme default';

  @override
  String get settingAppearanceListStyleOptionLines => 'Lines';

  @override
  String get settingAppearanceListStyleOptionCards => 'Cards';

  @override
  String get settingTimeWeekStartTitle => 'Week starts on';

  @override
  String get settingTimeWeekStartDescription =>
      'First day in calendars; weekly counts start on Monday';

  @override
  String get settingTimeWeekStartOptionMonday => 'Monday';

  @override
  String get settingTimeWeekStartOptionSunday => 'Sunday';

  @override
  String get settingTimeClockTitle => 'Time format';

  @override
  String get settingTimeClockDescription => 'How times are written';

  @override
  String get settingTimeClockOptionH24 => '24-hour';

  @override
  String get settingTimeClockOptionH12 => '12-hour';

  @override
  String timeAm(String time) {
    return '$time AM';
  }

  @override
  String timePm(String time) {
    return '$time PM';
  }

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
  String get projectNoTasks => 'No tasks yet';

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

  @override
  String get settingTodayUpcomingModeTitle => 'How later steps look';

  @override
  String get settingTodayUpcomingModeDescription =>
      'The steps after the active one in a sequential project';

  @override
  String get settingTodayUpcomingModeOptionFaded => 'Active + faded + N';

  @override
  String get settingTodayUpcomingModeOptionCompact => 'Active only + N';

  @override
  String get settingTodayUpcomingModeOptionAll => 'All faded';

  @override
  String get settingTodayDimmedCountTitle => 'Number of faded steps';

  @override
  String get settingTodayDimmedCountDescription =>
      'How many steps after the active one are shown faded';

  @override
  String get settingTodayRowTapTitle => 'Tapping a row';

  @override
  String get settingTodayRowTapDescription =>
      'What happens when a task is tapped';

  @override
  String get settingTodayRowTapOptionDetail => 'Open details';

  @override
  String get settingTodayRowTapOptionStart => 'Start right away';

  @override
  String get settingTodaySwipeRightTitle => 'Swipe right';

  @override
  String get settingTodaySwipeRightDescription =>
      'When a task is swiped to the right';

  @override
  String get settingTodaySwipeRightOptionComplete => 'Complete';

  @override
  String get settingTodaySwipeRightOptionPostpone => 'Postpone';

  @override
  String get settingTodaySwipeRightOptionNone => 'Nothing';

  @override
  String get settingTodaySwipeLeftTitle => 'Swipe left';

  @override
  String get settingTodaySwipeLeftDescription =>
      'When a task is swiped to the left';

  @override
  String get settingTodaySwipeLeftOptionComplete => 'Complete';

  @override
  String get settingTodaySwipeLeftOptionPostpone => 'Postpone';

  @override
  String get settingTodaySwipeLeftOptionNone => 'Nothing';

  @override
  String get settingAppearanceHapticsTitle => 'Vibration';

  @override
  String get settingAppearanceHapticsDescription =>
      'A short vibration when a task is done';

  @override
  String get settingTasksShrinkPhotosTitle => 'Shrink photos';

  @override
  String get settingTasksShrinkPhotosDescription =>
      'Keep the long side of attached photos within 1920 pixels';

  @override
  String get fieldAttachments => 'Attachment';

  @override
  String get attachmentAdd => 'Add attachment';

  @override
  String get attachmentCamera => 'Camera';

  @override
  String get attachmentGallery => 'Gallery';

  @override
  String get attachmentFile => 'Choose file';

  @override
  String get attachmentAddFailed => 'Could not attach';

  @override
  String get attachmentDeleted => 'Attachment deleted';

  @override
  String get attachmentOpenExternal => 'Open in another app';

  @override
  String get attachmentOpenFailed => 'No app can open this file';

  @override
  String get attachmentDelete => 'Delete attachment';

  @override
  String get attachmentMissingTitle => 'File not found';

  @override
  String get attachmentMissingHint =>
      'The file is not on this device. You can attach it again.';

  @override
  String get attachmentReattach => 'Attach again';

  @override
  String attachmentTileLabel(String name) {
    return 'Attachment: $name';
  }

  @override
  String get attachmentViewerTitle => 'Attachment';

  @override
  String get attachmentNotFound => 'This attachment was not found';

  @override
  String get linkCopiedNoBrowser => 'No browser found, link copied';

  @override
  String get settingTasksPrioritySystemTitle => 'Priority system';

  @override
  String get settingTasksPrioritySystemDescription => 'How priority is shown';

  @override
  String get settingTasksPrioritySystemOptionThree => '3 levels';

  @override
  String get settingTasksPrioritySystemOptionFour => '4 levels';

  @override
  String get settingTasksPrioritySystemOptionEisenhower => 'Eisenhower';

  @override
  String get projectMenu => 'Project menu';

  @override
  String get projectMenuEdit => 'Edit project';

  @override
  String get projectMenuEditTasks => 'Edit tasks';

  @override
  String projectFlowFacts(int done, int total) {
    return '$done/$total tasks';
  }

  @override
  String projectFlowFactsLeft(int done, int total, String remaining) {
    return '$done/$total tasks · $remaining left';
  }

  @override
  String flowMoreCount(int count) {
    return '+$count more';
  }

  @override
  String get flowWaitingTitle => 'On hold';

  @override
  String flowCompletedCount(int count) {
    return '$count done';
  }

  @override
  String get taskListEmpty => 'No tasks yet';

  @override
  String get taskAddLabel => 'New task';

  @override
  String get taskAddHint => 'Type a task name and press Enter';

  @override
  String get taskAddAction => 'Add';

  @override
  String get taskCompleted => 'Task done';

  @override
  String get taskSkipped => 'Task skipped';

  @override
  String taskPostponed(String date) {
    return 'Postponed to $date';
  }

  @override
  String get taskDeleted => 'Task deleted';

  @override
  String tasksDeleted(int count) {
    return '$count tasks deleted';
  }

  @override
  String get taskStartSoon => 'The timer is coming soon';

  @override
  String get taskActionOpen => 'Open details';

  @override
  String get taskActionSkip => 'Skip';

  @override
  String get taskActionWait => 'Put on hold';

  @override
  String get taskActionResume => 'Resume';

  @override
  String get taskActionPostpone => 'Postpone…';

  @override
  String get taskActionDelete => 'Delete';

  @override
  String get actionComplete => 'Complete';

  @override
  String get actionPostpone => 'Postpone';

  @override
  String get postponeTitle => 'Postpone to when?';

  @override
  String get postponeTomorrow => 'Tomorrow';

  @override
  String get postponeWeekend => 'This weekend';

  @override
  String get postponeNextWeek => 'Next week (Monday)';

  @override
  String get postponePick => 'Pick a date…';

  @override
  String get durationSheetTitle => 'Duration';

  @override
  String get durationClear => 'Remove duration';

  @override
  String durationDefault(int minutes) {
    return 'Default ($minutes min)';
  }

  @override
  String get editDone => 'Done';

  @override
  String editSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get editDuration => 'Duration';

  @override
  String get editDelete => 'Delete';

  @override
  String get taskNotFound => 'This task no longer exists';

  @override
  String get taskDetailTitle => 'Task';

  @override
  String get taskMenu => 'Task menu';

  @override
  String get taskToggleDone => 'Mark as done';

  @override
  String get taskTitleLabel => 'Title';

  @override
  String get taskTitleRequired => 'The title cannot be empty';

  @override
  String get taskRepeatable => 'After doing it, go to the end of the pool';

  @override
  String get addFieldTitle => 'Add field';

  @override
  String get fieldDuration => 'Duration';

  @override
  String get fieldNotes => 'Note';

  @override
  String get fieldChecklist => 'Sub-steps';

  @override
  String get fieldPriority => 'Priority';

  @override
  String get fieldDeadline => 'Deadline';

  @override
  String get fieldPlanned => 'Planned day';

  @override
  String get fieldTags => 'Tags';

  @override
  String get fieldEnergy => 'Energy';

  @override
  String get fieldContext => 'Context';

  @override
  String get fieldAppearance => 'Colour / emoji';

  @override
  String get fieldUrl => 'Link';

  @override
  String get fieldDevices => 'Devices';

  @override
  String get fieldEmoji => 'Emoji';

  @override
  String fieldClear(String field) {
    return 'Remove the $field field';
  }

  @override
  String get notesHint => 'Write a note…';

  @override
  String get urlHint => 'https://…';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get checklistAddHint => 'Add a sub-step';

  @override
  String get checklistDeleteStep => 'Delete sub-step';

  @override
  String get tagsAddHint => 'Add a tag';

  @override
  String get priorityUrgentImportant => 'Urgent + important';

  @override
  String get priorityImportantOnly => 'Important, not urgent';

  @override
  String get priorityUrgentOnly => 'Urgent, not important';

  @override
  String get priorityNeither => 'Neither';

  @override
  String get energyLow => 'Low';

  @override
  String get energyMedium => 'Medium';

  @override
  String get energyHigh => 'High';

  @override
  String get contextPhone => 'Phone';

  @override
  String get contextComputer => 'Computer';

  @override
  String get contextHome => 'Home';

  @override
  String get contextOutside => 'Outside';

  @override
  String get devicePhone => 'Phone';

  @override
  String get deviceTablet => 'Tablet';

  @override
  String get deviceDesktop => 'Desktop';

  @override
  String get deviceWeb => 'Web';

  @override
  String get deviceLocalOnly => 'Only this device';

  @override
  String get deviceLocalOnlyHint => 'Not synced; stays on this device only';

  @override
  String get inboxTitle => 'Inbox';

  @override
  String inboxChip(int count) {
    return 'Inbox · $count';
  }

  @override
  String get inboxEmptyTitle => 'Inbox is empty';

  @override
  String get inboxEmptyMessage =>
      'Add whatever comes to mind with +; move it into a project later.';

  @override
  String get inboxMove => 'Move to project';

  @override
  String get inboxMoveTitle => 'Which project?';

  @override
  String get inboxMoveEmpty => 'Create a project first.';

  @override
  String inboxMoved(String project) {
    return 'Moved to $project';
  }

  @override
  String get inboxBulkAdd => 'Add many';

  @override
  String get quickAddFieldLabel => 'What to do?';

  @override
  String get quickAddFieldHint => 'Task name';

  @override
  String get quickAddNameRequired => 'Type a name';

  @override
  String get quickAddDuration => 'Duration';

  @override
  String get quickAddProject => 'Project';

  @override
  String get quickAddDate => 'Date';

  @override
  String get quickAddPriority => 'Priority';

  @override
  String get quickAddMore => 'More';

  @override
  String get quickAddBulk => 'Bulk';

  @override
  String get quickAddAction => 'Add';

  @override
  String get quickAddProjectTitle => 'Add to where?';

  @override
  String get quickAddDateTitle => 'When?';

  @override
  String get quickAddDateToday => 'Today';

  @override
  String get quickAddPriorityTitle => 'Priority';

  @override
  String get quickAddPriorityNone => 'None';

  @override
  String get quickAddAddedInbox => 'Added to Inbox';

  @override
  String quickAddAddedTo(String project) {
    return 'Added to $project';
  }

  @override
  String get importTitle => 'Add many';

  @override
  String get importPasteLabel => 'Paste the plan';

  @override
  String get importPasteHint => '# Project name\n- Task [25dk]\n  - Sub-step';

  @override
  String get importPasteFromClipboard => 'Paste from clipboard';

  @override
  String get importCopyPrompt => 'Copy prompt for an AI helper';

  @override
  String get importPromptCopied => 'Prompt copied';

  @override
  String get importPrompt =>
      'Write the work I describe below as a list I can paste into my task planner. See the Turkish text for the exact format.';

  @override
  String get importTargetLabel => 'Add to where?';

  @override
  String get importTargetHeadings => 'As written';

  @override
  String get importTargetInbox => 'Inbox';

  @override
  String get importPreviewTitle => 'Preview';

  @override
  String get importPreviewEmpty => 'No tasks in the pasted text yet.';

  @override
  String importSummary(int projects, int tasks, int steps) {
    return '$projects projects · $tasks tasks · $steps sub-steps';
  }

  @override
  String get importGroupInbox => 'Inbox';

  @override
  String get importGroupPool => 'Pool';

  @override
  String get importHeadingsIgnored =>
      'Headings are not used; everything goes where you chose.';

  @override
  String importStepCount(int count) {
    return '$count sub-steps';
  }

  @override
  String get importWarningsTitle => 'Attention';

  @override
  String importWarnBadDate(int line, String text) {
    return 'Line $line: $text is not a valid date, kept in the text.';
  }

  @override
  String importWarnBadDuration(int line, String text) {
    return 'Line $line: $text is not a valid duration, kept in the text.';
  }

  @override
  String importWarnUnknownValue(int line, String text) {
    return 'Line $line: $text was not recognised, kept in the text.';
  }

  @override
  String importWarnDuplicateTag(int line, String text) {
    return 'Line $line: $text is written twice, kept in the text.';
  }

  @override
  String importWarnEmptyTitle(int line) {
    return 'Line $line: an item without a title was skipped.';
  }

  @override
  String importWarnOrphanNote(int line, String text) {
    return 'Line $line: a note with no task was skipped: $text';
  }

  @override
  String importWarnEmptyHeading(int line) {
    return 'Line $line: a heading without a name was skipped.';
  }

  @override
  String get importConfirm => 'Add';

  @override
  String importDone(int tasks) {
    return '$tasks tasks added';
  }

  @override
  String get projectMenuBulkAdd => 'Add many';

  @override
  String get routinesNew => 'New routine';

  @override
  String get routineNameLabel => 'Name';

  @override
  String get routineNameHint => 'E.g. Morning routine';

  @override
  String get routineNameRequired => 'The name cannot be empty';

  @override
  String get routineKindLabel => 'Kind';

  @override
  String get routineKindSingle => 'Single job';

  @override
  String get routineKindChain => 'Chain';

  @override
  String get routineKindCheck => 'Check';

  @override
  String get routineKindWorkout => 'Workout';

  @override
  String get routineKindHintSingle => 'One job on every repeat';

  @override
  String get routineKindHintChain => 'A job done step by step';

  @override
  String get routineKindHintCheck =>
      'An item closed with \"Done\" or \"Not needed\"';

  @override
  String get routineKindHintWorkout => 'A workout with moves and sets';

  @override
  String get routineCreate => 'Create';

  @override
  String get routineEditTitle => 'Edit routine';

  @override
  String get routineNotFound => 'Routine not found';

  @override
  String get routineEmojiLabel => 'Emoji';

  @override
  String get routineColorLabel => 'Colour';

  @override
  String routineColorOption(int number) {
    return 'Colour $number';
  }

  @override
  String get routineNotesLabel => 'Note';

  @override
  String get routineRepeatTitle => 'Repeat';

  @override
  String get routineRuleLabel => 'Rule';

  @override
  String get ruleDaily => 'Every day';

  @override
  String get ruleWeekdays => 'Weekdays';

  @override
  String get ruleWeekends => 'Weekends';

  @override
  String get ruleWeekly => 'Chosen days';

  @override
  String get ruleEveryNDays => 'Every N days';

  @override
  String get ruleMonthlyDay => 'Day of month';

  @override
  String get ruleTimesPerWeek => 'N times a week';

  @override
  String get ruleDaysLabel => 'Days';

  @override
  String get ruleEveryNLabel => 'Every how many days?';

  @override
  String get ruleMonthDayLabel =>
      'Which day of the month? (last day in shorter months)';

  @override
  String get ruleCountLabel => 'How many times a week?';

  @override
  String get ruleNumberInvalid => 'Enter a valid number';

  @override
  String get ruleWeeklyNeedsDay => 'Pick at least one day';

  @override
  String ruleSummaryEveryNDays(int n) {
    return 'Every $n days';
  }

  @override
  String ruleSummaryMonthlyDay(int day) {
    return 'Day $day of every month';
  }

  @override
  String get ruleSummaryMonthlyLast => 'Last day of every month';

  @override
  String ruleSummaryTimesPerWeek(int count) {
    return '$count times a week';
  }

  @override
  String get routineStartLabel => 'Start';

  @override
  String get routineEndLabel => 'End';

  @override
  String get routineEndNone => 'No end';

  @override
  String get routineTimeLabel => 'Time';

  @override
  String get timeModeNone => 'During the day';

  @override
  String get timeModeDayPart => 'Part of the day';

  @override
  String get timeModeExact => 'Exact time';

  @override
  String get dayPartMorning => 'Morning';

  @override
  String get dayPartNoon => 'Noon';

  @override
  String get dayPartEvening => 'Evening';

  @override
  String get dayPartNight => 'Night';

  @override
  String get routineExactTimeLabel => 'Time (HH:MM)';

  @override
  String get routineExactTimeInvalid => 'Write the time like 07:30';

  @override
  String get routineEstimateLabel => 'Length (min)';

  @override
  String get routineEstimateInvalid => 'Enter a valid length';

  @override
  String get routineEstimateFromSteps =>
      'The length is worked out from the steps';

  @override
  String get routinePriorityLabel => 'Priority';

  @override
  String get routinePriorityNone => 'None';

  @override
  String get routineProjectLabel => 'Project (repeating project job)';

  @override
  String get routineProjectNone => 'No project';

  @override
  String get routineBehaviourTitle => 'Behaviour';

  @override
  String get routineAdvanceLabel => 'Step change';

  @override
  String get routineAdvanceManual => 'When I say done';

  @override
  String get routineAdvanceAuto => 'Automatically when time is up';

  @override
  String get routineCarryOver => 'Carry over to the next day if not done';

  @override
  String get routineContinueOnLocked => 'Continue on locked days';

  @override
  String get routineRemind => 'Remind at the start';

  @override
  String get routineActive => 'Active';

  @override
  String get routineStepsTitle => 'Steps';

  @override
  String get routineStepAdd => 'Add step';

  @override
  String get routineStepsEmpty => 'No steps yet';

  @override
  String get routineStepTitleLabel => 'Step name';

  @override
  String get routineStepDurationLabel => 'Length (min)';

  @override
  String get routineStepSetsLabel => 'Sets';

  @override
  String get routineStepRepsLabel => 'Reps';

  @override
  String get routineStepWeightLabel => 'Weight (kg)';

  @override
  String get routineStepRestLabel => 'Rest (s)';

  @override
  String get routineStepDaysLabel => 'Days';

  @override
  String get routineStepNumberInvalid => 'Enter a valid number';

  @override
  String get routineStepSave => 'Save';

  @override
  String get routineStepDelete => 'Delete step';

  @override
  String get routineStepMoveUp => 'Move up';

  @override
  String get routineStepMoveDown => 'Move down';

  @override
  String get routineStepEdit => 'Edit step';

  @override
  String get routineSave => 'Save';

  @override
  String get routineDelete => 'Delete routine';

  @override
  String get routineDeleteConfirmTitle => 'Delete the routine?';

  @override
  String get routineDeleteConfirmMessage =>
      'It goes to the trash; you can undo.';

  @override
  String get routineDeleted => 'Routine deleted';

  @override
  String get settingRoutinesAllowedMissesTitle => 'Streak forgiveness';

  @override
  String get settingRoutinesAllowedMissesDescription =>
      'Missed days per week that do not break a streak';

  @override
  String get settingRoutinesDefaultAdvanceTitle => 'Default chain step change';

  @override
  String get settingRoutinesDefaultAdvanceDescription =>
      'Step change of new chain routines';

  @override
  String get settingRoutinesDefaultAdvanceOptionManual => 'When I say done';

  @override
  String get settingRoutinesDefaultAdvanceOptionAuto =>
      'Automatically when time is up';

  @override
  String get routineSaveTemplate => 'Save as template';

  @override
  String get routineTemplateSaved => 'Template saved';

  @override
  String durationSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get tabRoutines => 'Routines';

  @override
  String get routinesEmptyTitle => 'No routines yet';

  @override
  String get routinesEmptyMessage => 'Add what should come to you every day.';

  @override
  String routinesProgress(int done, int total) {
    return 'Today $done/$total';
  }

  @override
  String get routinesFilterAll => 'All';

  @override
  String get routineSectionAnytime => 'During the day';

  @override
  String get routineSectionInactive => 'Inactive';

  @override
  String get routineStatusDue => 'Today';

  @override
  String get routineStatusCarried => 'From an earlier day';

  @override
  String get routineStatusDone => 'Done';

  @override
  String get routineStatusNotNeeded => 'Not needed';

  @override
  String get routineStatusSkipped => 'Skipped';

  @override
  String get routineStatusMissed => 'Missed';

  @override
  String get routineStatusPaused => 'Paused';

  @override
  String get routineStatusInactive => 'Inactive';

  @override
  String routineStatusNext(String date) {
    return 'Next: $date';
  }

  @override
  String get routineStatusNone => 'No next day';

  @override
  String get routineCheckDone => 'Done';

  @override
  String get routineCheckNotNeeded => 'Not needed';

  @override
  String get routineStartRun => 'Start';

  @override
  String routineMarkedDone(String name) {
    return '\"$name\" done';
  }

  @override
  String routineMarkedNotNeeded(String name) {
    return '\"$name\": not needed';
  }

  @override
  String routineMarkedSkipped(String name) {
    return '\"$name\" skipped';
  }

  @override
  String get routinesPause => 'Pause';

  @override
  String get routinesFromTemplate => 'Add from template';

  @override
  String get routinePauseTitle => 'Pause routines';

  @override
  String get routinePauseScopeLabel => 'Scope';

  @override
  String get routinePauseScopeAll => 'All routines';

  @override
  String get routinePauseScopeOne => 'One routine';

  @override
  String get routinePauseRoutineLabel => 'Routine';

  @override
  String get routinePauseNeedRoutine => 'Pick a routine';

  @override
  String get routinePauseStart => 'Start';

  @override
  String get routinePauseEnd => 'End';

  @override
  String get routinePausePreset1 => '1 day';

  @override
  String get routinePausePreset3 => '3 days';

  @override
  String get routinePausePreset7 => '1 week';

  @override
  String get routinePauseNote => 'Note (optional)';

  @override
  String get routinePauseConfirm => 'Pause';

  @override
  String get routinePauseDone => 'Routines paused';

  @override
  String get routinePauseTooFarBack => 'You can go back 7 days at most';

  @override
  String get routinePauseEndBeforeStart => 'The end cannot be before the start';

  @override
  String get routinePauseEndAction => 'End';

  @override
  String routinePauseSpan(String start, String end) {
    return '$start – $end';
  }

  @override
  String get tplMorningName => 'Morning routine';

  @override
  String get tplMorningSteps =>
      'Make the bed\\nWash your face\\nDrink a glass of water\\nBrush your teeth\\nLook at the day\'s plan';

  @override
  String get tplEveningName => 'Evening routine';

  @override
  String get tplEveningSteps =>
      'Look at tomorrow\'s plan\\nPack your bag\\nWash your face\\nBrush your teeth\\nPlug in the phone';

  @override
  String get tplCleaningName => 'Weekly cleaning';

  @override
  String get tplCleaningSteps =>
      'Take out the rubbish\\nDust\\nSweep\\nClean the bathroom\\nSort the laundry';

  @override
  String get tplFocusName => 'Focus block';

  @override
  String get tplFocusSteps =>
      'Set up the desk\\nFocused work\\nBreak\\nFocused work\\nEnd-of-day note';

  @override
  String get tplWorkoutName => 'Workout — full body';

  @override
  String get tplWorkoutSteps =>
      'Warm-up\\nSquat\\nPush-up\\nLunge\\nPlank\\nStretching';

  @override
  String get routineTemplatesTitle => 'Add from template';

  @override
  String get routineTemplatesYours => 'Your templates';

  @override
  String get routineTemplatesBuiltin => 'Ready-made templates';

  @override
  String get routineTemplateDelete => 'Delete';

  @override
  String get routineTemplateDeleteTitle => 'Delete the template?';

  @override
  String routineTemplateSteps(int count) {
    return '$count steps';
  }

  @override
  String streakDays(int count) {
    return '$count-day streak';
  }

  @override
  String streakWeeks(int count) {
    return '$count-week streak';
  }

  @override
  String runPosition(int position, int total) {
    return '$position/$total';
  }

  @override
  String get runDone => 'Done';

  @override
  String get runSkip => 'Skip';

  @override
  String get runChangeDuration => 'Change length';

  @override
  String get runAddStep => 'Add step';

  @override
  String runNext(String title) {
    return 'Next: $title';
  }

  @override
  String get runLastStep => 'Last step';

  @override
  String get runExtraBadge => 'This time only';

  @override
  String get runNoLimit => 'No time limit';

  @override
  String get runFinishedTitle => 'Routine finished';

  @override
  String runFinishedMessage(String name) {
    return '\"$name\" is done.';
  }

  @override
  String get runNoStepsToday => 'This routine has no steps today.';

  @override
  String get runClose => 'Close';

  @override
  String get runDurationTitle => 'Change the length';

  @override
  String get runDurationLabel => 'Length (min)';

  @override
  String get runDurationInvalid => 'Enter a valid length';

  @override
  String get runDurationSave => 'Save';

  @override
  String get runExtraTitle => 'One-off step';

  @override
  String get runExtraNameLabel => 'Step name';

  @override
  String get runExtraAdd => 'Add';

  @override
  String get projectRoutinesTitle => 'Repeating jobs';

  @override
  String get projectRoutinesAdd => 'Add repeating job';

  @override
  String get projectMenuSaveTemplate => 'Save as template';

  @override
  String get projectTemplateSaved => 'Template saved';

  @override
  String get projectCreateFromTemplate => 'Start from a template';

  @override
  String get projectCreateNoTemplate => 'Empty project';

  @override
  String get workoutSetsTitle => 'Sets';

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
    return '$reps reps';
  }

  @override
  String workoutTarget(String value) {
    return 'Target: $value';
  }

  @override
  String workoutLastTime(String value) {
    return 'Last time: $value';
  }

  @override
  String get workoutAddSet => 'Add set';

  @override
  String get workoutRemoveSet => 'Delete set';

  @override
  String get workoutRepsRequired => 'Reps are required';

  @override
  String get workoutRestRunning => 'Rest';

  @override
  String get workoutRestSkip => 'Skip rest';

  @override
  String get workoutRestOver => 'Rest is over';

  @override
  String get workoutHistory => 'History';

  @override
  String workoutHistoryTitle(String name) {
    return 'History: $name';
  }

  @override
  String get workoutHistoryEmpty => 'No sets recorded yet';

  @override
  String workoutHistorySummary(String top, String volume) {
    return 'Heaviest $top kg · total $volume kg';
  }

  @override
  String get workoutProgramTitle => 'Weekly program';

  @override
  String get workoutProgramRestDay => 'Rest day';

  @override
  String get workoutProgramAdd => 'Add exercise';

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
    return '$sec s rest';
  }

  @override
  String weekdayLong(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': 'Monday',
      '2': 'Tuesday',
      '3': 'Wednesday',
      '4': 'Thursday',
      '5': 'Friday',
      '6': 'Saturday',
      '7': 'Sunday',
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
      'morning': 'Good morning',
      'day': 'Hello',
      'evening': 'Good evening',
      'other': 'Good night',
    });
    return '$_temp0';
  }

  @override
  String get todayWhatNow => 'What now?';

  @override
  String get todayWhatNowSoon => 'Suggestions are coming soon';

  @override
  String todayCarryoverBanner(int count) {
    return 'Left over ($count)';
  }

  @override
  String get todaySectionRoutines => 'Routines';

  @override
  String get todaySectionChecks => 'Checks';

  @override
  String get todaySectionInbox => 'Inbox';

  @override
  String get todaySectionDone => 'Done today';

  @override
  String get todaySectionIfTime => 'If time allows';

  @override
  String get todaySectionIfTimePlanDone =>
      'Plan done for today — if you have time:';

  @override
  String get todayEmptyTitle => 'Nothing planned today';

  @override
  String get todayEmptyMessage =>
      'Routines, projects and Inbox tasks show up here.';

  @override
  String get todayAnotherPick => 'Show another';

  @override
  String todayRemaining(String duration) {
    return '$duration left';
  }

  @override
  String get taskActionAddToToday => 'Add to today';

  @override
  String get taskActionRemoveFromToday => 'Remove from today';

  @override
  String get taskAddedToToday => 'Added to today';

  @override
  String get taskRemovedFromToday => 'Removed from today';

  @override
  String get carryoverTitle => 'Left over';

  @override
  String get carryoverMessage =>
      'Tasks not done on their planned day. Choose something for each.';

  @override
  String get carryoverCarry => 'Carry over';

  @override
  String get carryoverPostpone => 'Postpone';

  @override
  String get carryoverDrop => 'Drop';

  @override
  String get carryoverCarryAll => 'Carry all over';

  @override
  String carryoverPlannedOn(String date) {
    return 'Was planned for $date';
  }

  @override
  String get carryoverEmptyTitle => 'Nothing left over';

  @override
  String get carryoverEmptyMessage => 'Everything is in its place.';

  @override
  String get carryoverCarried => 'Carried over to today';

  @override
  String get carryoverDropped => 'Plan dropped';

  @override
  String carryoverCarriedAll(int count) {
    return '$count tasks carried over to today';
  }

  @override
  String get settingTodayIfTimeCountTitle => 'If-time-allows items';

  @override
  String get settingTodayIfTimeCountDescription =>
      'How many pool items show at the bottom of Today (0 = hidden)';

  @override
  String get settingTodayIfTimeShowTitle => 'When if-time-allows shows';

  @override
  String get settingTodayIfTimeShowDescription => 'Visibility of pool items';

  @override
  String get settingTodayIfTimeShowOptionAlways => 'Always at the bottom';

  @override
  String get settingTodayIfTimeShowOptionAfterPlan =>
      'Only when the plan is done';

  @override
  String get settingTodayFreeFirstTitle => 'First task of free projects';

  @override
  String get settingTodayFreeFirstDescription =>
      'Show the first open task of free projects on Today too';

  @override
  String get todaySectionProjects => 'Projects';

  @override
  String get settingTimerChimeTitle => 'Reminder chime';

  @override
  String get settingTimerChimeDescription =>
      'A soft sound at intervals while you work';

  @override
  String get settingTimerChimeIntervalTitle => 'Chime interval';

  @override
  String get settingTimerChimeIntervalDescription => 'Minutes between chimes';

  @override
  String get settingTimerAlertSoundTitle => 'Sound when time is up';

  @override
  String get settingTimerAlertSoundDescription =>
      'Plays a notification sound when the time runs out';

  @override
  String get settingTimerVibrateTitle => 'Vibration when time is up';

  @override
  String get settingTimerVibrateDescription =>
      'The phone vibrates when the time runs out';

  @override
  String get settingTimerPomodoroTitle => 'Pomodoro';

  @override
  String get settingTimerPomodoroDescription =>
      'The timer works in work and break rounds';

  @override
  String get settingTimerPomodoroWorkTitle => 'Pomodoro work time';

  @override
  String get settingTimerPomodoroWorkDescription =>
      'Minutes of work in one round';

  @override
  String get settingTimerPomodoroBreakTitle => 'Pomodoro break time';

  @override
  String get settingTimerPomodoroBreakDescription =>
      'Minutes of break between rounds';

  @override
  String get settingTimerPomodoroRoundsTitle => 'Pomodoro rounds';

  @override
  String get settingTimerPomodoroRoundsDescription =>
      'Work rounds in one session';

  @override
  String get settingTimerSuggestNextTitle => 'Suggest the next one';

  @override
  String get settingTimerSuggestNextDescription =>
      'Offers to start the next job when the timer ends';

  @override
  String get settingTimerDndTitle => 'Do Not Disturb';

  @override
  String get settingTimerDndDescription =>
      'Turns Do Not Disturb on while the timer runs (needs access)';

  @override
  String get settingTimerLiveUpdateTitle => 'Live notification';

  @override
  String get settingTimerLiveUpdateDescription =>
      'On Android 16 the timer shows live on the lock screen and status bar';

  @override
  String get actionFinish => 'Finish';

  @override
  String get actionPlusFive => '+5 min';

  @override
  String get timerNotifPaused => 'Paused';

  @override
  String get timerNotifOvertime => 'over time';

  @override
  String get timerTimeUpTitle => 'Time is up';

  @override
  String timerTimeUpText(String title) {
    return 'The planned time for $title is over';
  }

  @override
  String get timerChimeText => 'Still going';

  @override
  String get timerFreeTitle => 'Free work';

  @override
  String timerCaptionRunning(String where) {
    return '$where · running';
  }

  @override
  String timerCaptionPaused(String where) {
    return '$where · paused';
  }

  @override
  String timerOvertime(String time) {
    return '$time over';
  }

  @override
  String timerElapsed(String time) {
    return '$time worked';
  }

  @override
  String timerPlanned(String time) {
    return 'Planned $time';
  }

  @override
  String timerPomodoroRound(int round, int total) {
    return 'Round $round / $total';
  }

  @override
  String get timerPomodoroBreak => 'Break';

  @override
  String get timerPomodoroWork => 'Work';

  @override
  String get timerNothingRunning => 'No timer is running';

  @override
  String get timerStartFree => 'Start a free timer';

  @override
  String get timerOtherPaused => 'Paused timers';

  @override
  String get timerPermTitle => 'Allow notifications';

  @override
  String get timerPermBody =>
      'The timer runs live in a notification; you can pause, finish or add 5 minutes even with the app closed. It also warns you when time is up.';

  @override
  String get timerPermAllow => 'Allow';

  @override
  String get timerPermLater => 'Not now';

  @override
  String get timerPermBanner =>
      'Notifications are off: the timer only shows while the app is open.';

  @override
  String get timerPermOpenSettings => 'Settings';

  @override
  String get timerSessionsTitle => 'Time records';

  @override
  String get timerSessionsEmpty => 'No time records yet';

  @override
  String timerSessionsTotal(String time) {
    return 'Total $time';
  }

  @override
  String get timerSessionManual => 'by hand';

  @override
  String get timerSessionAdd => 'Add time';

  @override
  String get timerSessionEdit => 'Edit time';

  @override
  String get timerSessionStart => 'Start';

  @override
  String get timerSessionEnd => 'End';

  @override
  String get timerSessionSave => 'Save';

  @override
  String get timerSessionDeleted => 'Time record deleted';

  @override
  String get timerAddedMinutes => 'Time added';

  @override
  String get timerForTask => 'Time';

  @override
  String timerStartedFor(String title) {
    return 'Started for $title';
  }

  @override
  String get timerPomodoroPhaseChange => 'Pomodoro: phase changed';

  @override
  String get settingTasksTrashDaysTitle => 'Trash keeps items for';

  @override
  String get settingTasksTrashDaysDescription =>
      'Deleted items can be restored for this many days, then are removed for good';

  @override
  String get trashTitle => 'Trash';

  @override
  String get trashEmptyTitle => 'The trash is empty';

  @override
  String trashEmptyMessage(int days) {
    return 'Everything you delete waits here for $days days.';
  }

  @override
  String get trashEmpty => 'Empty';

  @override
  String get trashEmptyConfirmTitle => 'Empty the trash?';

  @override
  String trashEmptyConfirmMessage(int count) {
    return '$count items will be deleted for good. This cannot be undone.';
  }

  @override
  String get trashRestore => 'Restore';

  @override
  String get trashPurge => 'Delete for good';

  @override
  String get trashPurgeConfirmTitle => 'Delete for good?';

  @override
  String trashPurgeConfirmMessage(String title) {
    return '\"$title\" cannot be brought back.';
  }

  @override
  String get trashRestored => 'Restored';

  @override
  String trashDeletedAgo(String when) {
    return 'Deleted $when';
  }

  @override
  String get trashKindProject => 'Project';

  @override
  String get trashKindTask => 'Task';

  @override
  String get trashKindRoutine => 'Routine';

  @override
  String get trashKindAttachment => 'Attachment';

  @override
  String get trashKindChecklistItem => 'Step';

  @override
  String trashDaysLeft(int days) {
    return '$days days left';
  }

  @override
  String get trashToday => 'today';

  @override
  String get trashYesterday => 'yesterday';

  @override
  String trashDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String get settingsTools => 'Tools';

  @override
  String get settingsSearchLink => 'Search';

  @override
  String get settingsLogbookLink => 'History';

  @override
  String get settingsTrashLink => 'Trash';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search tasks, projects, routines and notes';

  @override
  String get searchEmptyTitle => 'Type something or filter';

  @override
  String get searchEmptyMessage =>
      'Searches tasks, projects, routines and notes.';

  @override
  String get searchNoResults => 'Nothing matches';

  @override
  String searchResultCount(int count) {
    return '$count results';
  }

  @override
  String get searchKindTask => 'Task';

  @override
  String get searchKindProject => 'Project';

  @override
  String get searchKindRoutine => 'Routine';

  @override
  String get searchKindChecklistItem => 'Step';

  @override
  String get searchFilterStatusOpen => 'Open';

  @override
  String get searchFilterStatusDone => 'Done';

  @override
  String get searchFilterStatusWaiting => 'Waiting';

  @override
  String searchFilterMaxMinutes(int minutes) {
    return '≤ $minutes min';
  }

  @override
  String get searchFilterDueOverdue => 'Overdue';

  @override
  String get searchFilterDueToday => 'Due today';

  @override
  String get searchFilterDueWeek => 'Within 7 days';

  @override
  String get searchFilterDueNone => 'No date';

  @override
  String get searchFilterClear => 'Clear filters';

  @override
  String get logbookTitle => 'History';

  @override
  String get logbookEmptyTitle => 'Nothing finished yet';

  @override
  String get logbookEmptyMessage => 'What you finish is collected here by day.';

  @override
  String logbookDayCount(int count) {
    return '$count done';
  }

  @override
  String get onbTitle1 => 'Know what to do each day';

  @override
  String get onbBody1 =>
      'Your projects move step by step and your routines come to you every day.';

  @override
  String get onbTitle2 => '\"Do this now\" for free moments';

  @override
  String get onbBody2 =>
      'Measure time with the timer; pause, finish or add 5 minutes from the notification.';

  @override
  String get onbTitle3 => 'Everything stays on this phone';

  @override
  String get onbBody3 =>
      'No internet, no account. Your data stays on the device; you make the backups.';

  @override
  String get onbNext => 'Next';

  @override
  String get onbSkip => 'Skip';

  @override
  String get onbStartSamples => 'Start with sample data';

  @override
  String get onbStartEmpty => 'Start empty';

  @override
  String get sampleRemove => 'Remove sample data';

  @override
  String get sampleRemoveConfirmTitle => 'Remove the sample data?';

  @override
  String get sampleRemoveConfirmMessage =>
      'Only the sample projects, routines and tasks are deleted for good; what you added stays.';

  @override
  String get sampleRemoved => 'Sample data removed';

  @override
  String get batteryGuideLink => 'Samsung battery guide';

  @override
  String get batteryGuideTitle => 'Samsung battery guide';

  @override
  String get batteryGuideIntro =>
      'Samsung phones may put background apps to sleep, which can delay the timer and reminders. The steps below prevent that. The app never changes a setting itself; it only opens the screen.';

  @override
  String get batteryStep1 =>
      '1. Open app info: Battery → choose \"Unrestricted\".';

  @override
  String get batteryStep2 =>
      '2. Settings → Battery → Background usage limits → remove task_flow from \"Never sleeping/Deep sleeping apps\".';

  @override
  String get batteryStep3 => '3. Make sure notifications are on.';

  @override
  String get batteryOpenApp => 'Open app info';

  @override
  String get batteryOpenNotifications => 'Open notification settings';

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupExport => 'Make a backup';

  @override
  String get backupExportHint =>
      'All your data and attachments go into one zip file; you choose where it is saved.';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get backupImport => 'Restore from a backup';

  @override
  String get backupImportHint =>
      'Choose a backup zip you made earlier. A backup from the phone can be loaded on the tablet too.';

  @override
  String get backupInvalid => 'This file is not a valid backup';

  @override
  String get backupNewer =>
      'This backup is from a newer version of the app; update the app first';

  @override
  String get backupImportTitle => 'Backup found';

  @override
  String backupImportInfo(String date, int count) {
    return 'From $date, $count records';
  }

  @override
  String get backupModeReplace => 'Replace everything';

  @override
  String get backupModeMerge => 'Merge';

  @override
  String get backupModeReplaceHint =>
      'Everything on this device is replaced by the backup.';

  @override
  String get backupModeMergeHint =>
      'Both are combined; for the same record the newer one wins.';

  @override
  String get backupReplaceConfirm =>
      'All data on this device will be erased and replaced by the backup. Continue?';

  @override
  String backupImported(int rows, int files) {
    return '$rows records and $files files loaded';
  }

  @override
  String get backupAutoTitle => 'Automatic daily backup';

  @override
  String backupAutoLast(String date) {
    return 'Last backup: $date';
  }

  @override
  String get backupAutoNever => 'No backup yet';

  @override
  String backupAutoFolder(String path) {
    return 'Folder: $path';
  }

  @override
  String get backupAutoNow => 'Back up now';

  @override
  String get backupAutoChoose => 'Choose folder';

  @override
  String get backupAutoDefault => 'Back to the default folder';

  @override
  String get backupCsv => 'Export CSV';

  @override
  String get backupCsvHint =>
      'Tasks, timer sessions and routine results; opens in Excel.';

  @override
  String get backupLogs => 'Error log';

  @override
  String get logsTitle => 'Error log';

  @override
  String get logsEmpty => 'The log is empty';

  @override
  String get logsExport => 'Export';

  @override
  String get logsExported => 'Log saved';

  @override
  String get settingBudgetAvailMonTitle => 'Monday: available time';

  @override
  String get settingBudgetAvailMonDescription =>
      'Time you can give to jobs and routines on Monday';

  @override
  String get settingBudgetAvailTueTitle => 'Tuesday: available time';

  @override
  String get settingBudgetAvailTueDescription =>
      'Time you can give to jobs and routines on Tuesday';

  @override
  String get settingBudgetAvailWedTitle => 'Wednesday: available time';

  @override
  String get settingBudgetAvailWedDescription =>
      'Time you can give to jobs and routines on Wednesday';

  @override
  String get settingBudgetAvailThuTitle => 'Thursday: available time';

  @override
  String get settingBudgetAvailThuDescription =>
      'Time you can give to jobs and routines on Thursday';

  @override
  String get settingBudgetAvailFriTitle => 'Friday: available time';

  @override
  String get settingBudgetAvailFriDescription =>
      'Time you can give to jobs and routines on Friday';

  @override
  String get settingBudgetAvailSatTitle => 'Saturday: available time';

  @override
  String get settingBudgetAvailSatDescription =>
      'Time you can give to jobs and routines on Saturday';

  @override
  String get settingBudgetAvailSunTitle => 'Sunday: available time';

  @override
  String get settingBudgetAvailSunDescription =>
      'Time you can give to jobs and routines on Sunday';

  @override
  String get settingBudgetWakeModeTitle => 'Wake window mode';

  @override
  String get settingBudgetWakeModeDescription =>
      'When on, the available time is the length of your waking hours';

  @override
  String get settingBudgetWakeStartTitle => 'Wake-up time';

  @override
  String get settingBudgetWakeStartDescription => 'Start of the wake window';

  @override
  String get settingBudgetWakeEndTitle => 'Bedtime';

  @override
  String get settingBudgetWakeEndDescription => 'End of the wake window';

  @override
  String get budgetTitle => 'Daily time budget';

  @override
  String budgetRemaining(String time, String work) {
    return 'Time left $time · Work left $work';
  }

  @override
  String budgetOverPlanned(String over) {
    return 'Over-planned by $over';
  }

  @override
  String get budgetMayNotFinish => 'You may not finish today';

  @override
  String get budgetJobs => 'Jobs';

  @override
  String get budgetUsed => 'Used';

  @override
  String get budgetWorkLeft => 'Work left';

  @override
  String get budgetTimeLeft => 'Time left';

  @override
  String get budgetOnlyToday => 'Today I only have … time';

  @override
  String budgetOverrideSet(String time) {
    return '$time for today';
  }

  @override
  String get budgetOverrideClear => 'Back to the weekly setting';

  @override
  String get budgetItems => 'Today\'s items';

  @override
  String get budgetItemDone => 'Done';

  @override
  String get budgetItemsEmpty => 'No items for today';

  @override
  String get budgetAvailableName => 'Available';

  @override
  String get budgetRoutinesName => 'Routines';

  @override
  String get budgetFreeName => 'Free';

  @override
  String get lockedTitle => 'Locked days';

  @override
  String get lockedEmpty => 'No locked days';

  @override
  String get lockedEmptyMessage =>
      'Lock days like a holiday or exam week: routines stop and streaks stay safe.';

  @override
  String get lockedAdd => 'Lock days';

  @override
  String get lockedFull => 'Whole day';

  @override
  String get lockedPartial => 'Reduced day';

  @override
  String lockedFrom(String date) {
    return 'From: $date';
  }

  @override
  String lockedTo(String date) {
    return 'To: $date';
  }

  @override
  String lockedRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String lockedPartialMinutes(String time) {
    return '$time available';
  }

  @override
  String get lockedRemove => 'Remove lock';

  @override
  String get lockedSave => 'Lock';

  @override
  String get lockedTooOld => 'A lock can reach back 7 days at most';

  @override
  String get lockedDeadlineWarning => 'The deadline falls on a locked day';

  @override
  String get lockedMinutesPrompt => 'Available time on a reduced day';

  @override
  String paceToday(String quota, String unit, String done) {
    return 'Today: $quota $unit ($done/$quota)';
  }

  @override
  String paceTodayMet(String done, String unit) {
    return 'Done for today: $done $unit';
  }

  @override
  String paceLeft(String left, String unit, String days) {
    return '$left $unit left · $days days';
  }

  @override
  String paceEstimate(String time) {
    return '≈ $time';
  }

  @override
  String get paceStatusAhead => 'Ahead';

  @override
  String get paceStatusOnTrack => 'On track';

  @override
  String get paceStatusBehind => 'Behind';

  @override
  String get paceStatusOverdue => 'Overdue';

  @override
  String get paceStatusDone => 'Done';

  @override
  String get paceAddProgress => 'Add progress';

  @override
  String paceProgressTitle(String unit) {
    return 'How many $unit?';
  }

  @override
  String get paceProgressCustom => 'Another number';

  @override
  String get paceProgressSave => 'Add';

  @override
  String get paceProgressInvalid => 'Enter a valid number';

  @override
  String get fieldTarget => 'Target';

  @override
  String get taskTargetNoDeadline => 'Add a deadline to get a pace';

  @override
  String paceProgressOnly(String done, String total, String unit) {
    return '$done/$total $unit';
  }

  @override
  String get calendarModeMonth => 'Month';

  @override
  String get calendarModeWeek => 'Week';

  @override
  String get calendarPrev => 'Previous';

  @override
  String get calendarNext => 'Next';

  @override
  String calendarMonthTitle(String month, String year) {
    return '$month $year';
  }

  @override
  String calendarWeekTitle(String from, String to) {
    return '$from – $to';
  }

  @override
  String get calendarDeadlinesTitle => 'Deadlines';

  @override
  String get calendarPlannedTitle => 'Planned tasks';

  @override
  String get calendarRoutinesTitle => 'Routines';

  @override
  String get calendarRemindersTitle => 'Reminders';

  @override
  String get calendarNothing => 'Nothing on this day';

  @override
  String calendarDeadlineLeft(String name, String days) {
    return '$name — $days days left';
  }

  @override
  String calendarDeadlineToday(String name) {
    return '$name — due today';
  }

  @override
  String calendarDeadlinePast(String name, String days) {
    return '$name — $days days ago';
  }

  @override
  String calendarPerDay(String quota, String unit) {
    return ' · $quota $unit a day';
  }

  @override
  String calendarLoad(String planned, String available) {
    return 'Planned $planned / $available';
  }

  @override
  String get calendarLockDay => 'Lock the day';

  @override
  String calendarLockSheetTitle(String date) {
    return 'Lock: $date';
  }

  @override
  String calendarLockUntil(String date) {
    return 'Until: $date';
  }

  @override
  String get calendarLockedAt => 'Locked';

  @override
  String get calendarPlanTask => 'Plan a task';

  @override
  String get calendarPlanTitle => 'Which task for this day?';

  @override
  String get calendarPlanEmpty => 'No open task to plan';

  @override
  String get calendarPlanSearch => 'Search';

  @override
  String get calendarUnplan => 'Unplan';

  @override
  String get calendarAddReminder => 'Add reminder';

  @override
  String get calendarReminderTitle => 'What to remind?';

  @override
  String get calendarReminderAllDay => 'All day';

  @override
  String get calendarReminderHour => 'Hour';

  @override
  String get calendarReminderMinute => 'Minute';

  @override
  String get calendarReminderSave => 'Add';

  @override
  String get calendarReminderRemove => 'Delete';

  @override
  String calendarDaySemantic(String date) {
    return '$date';
  }

  @override
  String get todayViewList => 'List';

  @override
  String get todayViewTimeline => 'Timeline';

  @override
  String timelineNow(String time) {
    return 'Now $time';
  }

  @override
  String timelineEnd(String time) {
    return 'All done by ~$time';
  }

  @override
  String timelineEndNextDay(String time) {
    return 'All done by ~$time (next day)';
  }

  @override
  String get timelineEmpty => 'Nothing on the timeline';

  @override
  String timelineRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get settingNotifyEveningTitle => 'Evening planning';

  @override
  String get settingNotifyEveningDescription =>
      '\"Plan tomorrow\" notification every evening';

  @override
  String get settingNotifyEveningTimeTitle => 'Evening planning time';

  @override
  String get settingNotifyEveningTimeDescription =>
      'When the notification arrives';

  @override
  String get settingNotifyMorningTitle => 'Morning planning';

  @override
  String get settingNotifyMorningDescription =>
      '\"Plan the day\" in the morning if the evening was skipped';

  @override
  String get settingNotifyMorningTimeTitle => 'Morning planning time';

  @override
  String get settingNotifyMorningTimeDescription =>
      'When the notification arrives';

  @override
  String get settingNotifySummaryTitle => 'Time left summary';

  @override
  String get settingNotifySummaryDescription =>
      'Free time and work left of the day';

  @override
  String get settingNotifySummaryTimeTitle => 'Summary time';

  @override
  String get settingNotifySummaryTimeDescription =>
      'When the notification arrives';

  @override
  String get settingNotifyWeeklyTitle => 'Weekly review';

  @override
  String get settingNotifyWeeklyDescription => 'Sunday evening notification';

  @override
  String get settingNotifyWeeklyTimeTitle => 'Weekly review time';

  @override
  String get settingNotifyWeeklyTimeDescription =>
      'Time of the Sunday notification';

  @override
  String get settingNotifyRemindersTitle => 'Reminders';

  @override
  String get settingNotifyRemindersDescription =>
      'Task time, deadlines and routine starts';

  @override
  String get settingNotifyDeadlineDaysTitle => 'Before a deadline';

  @override
  String get settingNotifyDeadlineDaysDescription =>
      'Days before a deadline to remind (0 = off)';

  @override
  String get settingNotifyDeadlineTimeTitle => 'Deadline reminder time';

  @override
  String get settingNotifyDeadlineTimeDescription =>
      'Time of all-day reminders';

  @override
  String get settingNotifyQuietTitle => 'Quiet hours';

  @override
  String get settingNotifyQuietDescription =>
      'No notifications in these hours (timer excepted)';

  @override
  String get settingNotifyQuietStartTitle => 'Quiet hours start';

  @override
  String get settingNotifyQuietStartDescription => 'When quiet hours begin';

  @override
  String get settingNotifyQuietEndTitle => 'Quiet hours end';

  @override
  String get settingNotifyQuietEndDescription => 'When quiet hours end';

  @override
  String get settingNotifyQuietModeTitle => 'Inside quiet hours';

  @override
  String get settingNotifyQuietModeDescription =>
      'What happens to a notification that falls in them';

  @override
  String get settingNotifyQuietModeOptionShift => 'Show when quiet hours end';

  @override
  String get settingNotifyQuietModeOptionSkip => 'Skip';

  @override
  String get notifPlanEveningTitle => 'Plan tomorrow';

  @override
  String get notifPlanEveningText => 'Take a few minutes for tomorrow.';

  @override
  String get notifPlanMorningTitle => 'Plan the day';

  @override
  String get notifPlanMorningText => 'You have not planned today yet.';

  @override
  String get notifSummaryTitle => 'Time left';

  @override
  String notifSummaryText(String free, String work) {
    return '$free free today, $work of work left';
  }

  @override
  String get notifWeeklyTitle => 'Weekly review';

  @override
  String get notifWeeklyText => 'Take a look at last week.';

  @override
  String get notifReminderText => 'Reminder';

  @override
  String get notifDeadlineText => 'A deadline is near';

  @override
  String get notifRoutineText => 'Routine time';

  @override
  String get planTitle => 'Plan the day';

  @override
  String get planDayToday => 'Today';

  @override
  String get planDayTomorrow => 'Tomorrow';

  @override
  String get planAvailableTitle => 'Available time';

  @override
  String get planAvailableReset => 'Default';

  @override
  String get planAutoTitle => 'Coming by themselves';

  @override
  String get planAutoEmpty => 'Nothing comes by itself this day';

  @override
  String planPaceLine(String name, String quota, String unit) {
    return '$name: $quota $unit';
  }

  @override
  String get planAddedTitle => 'Added to this day';

  @override
  String get planAddTask => 'Add to the day';

  @override
  String get planBudgetTitle => 'Budget';

  @override
  String planBudgetLine(String planned, String available) {
    return 'Planned $planned / $available';
  }

  @override
  String planOver(String over) {
    return 'Over-planned by $over';
  }

  @override
  String get planConfirm => 'Confirm the plan';

  @override
  String get planConfirmed => 'Plan confirmed';

  @override
  String get planMenu => 'Plan the day';

  @override
  String get weeklyTitle => 'Weekly review';

  @override
  String get weeklyLastWeek => 'Last week';

  @override
  String get weeklyThisWeek => 'The week that ends';

  @override
  String weeklyCompleted(String count) {
    return '$count tasks completed';
  }

  @override
  String weeklyFocus(String time) {
    return '$time of focus';
  }

  @override
  String weeklyRoutines(String done, String total, String percent) {
    return 'Routines: $done/$total ($percent%)';
  }

  @override
  String get weeklyNoRoutines => 'No routine days counted this week';

  @override
  String get weeklyUpcoming => 'Upcoming deadlines';

  @override
  String get weeklyUpcomingEmpty => 'No deadlines next week';

  @override
  String get weeklyNote => 'Note for the week';

  @override
  String get weeklyPlanWeek => 'Plan the week';

  @override
  String get weeklyEntry => 'Weekly review';

  @override
  String get suggestHowLong => 'How much time do you have?';

  @override
  String get suggestFree => 'Free time left';

  @override
  String get suggestCustom => 'Custom';

  @override
  String get suggestCustomLabel => 'Minutes';

  @override
  String get suggestEnergyTitle => 'Your energy?';

  @override
  String get suggestEnergyAny => 'Any';

  @override
  String get suggestStart => 'Start';

  @override
  String get suggestOther => 'Suggest another';

  @override
  String get suggestNotToday => 'Not today';

  @override
  String get suggestNone => 'Nothing to suggest right now';

  @override
  String get suggestNoMore => 'No more suggestions';

  @override
  String suggestSplit(String time) {
    return 'This takes $time; split it into steps?';
  }

  @override
  String get suggestSplitButton => 'Split into steps';

  @override
  String suggestReasonDeadline(String days) {
    return '$days days to the deadline';
  }

  @override
  String get suggestReasonDeadlineToday => 'Due today';

  @override
  String suggestReasonOverdue(String days) {
    return '$days days overdue';
  }

  @override
  String suggestReasonPace(String name) {
    return 'You are behind the pace of $name';
  }

  @override
  String get suggestReasonRoutine => 'Routine due today';

  @override
  String get suggestReasonPriority => 'High priority';

  @override
  String suggestReasonIdle(String days) {
    return 'Untouched for $days days';
  }

  @override
  String get suggestReasonEnergy => 'Fits your energy';

  @override
  String get suggestReasonPool => 'From your if-time-allows list';

  @override
  String get settingNotifyNudgeTitle => 'Idle nudge';

  @override
  String get settingNotifyNudgeDescription =>
      'Suggests \"What now?\" after a long idle time';

  @override
  String get settingNotifyNudgeHoursTitle => 'Nudge after';

  @override
  String get settingNotifyNudgeHoursDescription =>
      'Hours after the last activity';

  @override
  String get notifNudgeTitle => 'You are free';

  @override
  String get notifNudgeText => 'Pick a job with \"What now?\".';

  @override
  String get statsPeriodDay => 'Day';

  @override
  String get statsPeriodWeek => 'Week';

  @override
  String get statsPeriodMonth => 'Month';

  @override
  String get statsPeriodAll => 'All';

  @override
  String get statsAllProjects => 'All projects';

  @override
  String get statsTabOverview => 'Overview';

  @override
  String get statsTabProjects => 'Projects';

  @override
  String get statsTabTime => 'Time';

  @override
  String get statsTabRoutines => 'Routines';

  @override
  String get statsTabWorkout => 'Workout';

  @override
  String get statsCompleted => 'Completed';

  @override
  String get statsFocus => 'Focus time';

  @override
  String get statsBudgetUse => 'Budget use';

  @override
  String statsBudgetUseValue(String percent, String used, String planned) {
    return '$percent% ($used / $planned)';
  }

  @override
  String get statsNoPlanned => 'No planned time';

  @override
  String get statsFocusByDay => 'Focus by day';

  @override
  String get statsNoData => 'No data in this range';

  @override
  String get statsProjectTime => 'Time per project';

  @override
  String get statsNoProject => 'No project';

  @override
  String get statsPaceCharts => 'Pace: expected and real';

  @override
  String statsPaceLegend(String name, String done, String total, String unit) {
    return '$name: $done / $total $unit';
  }

  @override
  String get statsAccuracy => 'Estimate accuracy';

  @override
  String statsAccuracyValue(String percent, String count) {
    return '$percent% ($count tasks)';
  }

  @override
  String get statsAccuracyNone =>
      'No finished task with an estimate and tracked time';

  @override
  String statsLonger(String percent) {
    return 'Tasks took $percent% longer than estimated';
  }

  @override
  String statsShorter(String percent) {
    return 'Tasks took $percent% less than estimated';
  }

  @override
  String get statsOnTarget => 'Estimates are on target';

  @override
  String statsRoutineRate(String done, String total, String percent) {
    return '$done/$total ($percent%)';
  }

  @override
  String statsStreak(String days) {
    return 'streak $days';
  }

  @override
  String get statsWorkoutNone => 'No workout sets yet';

  @override
  String statsWorkoutTop(String name, String weight) {
    return '$name: top $weight kg';
  }

  @override
  String get statsTabWeek => 'Week';

  @override
  String get statsHeat => 'Hour heat map';

  @override
  String get statsPostponed => 'Most postponed';

  @override
  String statsPostponedCount(String count) {
    return '$count times';
  }

  @override
  String get statsWeekCompare => 'This week and the week before';

  @override
  String get statsThisWeek => 'Last 7 days';

  @override
  String get statsPrevWeek => 'The 7 days before';

  @override
  String statsCheckEvery(String days) {
    return 'about every $days days';
  }

  @override
  String get statsExportCsv => 'Export statistics as CSV';

  @override
  String get settingGamificationLevelTitle => 'Gamification';

  @override
  String get settingGamificationLevelDescription =>
      'How much game, from badges to the reward shop';

  @override
  String get settingGamificationLevelOptionOff => 'Off';

  @override
  String get settingGamificationLevelOptionLight => 'Light (streaks, badges)';

  @override
  String get settingGamificationLevelOptionMedium => 'Medium (+ XP, level)';

  @override
  String get settingGamificationLevelOptionHeavy =>
      'Heavy (+ points, reward shop)';

  @override
  String get settingGamificationConfettiTitle => 'Confetti';

  @override
  String get settingGamificationConfettiDescription =>
      'A small celebration when a project is done';

  @override
  String get badgeFirstProject => 'First project';

  @override
  String get badgeFirstProjectHint => 'You finished a project';

  @override
  String get badgeStreak7 => '7-day streak';

  @override
  String get badgeStreak7Hint => '7 days in a row on a routine';

  @override
  String get badgeTasks100 => '100 tasks';

  @override
  String get badgeTasks100Hint => 'You completed 100 tasks';

  @override
  String get badgeFocus10h => '10 hours of focus';

  @override
  String get badgeFocus10hHint => '10 hours worked in total';

  @override
  String badgeEarned(String name) {
    return 'New badge: $name';
  }

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String get achievementsBadges => 'Badges';

  @override
  String get achievementsLocked => 'Not earned yet';

  @override
  String get achievementsOff => 'Gamification is off. Turn it on in Settings.';

  @override
  String achievementsLevel(Object level) {
    return 'Level $level';
  }

  @override
  String achievementsXp(String into, String span) {
    return '$into / $span XP';
  }

  @override
  String achievementsPoints(Object points) {
    return '$points points';
  }

  @override
  String get achievementsShop => 'Reward shop';

  @override
  String get achievementsShopEmpty =>
      'Add your own rewards: a movie, a dessert…';

  @override
  String achievementsBuy(String cost) {
    return 'Buy ($cost)';
  }

  @override
  String achievementsBought(String title) {
    return 'You got: $title';
  }

  @override
  String get achievementsShort => 'Not enough points';

  @override
  String get achievementsAddReward => 'Add reward';

  @override
  String get achievementsRewardTitle => 'Reward name';

  @override
  String get achievementsRewardCost => 'How many points?';

  @override
  String get achievementsRemoveReward => 'Delete';

  @override
  String get achievementsEntry => 'Achievements';

  @override
  String get settingAppearanceAmoledTitle => 'Pure black (AMOLED)';

  @override
  String get settingAppearanceAmoledDescription =>
      'The dark background becomes pure black';

  @override
  String get themeGalleryTitle => 'Theme gallery';

  @override
  String get themeGalleryOpen => 'Theme gallery';

  @override
  String get themeGallerySampleHeader => 'Today';

  @override
  String get themeGallerySampleTask1 => 'Write the report';

  @override
  String get themeGallerySampleTask2 => 'Work out';

  @override
  String get themeGallerySampleTask3 => 'Return the book';

  @override
  String get themeGalleryApply => 'Apply';

  @override
  String get themeGalleryApplied => 'Applied';

  @override
  String get settingsResetAll => 'Reset all settings';

  @override
  String get settingsResetAllConfirmTitle => 'Reset all settings?';

  @override
  String get settingsResetAllConfirmMessage =>
      'Your data stays; only the settings go back to defaults.';

  @override
  String get settingsResetAllDone => 'Settings reset';

  @override
  String get settingsExport => 'Export settings';

  @override
  String get settingsImport => 'Import settings';

  @override
  String settingsImported(String count) {
    return '$count settings imported';
  }

  @override
  String get settingsImportInvalid => 'This is not a settings file';

  @override
  String get settingsExported => 'Settings saved';

  @override
  String get widgetTodayTitle => 'Today';

  @override
  String get widgetBudgetTitle => 'Time budget';

  @override
  String get widgetPaceTitle => 'Pace';

  @override
  String get widgetPaceNone => 'No pace target';

  @override
  String get widgetRoutinesTitle => 'Routines';

  @override
  String widgetRoutinesText(String done, String total) {
    return '$done/$total done';
  }

  @override
  String get widgetSuggestNone => 'Nothing to suggest right now';

  @override
  String widgetSuggestLine(String title, String time) {
    return '$title · $time';
  }

  @override
  String get widgetEmpty => 'Nothing for today';

  @override
  String get shareImageTitle => 'Shared picture';

  @override
  String shareAdded(String title) {
    return 'Added to Inbox: $title';
  }

  @override
  String get notifPermOnbBody =>
      'Planning and reminder notifications and the live timer need the notification permission. Skip it if you like; you can allow it later under Settings → Notifications.';

  @override
  String get notifPermGranted => 'Notifications are on.';

  @override
  String get notifPermRowTitle => 'Notification permission';

  @override
  String get notifPermRowBody =>
      'Notifications are off; the settings below do nothing until you allow them.';

  @override
  String get notifPermBanner =>
      'No notification permission: planning notifications will not arrive.';

  @override
  String get notifPermDismiss => 'Dismiss';

  @override
  String get settingAppearanceFontTitle => 'Font';

  @override
  String get settingAppearanceFontDescription =>
      'The theme\'s own font or one you pick.';

  @override
  String get settingAppearanceFontOptionTheme => 'Theme default';

  @override
  String get settingAppearanceFontOptionInter => 'Inter';

  @override
  String get settingAppearanceFontOptionManrope => 'Manrope';

  @override
  String get settingAppearanceFontOptionJakarta => 'Plus Jakarta Sans';

  @override
  String get actionLeave => 'Leave';

  @override
  String get actionRestart => 'Start over';

  @override
  String get actionReopen => 'Reopen';

  @override
  String timerFinished(String title) {
    return '“$title” is done';
  }

  @override
  String timerLeft(String time) {
    return '$time saved, still open';
  }

  @override
  String get timerLeftShort => 'Under a minute, not saved';

  @override
  String get timerRestarted => 'Started over';

  @override
  String get runSkippedTitle => 'Skipped today';

  @override
  String get runAllStepsDone => 'All steps are done.';

  @override
  String routinesSkippedAll(int count) {
    return '$count routines skipped';
  }
}
