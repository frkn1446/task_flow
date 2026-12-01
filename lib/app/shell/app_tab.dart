import 'package:material_ui/material_ui.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The five main tabs, in navigation order (DESIGN §2.1).
enum AppTab {
  today('/today', Icons.today_outlined, showsAddButton: true),
  calendar('/calendar', Icons.calendar_month_outlined, showsAddButton: true),
  projects('/projects', Icons.folder_outlined, showsAddButton: true),
  stats('/stats', Icons.bar_chart_outlined),
  settings('/settings', Icons.settings_outlined);

  new(this.path, this.icon, {this.showsAddButton = false});

  /// Location of the tab's root route.
  final String path;

  /// Stand-in glyph until the line icon set arrives (ROADMAP 0.4.2).
  final IconData icon;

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
