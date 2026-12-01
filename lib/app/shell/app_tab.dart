import 'package:task_flow/core/widgets/icons/app_icons.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The five main tabs, in navigation order (DESIGN §2.1).
enum AppTab {
  today('/today', AppIcons.today, showsAddButton: true),
  calendar('/calendar', AppIcons.calendar, showsAddButton: true),
  projects('/projects', AppIcons.projects, showsAddButton: true),
  stats('/stats', AppIcons.stats),
  settings('/settings', AppIcons.settings);

  new(this.path, this.icon, {this.showsAddButton = false});

  /// Location of the tab's root route.
  final String path;

  /// Glyph from the embedded line icon set.
  final AppIconData icon;

  /// The floating "+" is shown on Bugün, Takvim and Projeler only.
  final bool showsAddButton;

  String label(AppLocalizations l10n) => switch (this) {
    today => l10n.tabToday,
    calendar => l10n.tabCalendar,
    projects => l10n.tabProjects,
    stats => l10n.tabStats,
    settings => l10n.tabSettings,
  };
}
