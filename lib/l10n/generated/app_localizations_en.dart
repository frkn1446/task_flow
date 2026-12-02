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
}
