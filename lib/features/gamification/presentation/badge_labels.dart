import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The name of the badge [code].
String badgeName(AppLocalizations l10n, String code) => switch (code) {
  'first_project' => l10n.badgeFirstProject,
  'streak_7' => l10n.badgeStreak7,
  'tasks_100' => l10n.badgeTasks100,
  'focus_10h' => l10n.badgeFocus10h,
  _ => code,
};

/// What earns the badge [code].
String badgeHint(AppLocalizations l10n, String code) => switch (code) {
  'first_project' => l10n.badgeFirstProjectHint,
  'streak_7' => l10n.badgeStreak7Hint,
  'tasks_100' => l10n.badgeTasks100Hint,
  'focus_10h' => l10n.badgeFocus10hHint,
  _ => '',
};
